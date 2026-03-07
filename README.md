# Vocal Review

Voice-first GTD weekly review assistant for OmniFocus.

This app runs your weekly review as a conversation while keeping a deterministic workflow and safe write model.

## What It Does
- Loads active projects from OmniFocus
- Walks through projects one by one with guided prompts
- Captures decisions (next actions, hold/complete intent, inbox capture)
- Stages all actions before writing
- Requires explicit end-of-session commit
- Writes a markdown transcript of the full session

## Why This Architecture
- **State machine controls progression** so no projects are lost or skipped accidentally.
- **Intent parser controls actions** so natural input maps to explicit operations.
- **Staging + final commit** prevents accidental writes.
- **Transcript-first logging** provides accountability and review history.

## Requirements
- macOS (OmniFocus + JXA scripting)
- Bun 1.2+
- OmniFocus CLI installed (`~/.bun/bin/of`)
- Optional for voice input transcription:
  - `OPENAI_API_KEY`
  - `ffmpeg` in PATH

## Install
```bash
bun install
```

## Run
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
```

## Command Modes
- Default: TTS enabled (`say`), text input unless voice transcription is configured.
- Voice input mode: enabled automatically when `OPENAI_API_KEY` is set and `ffmpeg` is available.
- `--text-only`: disables speech output and uses text prompts only.

## Safety Model
1. Actions are staged during conversation.
2. The app prints a full write preview.
3. Nothing is written until final confirmation.
4. `--dry-run` simulates apply and writes transcript only.

## Write Operations
- Create task in project (`of task create`)
- Update project status (`of project update`)
- Add inbox item (`of inbox add`)
- Mark project reviewed (JXA sets `lastReviewDate` and recalculates `nextReviewDate`)
- Mark project complete (JXA `markComplete`)

## Session Output
Session markdown is saved to:
- `~/Documents/Vocal Review/sessions/<timestamp>.md`

Each file contains:
- Session metadata
- Staged actions
- Apply results
- Full transcript (assistant/user/system turns)

## Development
Run tests:
```bash
bun test
```

Run typecheck:
```bash
bun run typecheck
```

## Next Enhancements
- Streaming STT/TTS providers (Deepgram/Cartesia)
- LLM intent extraction fallback for complex utterances
- Desktop UI shell (Tauri)
- Adaptive review pacing and interruption support
