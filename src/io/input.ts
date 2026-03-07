import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { randomUUID } from "node:crypto";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { DeepgramClient } from "@deepgram/sdk";
import { type AudioInputDevice, formatAudioDeviceList, listAvfoundationAudioDevices } from "./audioDevices.js";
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

function formatError(error: unknown): string {
  if (error instanceof Error) return error.message;
  if (typeof error === "string") return error;

  if (error && typeof error === "object") {
    const maybeCode = "code" in error ? String((error as { code?: unknown }).code) : undefined;
    const maybeReason = "reason" in error ? String((error as { reason?: unknown }).reason) : undefined;
    const maybeMessage = "message" in error ? String((error as { message?: unknown }).message) : undefined;

    const parts = [maybeCode, maybeReason, maybeMessage].filter(Boolean);
    if (parts.length) return parts.join(" ");

    try {
      return JSON.stringify(error);
    } catch {
      return String(error);
    }
  }

  return String(error);
}

function normalizeDeviceIndex(rawValue: string): string {
  return rawValue.replace(/^:+/, "").trim();
}

abstract class BaseVoiceInputChannel implements InputChannel {
  readonly label = "voice" as const;
  private audioDevices: AudioInputDevice[] | null = null;
  private resolvedAudioInput: { specifier: string; label: string } | null = null;
  private printedAudioInput = false;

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

  private async loadAudioDevices(): Promise<AudioInputDevice[]> {
    if (this.audioDevices !== null) return this.audioDevices;
    try {
      this.audioDevices = await listAvfoundationAudioDevices();
    } catch {
      this.audioDevices = [];
    }
    return this.audioDevices;
  }

  private async resolveAudioInput(): Promise<{ specifier: string; label: string }> {
    if (this.resolvedAudioInput) return this.resolvedAudioInput;

    const explicitInput = process.env.VOCAL_REVIEW_AUDIO_INPUT?.trim();
    if (explicitInput) {
      this.resolvedAudioInput = {
        specifier: explicitInput,
        label: `'${explicitInput}' from VOCAL_REVIEW_AUDIO_INPUT`,
      };
      return this.resolvedAudioInput;
    }

    const devices = await this.loadAudioDevices();
    const explicitIndexRaw = process.env.VOCAL_REVIEW_AUDIO_DEVICE_INDEX?.trim();
    if (explicitIndexRaw) {
      const explicitIndex = normalizeDeviceIndex(explicitIndexRaw);
      const matched = devices.find((device) => device.index === explicitIndex);
      this.resolvedAudioInput = {
        specifier: `:${explicitIndex}`,
        label: matched
          ? `'${matched.name}' [${matched.index}] from VOCAL_REVIEW_AUDIO_DEVICE_INDEX`
          : `index ${explicitIndex} from VOCAL_REVIEW_AUDIO_DEVICE_INDEX`,
      };
      return this.resolvedAudioInput;
    }

    if (devices.length) {
      const first = devices[0];
      this.resolvedAudioInput = {
        specifier: `:${first.index}`,
        label: `auto-selected '${first.name}' [${first.index}]`,
      };
      return this.resolvedAudioInput;
    }

    this.resolvedAudioInput = {
      specifier: ":0",
      label: "fallback index 0 (no device list available)",
    };
    return this.resolvedAudioInput;
  }

  protected async getAudioInputSpecifier(): Promise<string> {
    const resolved = await this.resolveAudioInput();
    if (!this.printedAudioInput) {
      this.printedAudioInput = true;
      this.terminal.print(`[voice] using audio input ${resolved.label}.`);
    }
    return resolved.specifier;
  }

  protected async printMicrophoneHint(): Promise<void> {
    this.terminal.print(
      "[voice] Check macOS microphone permissions for the app and ffmpeg, and verify input device index.",
    );

    const devices = await this.loadAudioDevices();
    if (devices.length) {
      this.terminal.print(`[voice] available audio devices: ${formatAudioDeviceList(devices)}`);
      this.terminal.print("[voice] Set VOCAL_REVIEW_AUDIO_DEVICE_INDEX to one of these indexes.");
    } else {
      this.terminal.print("[voice] Could not list AVFoundation audio devices from ffmpeg.");
    }
  }

  abstract captureResponse(): Promise<string>;
}

