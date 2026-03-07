# Vocal Review v1 Specification

## Product Goal
Run a complete GTD weekly review through natural conversation, backed by live OmniFocus data, with strong safety before writes.

## Core UX
1. User starts a session from terminal (`bun run start`).
2. Assistant greets and announces session scope.
3. For each active project, assistant provides short context and asks focused review questions.
4. User responds by voice or text.
5. Assistant stages changes (next actions, status updates, review markers) and reads them back.
6. End-of-session summary lists all proposed writes.
7. Writes are only applied after explicit commit confirmation.
8. Transcript and summary are saved to disk.

## Functional Requirements
- Read active projects and project tasks from OmniFocus.
- Mark projects reviewed in OmniFocus.
- Create next actions in specific projects.
- Optional project status changes (active/on hold/dropped/completed).
- Brain-dump capture to OmniFocus inbox.
- Dry-run mode to test flow without writes.

## Safety Model
- Tier 1: Low risk actions auto-stage (review marker).
- Tier 2: Medium risk actions verbal read-back (new task creation).
- Tier 3: Final commit gate before any write.
- Rollback behavior: if commit fails partway, transcript includes per-action failure records.

## Technical Design
- Runtime: Bun + TypeScript.
- Dialogue: deterministic review state machine + intent parser.
- Input: text by default, optional voice transcription path.
- Output: terminal + optional TTS (`say`).
- OmniFocus read/write:
  - Reads and task creation via `~/.bun/bin/of` CLI.
  - Project review mark via JXA (`osascript -l JavaScript`) by setting `lastReviewDate` and recalculating `nextReviewDate`.
- Storage:
  - Session transcript markdown in `~/Documents/Vocal Review/sessions/`.
  - Optional local JSON snapshot alongside transcript.

## Reliability Targets
- Never lose project traversal state in-session.
- Never write without explicit final confirmation.
- Never silently drop intent parsing failures; ask clarifying question.

## Out of Scope (v1)
- Multi-user accounts
- GUI desktop shell
- Cloud sync/telemetry

