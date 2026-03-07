import { spawn } from "node:child_process";
import { once } from "node:events";
import Cartesia from "@cartesia/cartesia-js";
import { runCommand } from "../util/command.js";

export interface Speaker {
  speak(text: string): Promise<void>;
}

export class SilentSpeaker implements Speaker {
  async speak(): Promise<void> {
    return;
  }
}

export class MacSaySpeaker implements Speaker {
  constructor(private readonly rate = 190, private readonly enabled = true) {}

  async speak(text: string): Promise<void> {
    if (!this.enabled || !text.trim()) return;

    const result = await runCommand("say", ["-r", String(this.rate), text], {
      timeoutMs: 20_000,
    });

    if (result.code !== 0) {
      throw new Error(result.stderr || "say command failed");
    }
  }
}

export class CartesiaStreamingSpeaker implements Speaker {
  private readonly client: Cartesia;
  private resolvedVoiceId?: string;

  constructor(
    apiKey: string,
    private readonly options?: {
      voiceId?: string;
      modelId?: string;
      sampleRate?: 24000 | 44100;
    },
  ) {
    this.client = new Cartesia({ apiKey });
  }

  private async resolveVoiceId(): Promise<string> {
    if (this.resolvedVoiceId) return this.resolvedVoiceId;
    if (this.options?.voiceId) {
      this.resolvedVoiceId = this.options.voiceId;
      return this.resolvedVoiceId;
    }

    const page = await this.client.voices.list();
    const first = page.data?.[0];
    if (!first?.id) {
      throw new Error("No Cartesia voice available. Set CARTESIA_VOICE_ID.");
    }

    this.resolvedVoiceId = first.id;
    return first.id;
  }

  async speak(text: string): Promise<void> {
    if (!text.trim()) return;

    const voiceId = await this.resolveVoiceId();
    const modelId = this.options?.modelId ?? "sonic-3";
    const sampleRate = this.options?.sampleRate ?? 24000;

    const ffplay = spawn(
      "ffplay",
      [
        "-autoexit",
        "-nodisp",
        "-loglevel",
        "error",
        "-f",
        "s16le",
        "-ar",
        String(sampleRate),
        "-ac",
        "1",
        "-i",
        "pipe:0",
      ],
      {
        stdio: ["pipe", "ignore", "ignore"],
      },
    );

    if (!ffplay.stdin) {
      throw new Error("ffplay stdin unavailable for TTS playback");
    }

    const ws = await this.client.tts.websocket();

    try {
      for await (const message of ws.generate({
        model_id: modelId,
        transcript: text,
        voice: { mode: "id", id: voiceId },
        output_format: {
          container: "raw",
          encoding: "pcm_s16le",
          sample_rate: sampleRate,
        },
      })) {
        if (message.type === "chunk" && message.audio) {
          ffplay.stdin.write(message.audio);
        }
      }
    } finally {
      ffplay.stdin.end();
      ws.close();
      await once(ffplay, "close");
    }
  }
}

export async function chooseSpeaker(options: {
  textOnly: boolean;
  cartesiaApiKey?: string;
  cartesiaVoiceId?: string;
}): Promise<Speaker> {
  if (options.textOnly) {
    return new SilentSpeaker();
  }

  if (process.env.VOCAL_REVIEW_FORCE_LOCAL_TTS === "1") {
    return new MacSaySpeaker();
  }

  if (options.cartesiaApiKey) {
    const ffplayCheck = await runCommand("sh", ["-lc", "command -v ffplay"], { timeoutMs: 5_000 });
    if (ffplayCheck.code === 0) {
      return new CartesiaStreamingSpeaker(options.cartesiaApiKey, {
        voiceId: options.cartesiaVoiceId,
      });
    }
  }

  return new MacSaySpeaker();
}
