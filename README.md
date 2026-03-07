# Vocal Review

Voice-first GTD weekly review assistant for OmniFocus, with a deterministic review engine, staged commits, streaming voice providers, and a desktop control shell.

## Highlights
- Deterministic weekly-review traversal across active OmniFocus projects
- Intent-safe action staging with explicit final commit gate
- OmniFocus read/write integration (`of` CLI + JXA for review completion)
- Streaming voice stack:
  - STT: Deepgram (`nova-3`) live transcription (fallback: Whisper file transcription)
  - TTS: Cartesia streaming websocket playback (fallback: macOS `say`)
- LLM intent fallback (OpenAI) when rule parsing is ambiguous or uncertain
- Markdown transcript saved for every session
- Tauri desktop app (`desktop/`) for live session control + transcript browsing

## Monorepo Layout
- `src/` core review engine and CLI
- `tests/` unit tests for parser, resolver, staging, and state machine
- `desktop/` Tauri v2 desktop shell
- `docs/SPEC.md` technical specification

## Requirements
- macOS (OmniFocus + JXA scripting)
- Bun 1.2+
- OmniFocus CLI installed (`~/.bun/bin/of`)
- Optional voice + LLM providers:
  - `DEEPGRAM_API_KEY`
  - `CARTESIA_API_KEY`
  - `OPENAI_API_KEY`
- `ffmpeg` (voice capture) and `ffplay` (Cartesia playback)

## Install
```bash
bun install
bun run desktop:install
```

## CLI Usage
```bash
bun run start -- --dry-run
```

Useful flags:
```bash
--text-only
--dry-run
--limit 25
--include-folders "Business Ventures & Career,Home & Lifestyle"
--exclude-folders "Someday"
--of-path ~/.bun/bin/of
--session-dir ~/Documents/Vocal\ Review/sessions
--list-audio-devices
```

## Voice Provider Selection
At runtime, provider choice is automatic:
1. Input (`STT`):
- `DEEPGRAM_API_KEY` set -> streaming Deepgram mic capture
- else `OPENAI_API_KEY` set -> Whisper file transcription
- else -> text input

2. Output (`TTS`):
- `CARTESIA_API_KEY` + `ffplay` present -> Cartesia websocket streaming playback
- else -> macOS `say`

TTS timeout control:
- `VOCAL_REVIEW_TTS_TIMEOUT_MS` default is `12000`
- set to a larger value (e.g. `12000`) for slower voices/networks
- set to `0` or negative to disable TTS timeout
- if network TTS fails/times out, the app automatically attempts local macOS `say` fallback
- if network TTS fails once, it is disabled for the rest of that session to avoid repeated stalls
- set `VOCAL_REVIEW_FORCE_LOCAL_TTS=1` to bypass network TTS entirely

Voice input controls:
- `bun run start -- --list-audio-devices` shows available AVFoundation mic indexes
- `VOCAL_REVIEW_AUDIO_DEVICE_INDEX` selects an index from that list
- `VOCAL_REVIEW_AUDIO_INPUT` overrides with a full ffmpeg avfoundation input spec (example: `none:1`)
- `VOCAL_REVIEW_DIALOGUE_MODE=rapid|coach` tunes conversation style (`rapid` default, `coach` always confirms intent)
- if voice capture fails, check macOS Microphone permissions and try another device index

## LLM Intent Fallback
When deterministic parser output is ambiguous or unknown, the app can call OpenAI for structured intent extraction.

Environment:
- `OPENAI_API_KEY`
- optional `OPENAI_INTENT_MODEL` (default `gpt-4.1-mini`)

Safety behavior:
- low-confidence LLM extraction is treated as unknown and triggers clarification
- no writes occur until final commit confirmation

## Desktop Shell (Tauri)
Run desktop app:
```bash
bun run desktop:dev
```

Build desktop app:
```bash
bun run desktop:build
```

Desktop features:
- Start/stop review sessions against the core CLI engine
- Stream live session output in-app
- Send user responses line-by-line
- Browse and open saved transcript files

## Write Operations
- Create task in project (`of task create`)
- Update project status (`of project update`)
- Add inbox item (`of inbox add`)
- Mark project reviewed (JXA: update `lastReviewDate` + `nextReviewDate`)
- Mark project complete (JXA `markComplete`)

## Session Output
Saved to:
- `~/Documents/Vocal Review/sessions/<timestamp>.md`

Includes:
- metadata
- staged action list
- apply results
- full transcript

## Quality Gates
```bash
bun run typecheck
bun test
```

Desktop compile checks:
```bash
bun --cwd desktop run build
cargo check --manifest-path desktop/src-tauri/Cargo.toml
```
