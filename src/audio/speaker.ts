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
