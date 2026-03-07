#!/usr/bin/env bun
import { MacSaySpeaker, SilentSpeaker } from "./audio/speaker.js";
import { parseArgs, toSessionOptions } from "./config.js";
import { buildInputChannel } from "./io/input.js";
import { Terminal } from "./io/terminal.js";
import { OfCliClient } from "./omni/ofCliClient.js";
import { OmniFocusService } from "./omni/service.js";
import { WeeklyReviewSession } from "./review/session.js";

function printHelp(): void {
  console.log(`Vocal Review\n
Usage:
  bun run start -- [options]

Options:
  --text-only                  Disable voice input capture (TTS still available)
  --dry-run                    Do not write to OmniFocus when applying actions
  --limit <n>                  Limit number of projects in this review
  --include-folders <csv>      Review only these folders
  --exclude-folders <csv>      Skip these folders
  --of-path <path>             Path to OmniFocus CLI binary
  --session-dir <path>         Directory for markdown session logs
  --help                       Show this help

Environment:
  OPENAI_API_KEY               Enables voice input transcription mode
  OF_CLI_PATH                  Default OmniFocus CLI path override
  VOCAL_REVIEW_SESSION_DIR     Default session output directory
`);
}

async function main(): Promise<void> {
  if (process.argv.includes("--help")) {
    printHelp();
    return;
  }

  const parsed = parseArgs(process.argv.slice(2));
  const options = toSessionOptions(parsed);

  const terminal = new Terminal();

  try {
    const input = buildInputChannel({
      terminal,
      textOnly: options.textOnly,
      openAiApiKey: process.env.OPENAI_API_KEY,
    });

    const speaker = options.textOnly ? new SilentSpeaker() : new MacSaySpeaker();

    const ofClient = new OfCliClient(options.ofPath);
    const service = new OmniFocusService(ofClient);

    const session = new WeeklyReviewSession(service, terminal, speaker, input, options);
    const result = await session.run();

    terminal.print(`Session file: ${result.transcriptPath}`);
  } catch (error) {
    terminal.print(`Fatal error: ${String(error)}`);
    process.exitCode = 1;
  } finally {
    terminal.close();
  }
}

await main();