export class WhisperFileInputChannel extends BaseVoiceInputChannel {
  constructor(terminal: Terminal, private readonly openAiApiKey: string, maxSeconds = 18) {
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
    const audioInput = await this.getAudioInputSpecifier();

    this.terminal.print("Recording... Speak naturally.");

    const record = await runCommand(
      "ffmpeg",
      [
        "-f",
        "avfoundation",
        "-i",
        audioInput,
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
      const stderrSnippet = record.stderr.split("\n").slice(-8).join(" ").trim();
      this.terminal.print(`Recording failed. ${stderrSnippet || ""}`.trim());
      await this.printMicrophoneHint();
      return this.terminal.ask("Your response");
    }

    try {
      const transcript = await this.transcribe(audioPath);
      this.terminal.print(`Heard: ${transcript || "(empty)"}`);

      if (!transcript) {
        this.terminal.print("[voice] No speech detected from microphone capture.");
        await this.printMicrophoneHint();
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
  private deepgramDisabled = false;
  private deepgramDisableReason: string | null = null;

  constructor(
    terminal: Terminal,
    private readonly deepgramApiKey: string,
    private readonly openAiFallbackApiKey?: string,
    maxSeconds = 18,
  ) {
    super(terminal, maxSeconds);
  }

  private async fallbackCapture(): Promise<string> {
    if (this.openAiFallbackApiKey) {
      this.terminal.print("Using Whisper fallback for input.");
      const whisperFallback = new WhisperFileInputChannel(
        this.terminal,
        this.openAiFallbackApiKey,
        this.maxSeconds,
      );
      return whisperFallback.captureResponse();
    }

    return this.terminal.ask("Your response");
  }

  private async withTimeout<T>(promise: Promise<T>, timeoutMs: number, label: string): Promise<T> {
    let timeoutId: ReturnType<typeof setTimeout> | undefined;
    try {
      const timeoutPromise = new Promise<T>((_, reject) => {
        timeoutId = setTimeout(() => reject(new Error(`${label} timed out after ${timeoutMs}ms`)), timeoutMs);
      });

      return await Promise.race([promise, timeoutPromise]);
    } finally {
      if (timeoutId) clearTimeout(timeoutId);
    }
  }

  private async streamTranscription(audioInput: string): Promise<string> {
    const deepgram = new DeepgramClient({ apiKey: this.deepgramApiKey });
    this.terminal.print("[voice] connecting to Deepgram...");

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
    let socketError: string | undefined;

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

    socket.on("error", (error) => {
      socketError = String(error);
    });

    socket.connect();
    await this.withTimeout(socket.waitForOpen(), 10_000, "Deepgram connection");
    this.terminal.print("[voice] recording...");

    const ffmpeg = spawn(
      "ffmpeg",
      [
        "-nostdin",
        "-f",
        "avfoundation",
        "-i",
        audioInput,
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

    let ffmpegStderr = "";
    ffmpeg.stderr.on("data", (chunk) => {
      // Consume stderr to avoid backpressure; keep a short tail for diagnostics.
      ffmpegStderr += String(chunk);
      if (ffmpegStderr.length > 4000) {
        ffmpegStderr = ffmpegStderr.slice(ffmpegStderr.length - 4000);
      }
    });

    let bytesSent = 0;

    try {
      if (!ffmpeg.stdout) {
        throw new Error("ffmpeg stdout unavailable");
      }

      for await (const chunk of ffmpeg.stdout) {
        bytesSent += chunk.length;
        socket.sendMedia(chunk as Buffer);
      }

      const [exitCode] = (await once(ffmpeg, "close")) as [number | null, NodeJS.Signals | null];
      if (exitCode !== 0) {
        const stderrSnippet = ffmpegStderr.split("\n").slice(-10).join(" ").trim();
        throw new Error(`ffmpeg exited with code ${exitCode ?? -1}. ${stderrSnippet}`.trim());
      }

      if (bytesSent === 0) {
        throw new Error("No audio bytes were captured from ffmpeg.");
      }

      this.terminal.print("[voice] finalizing transcript...");
      socket.sendFinalize({ type: "Finalize" });
      socket.sendCloseStream({ type: "CloseStream" });
      await new Promise((resolve) => setTimeout(resolve, 1200));
    } finally {
      socket.close();
    }

    const transcript = [...finalParts, interim].join(" ").trim();
    if (!transcript && socketError) {
      throw new Error(`Deepgram websocket error: ${socketError}`);
    }

    if (!transcript) {
      throw new Error("No speech detected from microphone capture.");
    }

    return transcript;
  }

  async captureResponse(): Promise<string> {
    const hasFfmpeg = await this.ffmpegAvailable();
    if (!hasFfmpeg) {
      this.terminal.print("Voice capture unavailable (ffmpeg not installed). Falling back to text input.");
      return this.terminal.ask("Your response");
    }

    if (this.deepgramDisabled) {
      this.terminal.print(
        `Deepgram disabled for this session (${this.deepgramDisableReason ?? "previous error"}).`,
      );
      return this.fallbackCapture();
    }

    const preface = await this.prefaceCapturePrompt();
    if (preface) return preface;

    const audioInput = await this.getAudioInputSpecifier();
    this.terminal.print("Listening with Deepgram... Speak naturally.");

    try {
      const transcript = await this.withTimeout(
        this.streamTranscription(audioInput),
        (this.maxSeconds + 15) * 1000,
        "Deepgram transcription",
      );
      this.terminal.print(`Heard: ${transcript || "(empty)"}`);

      const accepted = await this.terminal.confirm("Use this transcript?", true);
      return accepted ? transcript : this.terminal.ask("Please type your response");
    } catch (error) {
      this.deepgramDisabled = true;
      this.deepgramDisableReason = formatError(error);
      this.terminal.print(`Deepgram streaming failed (${this.deepgramDisableReason}).`);
      this.terminal.print("Deepgram is disabled for the rest of this session.");
      await this.printMicrophoneHint();
      return this.fallbackCapture();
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
    return new DeepgramStreamingInputChannel(
      options.terminal,
      options.deepgramApiKey,
      options.openAiApiKey,
    );
  }

  if (options.openAiApiKey) {
    return new WhisperFileInputChannel(options.terminal, options.openAiApiKey);
  }

  return new TextInputChannel(options.terminal);
}
