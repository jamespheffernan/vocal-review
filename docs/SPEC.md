# Vocal Review v1.1 Specification

## Goal
Deliver a trustworthy weekly GTD review system that feels conversational, stays state-safe, and can be used from CLI or desktop.

## Core Execution Model
- Deterministic state machine controls traversal and progression.
- Intent layer maps natural language to explicit operations.
- All writes are staged first, then applied only after final commit confirmation.

## Voice Stack
- STT primary: Deepgram live streaming (`nova-3`)
- STT fallback: Whisper file transcription (OpenAI)
- TTS primary: Cartesia websocket streaming playback
- TTS fallback: macOS `say`

## Intent Pipeline
1. Rule parser executes first.
2. If unknown/ambiguous, OpenAI structured intent fallback executes.
3. If confidence is low, system requests clarification.

## OmniFocus Integration
- Read active projects/tasks via `of` CLI
- Writes:
  - task creation
  - project status updates
  - inbox capture
  - mark reviewed (JXA)
  - mark complete (JXA)

## Interfaces
- CLI session runner (`bun run start`)
- Tauri control shell (`desktop/`) with:
  - start/stop review process
  - live output stream
  - response input
  - transcript browser

## Reliability Rules
- Never write without explicit confirmation.
- Never silently drop unparsed intent.
- Always persist transcript with staged/apply records.
