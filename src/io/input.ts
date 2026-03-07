import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { randomUUID } from "node:crypto";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { DeepgramClient } from "@deepgram/sdk";
import { Terminal } from "./terminal.js";
import { runCommand } from "../util/command.js";

export interface InputChannel {
  captureResponse(): Promise<string>;
  label: "text" | "voice";
}

export class TextInputChannel implements InputChannel {
  readonly label = "text" as const;

  constructor(private readonly terminal: Terminal) {}

  async captureResponse(): Promise<string> {
    return this.terminal.ask("Your response");
  }
}

abstract class BaseVoiceInputChannel implements InputChannel {
  readonly label = "voice" as const;

  constructor(protected readonly terminal: Terminal, protected readonly maxSeconds = 18) {}

  protected async ffmpegAvailable(): Promise<boolean> {
    const result = await runCommand("sh", ["-lc", "command -v ffmpeg"], { timeoutMs: 5_000 });
    return result.code === 0;
  }

  protected async prefaceCapturePrompt(): Promise<string> {
    const preface = await this.terminal.ask(
      `Press Enter to record now (up to ${this.maxSeconds}s), or type your response directly`,
    );
    return preface.trim();
  }

  abstract captureResponse(): Promise<string>;
}

export class WhisperFileInputChannel extends BaseVoiceInputChannel {
  constructor(
    terminal: Terminal,
    private readonly openAiApiKey: string,
    maxSeconds = 18,
  ) {
    super(terminal, maxSeconds);
  }

  private async transcribe(audioPath: string): Promise<string> {
    const bytes = await fs.readFile(audioPath);
    const form = new FormData();
    form.append("model", "whisper-1");
    form.append("file", new Blob([bytes]), "utterance.m4a");

    const response = await fetch("https://api.openai.com/v1/audio/transcriptions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${this.openAiApiKey}`,
      },
      body: form,
    });

    if (!response.ok) {
      const body = await response.text();
      throw new Error(`Transcription failed: ${response.status} ${body}`);
    }

    const json = (await response.json()) as { text?: string };
    return (json.text ?? "").trim();
  }

  async captureResponse(): Promise<string> {
    const hasFfmpeg = await this.ffmpegAvailable();
    if (!hasFfmpeg) {
      this.terminal.print("Voice capture unavailable (ffmpeg not installed). Falling back to text input.");
      return this.terminal.ask("Your response");
    }

    const preface = await this.prefaceCapturePrompt();
    if (preface) return preface;

    const fileName = `vocal-review-${randomUUID()}.m4a`;
    const audioPath = path.join(os.tmpdir(), fileName);

    this.terminal.print("Recording... Speak naturally.");

    const record = await runCommand(
      "ffmpeg",
      [
        "-f",
        "avfoundation",
        "-i",
        ":0",
        "-t",
        String(this.maxSeconds),
        "-ac",
        "1",
        "-ar",
        "16000",
        "-y",
        audioPath,
      ],
      { timeoutMs: (this.maxSeconds + 6) * 1000 },
    );

    if (record.code !== 0) {
      this.terminal.print("Recording failed. Falling back to text.");
      return this.terminal.ask("Your response");
    }

    try {
      const transcript = await this.transcribe(audioPath);
      this.terminal.print(`Heard: ${transcript || "(empty)"}`);

      if (!transcript) {
        return this.terminal.ask("I didn't catch that. Type your response");
      }

      const accepted = await this.terminal.confirm("Use this transcript?", true);
      return accepted ? transcript : this.terminal.ask("Please type your response");
    } finally {
      await fs.rm(audioPath, { force: true });
    }
  }
}

export class DeepgramStreamingInputChannel extends BaseVoiceInputChannel {
  constructor(
    terminal: Terminal,
    private readonly deepgramApiKey: string,
    maxSeconds = 18,
  ) {
    super(terminal, maxSeconds);
  }

  private async streamTranscription(): Promise<string> {
    const deepgram = new DeepgramClient({ apiKey: this.deepgramApiKey });

    const socket = await deepgram.listen.v1.connect({
      model: "nova-3",
      Authorization: `Token ${this.deepgramApiKey}`,
      language: "en",
      punctuate: "true",
      smart_format: "true",
      interim_results: "true",
      endpointing: 300,
      sample_rate: 16000,
      encoding: "linear16",
    });

    const finalParts: string[] = [];
    let interim = "";

    socket.on("message", (message) => {
      if (message.type !== "Results") return;
      const transcript = message.channel.alternatives[0]?.transcript?.trim() ?? "";
      if (!transcript) return;

      if (message.is_final || message.speech_final) {
        finalParts.push(transcript);
        interim = "";
      } else {
        interim = transcript;
      }
    });

    socket.connect();
    await socket.waitForOpen();

    const ffmpeg = spawn(
      "ffmpeg",
      [
        "-f",
        "avfoundation",
        "-i",
        ":0",
        "-t",
        String(this.maxSeconds),
        "-ac",
        "1",
        "-ar",
        "16000",
        "-f",
        "s16le",
        "-acodec",
        "pcm_s16le",
        "-",
      ],
      {
        stdio: ["ignore", "pipe", "pipe"],
      },
    );

    ffmpeg.stderr.on("data", () => {
      // Consume stderr to avoid backpressure; output is mostly ffmpeg progress noise.
    });

    try {
      if (!ffmpeg.stdout) {
        throw new Error("ffmpeg stdout unavailable");
      }

      for await (const chunk of ffmpeg.stdout) {
        socket.sendMedia(chunk as Buffer);
      }

      await once(ffmpeg, "close");
      socket.sendFinalize({ type: "Finalize" });
      socket.sendCloseStream({ type: "CloseStream" });
    } finally {
      socket.close();
    }

    return [...finalParts, interim].join(" ").trim();
  }

  async captureResponse(): Promise<string> {
    const hasFfmpeg = await this.ffmpegAvailable();
    if (!hasFfmpeg) {
      this.terminal.print("Voice capture unavailable (ffmpeg not installed). Falling back to text input.");
      return this.terminal.ask("Your response");
    }

    const preface = await this.prefaceCapturePrompt();
    if (preface) return preface;

    this.terminal.print("Listening with Deepgram... Speak naturally.");

    try {
      const transcript = await this.streamTranscription();
      this.terminal.print(`Heard: ${transcript || "(empty)"}`);

      if (!transcript) {
        return this.terminal.ask("I didn't catch that. Type your response");
      }

      const accepted = await this.terminal.confirm("Use this transcript?", true);
      return accepted ? transcript : this.terminal.ask("Please type your response");
    } catch (error) {
      this.terminal.print(`Deepgram streaming failed (${String(error)}). Falling back to text.`);
      return this.terminal.ask("Your response");
    }
  }
}

export function buildInputChannel(options: {
  terminal: Terminal;
  textOnly: boolean;
  openAiApiKey?: string;
  deepgramApiKey?: string;
}): InputChannel {
  if (options.textOnly) {
    return new TextInputChannel(options.terminal);
  }

  if (options.deepgramApiKey) {
    return new DeepgramStreamingInputChannel(options.terminal, options.deepgramApiKey);
  }

  if (options.openAiApiKey) {
    return new WhisperFileInputChannel(options.terminal, options.openAiApiKey);
  }

  return new TextInputChannel(options.terminal);
}
