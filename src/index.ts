#!/usr/bin/env bun
import { chooseSpeaker } from "./audio/speaker.js";
import { parseArgs, toSessionOptions } from "./config.js";
import { IntentResolver } from "./dialogue/intentResolver.js";
import { OpenAiIntentExtractor } from "./dialogue/llmIntent.js";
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
  OPENAI_API_KEY               Enables Whisper voice fallback + LLM intent fallback
  OPENAI_INTENT_MODEL          Override intent fallback model (default gpt-4.1-mini)
  DEEPGRAM_API_KEY             Enables streaming STT (preferred voice input mode)
  CARTESIA_API_KEY             Enables Cartesia streaming TTS
  CARTESIA_VOICE_ID            Optional Cartesia voice id override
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
      deepgramApiKey: process.env.DEEPGRAM_API_KEY,
    });

    const speaker = await chooseSpeaker({
      textOnly: options.textOnly,
      cartesiaApiKey: process.env.CARTESIA_API_KEY,
      cartesiaVoiceId: process.env.CARTESIA_VOICE_ID,
    });

    const ofClient = new OfCliClient(options.ofPath);
    const service = new OmniFocusService(ofClient);

    const llmExtractor = process.env.OPENAI_API_KEY
      ? new OpenAiIntentExtractor(process.env.OPENAI_API_KEY)
      : undefined;
    const intentResolver = new IntentResolver(llmExtractor);

    const session = new WeeklyReviewSession(
      service,
      terminal,
      speaker,
      input,
      intentResolver,
      options,
    );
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
