import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { randomUUID } from "node:crypto";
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

export class VoiceInputChannel implements InputChannel {
  readonly label = "voice" as const;

  constructor(
    private readonly terminal: Terminal,
    private readonly openAiApiKey: string,
    private readonly maxSeconds = 18,
  ) {}

  private async ffmpegAvailable(): Promise<boolean> {
    const result = await runCommand("sh", ["-lc", "command -v ffmpeg"], { timeoutMs: 5_000 });
    return result.code === 0;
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

    const preface = await this.terminal.ask(
      "Press Enter to record now (up to 18s), or type your response directly",
    );
    if (preface.trim()) return preface.trim();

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

export function buildInputChannel(options: {
  terminal: Terminal;
  textOnly: boolean;
  openAiApiKey?: string;
}): InputChannel {
  if (options.textOnly || !options.openAiApiKey) {
    return new TextInputChannel(options.terminal);
  }

  return new VoiceInputChannel(options.terminal, options.openAiApiKey);
}
