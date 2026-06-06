---
title: "Vocal Review native rebuild architecture and implementation plan"
type: feat
status: active
date: 2026-06-04
origin: docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md
---

# Vocal Review native rebuild architecture and implementation plan

## Summary

Rebuild Vocal Review as a native macOS SwiftUI app with a deterministic review engine, an LLM-backed `submit_turn` brain, staged and verified writes to OmniFocus plus Obsidian, and on-device voice first. The old Bun, TypeScript, and Tauri implementation is removed rather than migrated; only the product intent and the UX spec carry forward.

The MVP is Stage A from the UX spec: kickoff, per-project review, and a per-stage commit gate. The architecture below is deliberately wider than Stage A where the later stages need early seams: EventKit, Someday/Maybe, Obsidian notes, turn-taking modes, and transcript replay all get first-class protocols from the start.

---

## Problem Frame

The previous app failed because it treated conversation as a rule-parser-first intent enum and treated the desktop app as a shell around a brittle CLI. The rebuild needs to make the conversational brain the product while keeping all real-world writes boring, staged, auditable, and reversible before commit.

The source UX spec owns the experience, facilitation style, and spoken behavior. This plan owns the implementation architecture: native app shape, state machine, LLM contract, persistence, OmniFocus automation, Obsidian integration, voice stack, distribution constraints, and test strategy.

---

## Requirements

**Native rebuild**

- R1. The repository replaces the old Bun, TypeScript, and Tauri implementation with a native macOS SwiftUI app; no old application code, tests, or runtime assumptions are reused.
- R2. The first usable build ships Stage A only: kickoff, project walk, and per-stage commit gate, while preserving architectural seams for the full 11-step GTD review.
- R3. The app presents the living canvas from the UX spec: focus object, Obsidian project page content, staged rail with retract controls, progress, transcript ribbon, and clear mic state.
- R4. Anything possible by voice must also be possible by mouse or keyboard against the same engine actions, not a separate UI-only path.

**Conversational brain**

- R5. Every user utterance produces exactly one LLM `submit_turn` result containing `operations[]`, `flow_signal`, `spoken_reply`, and optional clarification fields.
- R6. The LLM may decompose one utterance into multiple operations, but it never receives or returns raw OmniFocus ids; it uses short context refs such as `T2` and `S1`.
- R7. The deterministic engine owns stage, step, focus selection, allowed operations, legal transitions, confirmation state, and commit timing.
- R8. There is no rule-parser-first path and no fixed intent enum controlling dialogue. Rules exist only as validation and safety gates after the LLM output.
- R9. Assistant phrasing starts fully LLM-generated from a static, cacheable system prompt and per-step intent context.

**Safety and persistence**

- R10. No operation writes to OmniFocus, Obsidian, or Calendar at turn time. All write operations enter a staged buffer first.
- R11. Destructive or irreversible operations enter a pending-confirmation state and become staged only after inline confirmation.
- R12. Commit is per-stage. Each stage reads back a TTS-friendly summary by operation type, applies only after confirmation, and verifies writes before claiming success.
- R13. Session state, staged operations, transcript turns, prompt versions, and applied operation records autosave continuously and are resumable after quit or crash.
- R14. The app never claims a change was saved, applied, or committed until the integration layer has verified the live system state.

**Data systems**

- R15. OmniFocus remains the source of truth for tasks and projects. Reads and writes use Omni Automation through Apple Events `evaluate javascript`, with a dedicated AppleScript path for mark-reviewed.
- R16. Inbox reads filter to remaining and incomplete items, excluding completed and dropped tasks.
- R17. Calendar access is read-only through EventKit and is used only for review context and derived staged task operations.
- R18. Obsidian stores project-page notes, `## Pulse Check — YYYY-MM-DD` sections, and the two Someday/Maybe databases.
- R19. The app reuses the existing OmniFocus-to-Obsidian sync mapping and schemas; it does not build a competing sync system.

**Voice and evaluation**

- R20. The MVP voice stack uses AutoImproveRecorder's current local Parakeet.cpp mode by default, reusing the installed `~/Library/Application Support/AutoImproveRecorder/ParakeetCpp` runtime. On this machine that currently resolves to Parakeet.cpp Fast. AVSpeech remains the single TTS implementation, with a tuned voice/rate configuration. There is no provider cascade.
- R21. The architecture exposes a hosted voice seam so Deepgram Flux plus Cartesia can replace the voice IO later without changing review semantics. Apple Speech is retained as the single offline fallback for hosted STT experiments, not as a default cascade.
- R22. Push-to-talk, tap-to-toggle, and open-mic all implement one `TurnController` contract so turn-taking can be feel-tested independently from prompt changes.
- R23. Transcript replay and golden op-set evaluation are implemented early enough to drive prompt iteration before broad feature expansion.

---

## Open Decisions Resolved

| Decision | Resolution | Rationale |
|---|---|---|
| App Sandbox and distribution | Ship the MVP as a direct-download, notarized, hardened-runtime macOS app with App Sandbox off. Use the Apple Events entitlement and TCC prompts for OmniFocus automation. Treat Mac App Store sandboxing as a later distribution experiment. | OmniFocus Apple Events are core to the product. A sandboxed Mac App Store build would depend on fragile scripting or temporary exception entitlements, while a direct-download build keeps the real automation path reliable. EventKit and security-scoped vault access still keep their APIs sandbox-ready where practical. |
| Obsidian write path | Use a user-selected vault bookmark and a narrow `ObsidianWriter` that edits only approved Markdown regions and Someday folders, protected by the existing sync lock. Keep `ObsidianPluginWriter` as a later drop-in, but do not make a plugin mandatory for MVP. | Obsidian URI is useful for opening notes, but it is not sufficient for atomic read-modify-write, verification, or preserving sync-managed frontmatter. The current sync preserves everything below the project heading, so appending Pulse Checks below that heading is compatible when locked and verified. |
| Drop from OmniFocus when shelving | `move_to_someday(project)` creates or updates the Obsidian Someday note first, then sets the OmniFocus project status to `dropped`; it does not delete the project. | The UX spec says drop is a status, not `.drop()` or deletion. Existing sync behavior archives done and dropped projects, preserving body content and audit history. Deletion would blur "shelved intentionally" with "missing from OmniFocus." |
| General vs. KitchenLux Someday routing | Route deterministically from project metadata: KitchenLux OmniFocus folder, tag, project name prefix/alias, or existing Obsidian mapping routes to `Someday-Maybe/KitchenLux/`; everything else routes to `Someday-Maybe/`. If signals conflict, ask one clarification before staging. | Routing should not be a free LLM choice because it affects the data sink. The LLM can surface ambiguity, but the engine computes the route from metadata and validates it. |
| LLM provider and model | Use Codex App Server as the local prototype brain transport so the app can use the signed-in Codex/ChatGPT account instead of requiring `OPENAI_API_KEY`. Keep OpenAI Responses API with current frontier `gpt-5.5` as the direct fallback, and keep Anthropic, Gemini, and Ollama-local brains behind the same `LLMBrain` contract. Choose the production default by golden replay quality. | The brain is the product, so the first remote model should optimize instruction following and multi-intent decomposition over cost. Codex App Server is a good local development path but is experimental; local Ollama is still required, but it must pass the golden op-set eval before it can stage operations by default. |

---

## High-Level Technical Design

```mermaid
flowchart TB
  UI["SwiftUI living canvas"] --> Engine["ReviewEngine actor"]
  Voice["TurnController + AppleVoiceStack"] --> Engine
  Engine --> Brain["LLMBrain submit_turn"]
  Brain --> OpenAI["OpenAI Responses API"]
  Engine --> Store["SessionStore SQLite + transcript export"]
  Engine --> Buffer["StagingBuffer"]
  Engine --> Commit["CommitCoordinator"]
  Commit --> OF["OmniFocusAutomationClient"]
  Commit --> Obs["ObsidianVaultClient"]
  Commit --> Cal["EventKitCalendarReader"]
  OF --> Omni["OmniFocus via Apple Events"]
  Obs --> Vault["Obsidian vault + existing OF sync conventions"]
  Cal --> Calendar["Calendar database"]
```

The app is split into a UI target, a pure core package, integration adapters, and replay/eval tooling. The `ReviewEngine` is an actor so turns are serialized even when STT partials, UI clicks, LLM calls, and commit operations arrive on different tasks.

The engine flow per finalized utterance is:

1. The active `TurnController` emits a transcript and ASR confidence.
2. `ReviewEngine` builds a `TurnContextEnvelope` from current stage, focus object, recent turns, short refs, and staged buffer refs.
3. `LLMBrain` sends static instructions plus the volatile envelope to `submit_turn`.
4. `TurnValidator` checks schema, allowed operation set, legal refs, confidence, confirmation needs, and legal `flow_signal`.
5. Valid operations become `PendingConfirmation` or `StagedOperation` records. Invalid or ambiguous returns become one clarification turn.
6. `SessionStore` writes the full turn, validation result, staged diff, and prompt version in one transaction.
7. The canvas updates and `AVSpeechSynthesizer` speaks the model-generated reply.
8. The engine applies only legal flow progression after staging and autosave complete.

```mermaid
stateDiagram-v2
  [*] --> Kickoff
  Kickoff --> ProjectWalk: jump_to_projects
  Kickoff --> GetClear: full_review_later
  ProjectWalk --> ProjectDecision
  ProjectDecision --> ProjectDecision: stay_or_clarify
  ProjectDecision --> InlineConfirm: destructive_op
  InlineConfirm --> ProjectDecision: confirmed_or_retracted
  ProjectDecision --> StageCommitGate: stage_complete_or_wrap
  StageCommitGate --> ProjectWalk: commit_failed_retry
  StageCommitGate --> Close: stage_committed_mvp
  GetClear --> StageCommitGate
```

Stage A is the MVP path. Later stages add nodes to the same state machine rather than changing the `submit_turn` contract.

---

## Key Technical Decisions

- KTD1. SwiftUI app with Swift Concurrency and XCTest: The native app target owns UI and permissions, while core review logic lives in testable Swift packages. AppKit is used only where SwiftUI lacks macOS-specific affordances, such as permission prompts, Apple Events, or first-responder key handling.
- KTD2. SQLite-backed session store: Use a small SQLite layer for `ReviewSession`, `TranscriptTurn`, `StagedOperation`, `AppliedOperation`, and prompt metadata. This is more explicit than SwiftData for audit logs, crash recovery, replay fixtures, and command-line eval tooling.
- KTD3. `ReviewEngine` as the only mutation boundary: UI controls, text fallback, voice turns, and replay all call the same engine APIs. This prevents click parity from creating shadow behavior.
- KTD4. `submit_turn` is a typed function-call result, not a live tool: The model emits desired operations only. The app validates and stages them; the model never invokes OmniFocus or Obsidian.
- KTD5. Static prompt plus volatile envelope: The system prompt and few-shots are versioned resources. Current stage, focus refs, staged refs, recent turns, and ASR confidence live only in the per-turn envelope.
- KTD6. Short refs are generated per turn: `ReferenceResolver` maps `T1`, `P1`, `S1`, and similar refs to stable internal ids and live external ids. Refs are regenerated as focus changes and are persisted with each turn for audit.
- KTD7. Operation policy matrix in code: Allowed operations, destructive confirmation, required fields, valid targets, and legal stage transitions are defined in Swift, not prompt prose.
- KTD8. Direct-download distribution first: Apple Events to OmniFocus are too central to let Mac App Store sandboxing drive the MVP architecture. The code still isolates permissions and vault access so a sandbox experiment is possible later.
- KTD9. OmniFocus automation through Apple Events, not CLI: The app uses `evaluate javascript` against OmniFocus for normal reads and writes and a dedicated AppleScript command for mark-reviewed. The existing `of` CLI may remain part of the external sync system but is not a Vocal Review dependency.
- KTD10. Obsidian writes preserve sync-owned zones: The app never rewrites sync frontmatter or headings on project pages. It appends user-zone Pulse Checks and creates Someday note files with the observed Base frontmatter keys.
- KTD11. Hosted voice is an adapter replacement: The review engine consumes `SpeechTurn` and emits `SpokenReply`. Parakeet.cpp/AVSpeech is the MVP adapter; Deepgram/Cartesia can replace voice IO without touching stage logic or prompts.

---

## Data Model

Core records:

- `ReviewSession`: id, created date, active stage, active step, elapsed time, prompt version, model, status, last autosave.
- `ReviewStageRun`: stage id, started date, completed date, commit status, focus ordering snapshot.
- `FocusObject`: project, inbox task, waiting-for item, someday item, calendar event, or checklist item.
- `TurnContextEnvelope`: serializable context sent to the LLM, including short refs and recent turns.
- `TranscriptTurn`: user transcript, ASR confidence, assistant reply, raw LLM result, validation result, latency metrics.
- `StagedOperation`: operation type, stage id, target snapshot, short description, confirmation state, validation metadata, retraction state.
- `AppliedOperation`: staged op id, sink, external id, verification result, failure details, applied date.
- `PromptVersion`: system prompt id, few-shot id, submit schema id, model id.

Operation states:

```mermaid
stateDiagram-v2
  [*] --> Proposed
  Proposed --> PendingConfirmation: destructive_or_low_confidence
  Proposed --> Staged: safe_and_valid
  PendingConfirmation --> Staged: user_confirms
  PendingConfirmation --> Retracted: user_denies
  Staged --> Retracted: user_retracts
  Staged --> Applying: stage_commit_confirmed
  Applying --> Applied: verified
  Applying --> Failed: write_or_verify_failed
  Failed --> Staged: retry
```

Commit is a transaction at the app level, not a distributed transaction across OmniFocus and Obsidian. Each operation is applied in deterministic order with precondition checks and per-op verification. If a later operation fails, the app reports the exact partial state and keeps failed operations staged for retry rather than pretending the stage committed cleanly.

---

## Integration Design

### OmniFocus

`OmniFocusAutomationClient` exposes typed methods for reads and writes:

- `loadReviewSnapshot()`
- `loadActiveProjects()`
- `loadProjectDetail(projectID:)`
- `loadRemainingInboxTasks()`
- `createInboxTask(_:)`
- `createProject(_:)`
- `createTask(in: title: flag: tag:)`
- `markTaskDone(_:)`
- `setProjectStatus(_:, status:)`
- `setDate(_:, kind:, date:)`
- `addWaitingFor(_:)`
- `markProjectReviewed(_:)`

Implementation notes:

- Use Apple Events to send `evaluate javascript` to OmniFocus and return JSON strings for Swift decoding.
- Store Omni Automation JavaScript snippets as app resources under `VocalReview/Integrations/OmniFocus/Scripts/`.
- Filter inbox reads by remaining/incomplete status; completed and dropped items are excluded.
- Use preconditions at commit time: the project or task must still exist, the target status must still make sense, and a task cannot be marked done twice silently.
- `mark_project_reviewed` uses AppleScript to set last review date to now and clear next review date so OmniFocus recomputes it.
- Acquire the same automation lock name used by the existing sync before live writes so Vocal Review and the sync do not race OmniFocus automation.

### Obsidian

`ObsidianVaultClient` is configured during onboarding from a user-selected vault. It stores a bookmark, validates the expected Base files and sync root, and exposes:

- `findProjectPage(ofID:)`
- `readProjectPage(ofID:)`
- `appendPulseCheck(ofID: markdown:)`
- `createSomedayNote(scope: payload:)`
- `updateSomedayNote(scope: ofID: payload:)`
- `findSomedayItem(scope: idOrTitle:)`

Write rules:

- Project page writes append below the project heading, preserving sync-managed frontmatter and title.
- Pulse Check headings use the exact house convention `## Pulse Check — YYYY-MM-DD`.
- General Someday notes use the general Base schema: `base`, `of_id` or `omnifocus-project-id`, `status`, `omnifocus_link`, and optional note body.
- KitchenLux Someday notes use the KitchenLux Base schema: `base`, `OF-ID`, `Status`, `Note`, `OmniFocus Link`, `Last edit`, and `Sync Hash`.
- `move_to_someday` writes the Someday note and verifies it before setting the OmniFocus project to dropped.
- `activate_someday` creates an active OmniFocus project first, then updates the Someday note with the new OF id/link and status.
- Obsidian URI is used to open the resulting note for user visibility, not as the main write mechanism.

### EventKit

`CalendarReviewClient` is read-only and is not part of Stage A. It requests full calendar access only when the user enables calendar review steps because EventKit has no read-only access tier. It emits normalized look-back and look-ahead focus objects; any tasks derived from calendar context become staged OmniFocus operations.

### Voice

Protocols:

- `SpeechTranscriber`: starts/stops capture and emits partial/final transcripts with confidence.
- `SpeechSynthesizer`: speaks one reply, supports cancellation, and reports first-audio latency.
- `TurnController`: owns turn mode state and produces finalized `SpeechTurn` values.

MVP adapters:

- `LocalParakeetCppTranscriber` using the AutoImproveRecorder Parakeet.cpp runtime and AIR's current mode, defaulting to the local fast 110M model for the voice-coach loop.
- `AppleSpeechSynthesizer` using `AVSpeechSynthesizer` with a preferred English voice and faster-than-default rate.
- `PushToTalkTurnController` as the default.
- `TapToToggleTurnController` and `OpenMicTurnController` behind settings flags for feel testing.

Hosted adapter seam:

- `HostedSpeechTranscriber` can wrap Deepgram Flux later.
- `HostedSpeechSynthesizer` can wrap Cartesia later.
- The offline fallback for hosted mode is the Apple on-device adapter. In MVP, Parakeet.cpp is the only active STT provider, so there is no cascade.

---

## Implementation Units

### U1. Repository reset and native app skeleton

- **Goal:** Remove old application code and create the native macOS app structure without reusing the Bun/Tauri implementation.
- **Files:** Delete `src/`, `tests/`, `desktop/`, `package.json`, `tsconfig.json`, `bun.lock`, and old runtime-specific config. Keep `docs/plans/`. Create `VocalReview.xcodeproj`, `VocalReview/`, `VocalReviewCore/`, `VocalReviewIntegrations/`, `VocalReviewTests/`, `VocalReviewCoreTests/`, `VocalReviewReplay/`, and `README.md`.
- **Test Scenarios:** The app builds and launches to a functional empty canvas; no old TypeScript or Tauri source is imported by any target; README names the UX spec and this plan as the current source of truth.
- **Verification:** `xcodebuild` builds app and test targets; repository file list no longer contains old app/runtime paths.

### U2. Core domain model, operation vocabulary, and policy matrix

- **Goal:** Define the typed GTD review domain, staged operation types, flow signals, confirmation policies, and legal per-step operation sets.
- **Files:** `VocalReviewCore/Domain/ReviewSession.swift`, `VocalReviewCore/Domain/ReviewStage.swift`, `VocalReviewCore/Domain/FocusObject.swift`, `VocalReviewCore/Operations/ReviewOperation.swift`, `VocalReviewCore/Operations/OperationPolicy.swift`, `VocalReviewCore/Operations/FlowSignal.swift`, `VocalReviewCoreTests/OperationPolicyTests.swift`.
- **Test Scenarios:** Each UX spec operation is represented; destructive status/drop operations require confirmation; ordinary stage flow operations are not staged writes; illegal operations for a step are rejected; raw external ids cannot appear in LLM-facing operation payloads.
- **Verification:** Unit tests cover every operation in UX spec section 6.

### U3. Session store, autosave, transcript, and resumability

- **Goal:** Persist every turn, staged operation, prompt version, and applied record with crash-safe autosave and Markdown transcript export.
- **Files:** `VocalReviewCore/Persistence/SessionStore.swift`, `VocalReviewCore/Persistence/SQLiteSessionStore.swift`, `VocalReviewCore/Persistence/TranscriptExporter.swift`, `VocalReviewCoreTests/SessionStoreTests.swift`, `VocalReviewCoreTests/TranscriptExporterTests.swift`.
- **Test Scenarios:** A turn and its staged operations save atomically; retracted operations remain in the audit trail; a session resumes to the same stage/focus/buffer; Markdown transcript includes user turns, assistant replies, staged records, applied records, and model/prompt versions; failed writes are preserved for retry.
- **Verification:** Tests run against an in-memory store and a temporary file-backed store.

### U4. Deterministic review engine and Stage A state machine

- **Goal:** Implement the actor that drives kickoff, project walk, inline confirmation, retraction, legal progression, and per-stage commit gating.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Engine/StageMachine.swift`, `VocalReviewCore/Engine/TurnValidator.swift`, `VocalReviewCore/Engine/ReferenceResolver.swift`, `VocalReviewCoreTests/StageMachineTests.swift`, `VocalReviewCoreTests/TurnValidatorTests.swift`.
- **Test Scenarios:** `advance` moves to the next project only from legal substates; illegal `flow_signal` values are ignored or converted to clarification; ambiguous refs trigger clarification; multi-operation turns stage all valid operations in order; `retract(S1)` removes only the targeted staged op; pending confirmations do not commit or stage destructive ops until confirmed.
- **Verification:** Unit tests cover kickoff, project walk, wrap, go back, inline confirm, and stage commit gate.

### U5. LLM `submit_turn` brain and prompt/eval harness

- **Goal:** Build the OpenAI Responses client, strict `submit_turn` schema, prompt resources, fake client, transcript replay CLI, and golden op-set tests.
- **Files:** `VocalReviewCore/Brain/LLMClient.swift`, `VocalReviewCore/Brain/OpenAIResponsesClient.swift`, `VocalReviewCore/Brain/SubmitTurnSchema.swift`, `VocalReview/Resources/Prompts/submit_turn_v1.md`, `VocalReview/Resources/Prompts/submit_turn_examples_v1.jsonl`, `VocalReviewReplay/main.swift`, `Fixtures/golden-opsets/stage-a-project-walk.jsonl`, `VocalReviewCoreTests/SubmitTurnSchemaTests.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`.
- **Test Scenarios:** The client forces one `submit_turn` call; model output with multiple operations decodes cleanly; low confidence returns clarify; prompt version is stamped on each transcript; replay can run with fake model outputs in CI; live replay is opt-in behind an API key and reports diffs without mutating local systems.
- **Verification:** CI-safe fake replay tests pass before any OmniFocus or voice integration exists.

### U6. OmniFocus automation client

- **Goal:** Implement live OmniFocus reads/writes through Apple Events, JSON-returning omnijs snippets, mark-reviewed AppleScript, and write verification.
- **Files:** `VocalReviewIntegrations/OmniFocus/OmniFocusAutomationClient.swift`, `VocalReviewIntegrations/OmniFocus/AppleEventOmniRunner.swift`, `VocalReview/Resources/OmniFocusScripts/read_review_snapshot.js`, `VocalReview/Resources/OmniFocusScripts/apply_operation.js`, `VocalReview/Resources/OmniFocusScripts/mark_reviewed.applescript`, `VocalReviewTests/OmniFocusAutomationClientTests.swift`.
- **Test Scenarios:** Remaining inbox read excludes completed/dropped tasks; active project snapshot includes project metadata, limited remaining tasks, status, last-reviewed, and stalled signal; applying a task creation returns and verifies the new id; dropped status uses project status; mark-reviewed updates review dates; Automation denial returns a user-facing recoverable error.
- **Verification:** Unit tests use a fake runner; live smoke tests are opt-in and never run in CI by default.

### U7. Obsidian vault integration and Someday/Maybe routing

- **Goal:** Implement vault validation, project page lookup, Pulse Check append, Someday note creation/update, deterministic KitchenLux routing, and sync locking.
- **Files:** `VocalReviewIntegrations/Obsidian/ObsidianVaultClient.swift`, `VocalReviewIntegrations/Obsidian/ObsidianRouter.swift`, `VocalReviewIntegrations/Obsidian/MarkdownFrontmatter.swift`, `VocalReviewIntegrations/Obsidian/SyncLock.swift`, `VocalReviewTests/ObsidianVaultClientTests.swift`, `VocalReviewTests/ObsidianRouterTests.swift`.
- **Test Scenarios:** The vault validator finds both Base schemas; project page appends preserve frontmatter and heading; Pulse Check headings match the convention; general Someday notes use general keys; KitchenLux notes use KitchenLux keys; conflicting route signals produce clarification; `move_to_someday` fails before OmniFocus mutation if Obsidian write verification fails.
- **Verification:** Tests use fixture vaults under `Fixtures/obsidian-vault/`, not the live vault.

### U8. Commit coordinator and integration-safe apply flow

- **Goal:** Apply staged operations per stage across OmniFocus and Obsidian with ordering, preconditions, verification, partial-failure handling, and transcript records.
- **Files:** `VocalReviewCore/Commit/CommitCoordinator.swift`, `VocalReviewCore/Commit/CommitPlan.swift`, `VocalReviewCore/Commit/CommitVerifier.swift`, `VocalReviewCoreTests/CommitCoordinatorTests.swift`.
- **Test Scenarios:** Non-destructive operations apply without extra confirmation after stage commit; destructive operations cannot apply unless confirmed inline; commit summary groups by type; failed operation remains staged with failure detail; successful operations record external ids; the assistant reply after commit uses verified applied counts only.
- **Verification:** Fake OmniFocus and Obsidian clients simulate success, failure, and partial failure.

### U9. SwiftUI living canvas and click parity

- **Goal:** Build a functional native UI that reflects engine state and can drive the same actions as voice.
- **Files:** `VocalReview/VocalReviewApp.swift`, `VocalReview/UI/ReviewCanvasView.swift`, `VocalReview/UI/FocusPaneView.swift`, `VocalReview/UI/StagedRailView.swift`, `VocalReview/UI/TranscriptRibbonView.swift`, `VocalReview/UI/MicStateView.swift`, `VocalReview/UI/OnboardingView.swift`, `VocalReviewTests/ReviewCanvasViewTests.swift`.
- **Test Scenarios:** Focus pane updates on project advance; staged rail retract invokes engine retraction; transcript ribbon shows recent turns and live captions; mic state has unambiguous idle/listening/thinking/speaking states; keyboard/text fallback submits to the same engine turn path.
- **Verification:** UI smoke tests launch the app with fake clients and a fixture session.

### U10. On-device voice stack and swappable turn controllers

- **Goal:** Implement local Parakeet.cpp STT, AVSpeech TTS, Apple Speech offline fallback, and all three turn modes behind the shared interfaces.
- **Files:** `VocalReviewIntegrations/Voice/SpeechTranscriber.swift`, `VocalReviewIntegrations/Voice/LocalParakeetCppTranscriber.swift`, `VocalReviewIntegrations/Voice/AppleSpeechTranscriber.swift`, `VocalReviewIntegrations/Voice/SpeechSynthesizer.swift`, `VocalReviewIntegrations/Voice/AppleSpeechSynthesizer.swift`, `VocalReviewIntegrations/Voice/TurnController.swift`, `VocalReviewIntegrations/Voice/PushToTalkTurnController.swift`, `VocalReviewIntegrations/Voice/TapToToggleTurnController.swift`, `VocalReviewIntegrations/Voice/OpenMicTurnController.swift`, `VocalReviewTests/TurnControllerTests.swift`.
- **Test Scenarios:** Push-to-talk preserves long thinking pauses; tap-to-toggle endpoints after configured silence; open-mic suppresses assistant speech echo enough for an experiment arm; cancellation stops TTS; partial captions update without submitting a turn; no fallback cascade is attempted.
- **Verification:** Unit tests use fake audio/transcript streams; manual feel tests record latency metrics to transcripts.

### U11. Permissions, onboarding, and settings

- **Goal:** Implement first-run permission flow for microphone, speech, Automation to OmniFocus, optional Calendar, Obsidian vault access, OpenAI API key, voice choice, and turn mode.
- **Files:** `VocalReview/Onboarding/PermissionCoordinator.swift`, `VocalReview/Onboarding/AutomationPermissionProbe.swift`, `VocalReview/Onboarding/KeychainAPIKeyStore.swift`, `VocalReview/Settings/AppSettings.swift`, `VocalReviewTests/PermissionCoordinatorTests.swift`.
- **Test Scenarios:** Automation denied explains OmniFocus permission and offers retry; calendar can be skipped; vault bookmark persists and revalidates; missing API key blocks brain calls but not fixture replay; voice test completes one round trip before first review.
- **Verification:** Fake permission providers cover denial, retry, and granted paths.

### U12. EventKit and later review stages

- **Goal:** Add Stage B through Stage D on the same engine, including inbox-to-zero, mind-sweep, action lists, calendar look-back/ahead, waiting-for, Someday/Maybe, new ideas, and checklists.
- **Files:** `VocalReviewCore/Stages/GetClearStage.swift`, `VocalReviewCore/Stages/GetCurrentStage.swift`, `VocalReviewCore/Stages/GetCreativeStage.swift`, `VocalReviewIntegrations/Calendar/EventKitCalendarReader.swift`, `VocalReviewCoreTests/GetClearStageTests.swift`, `VocalReviewCoreTests/GetCurrentStageTests.swift`, `VocalReviewCoreTests/GetCreativeStageTests.swift`.
- **Test Scenarios:** Inbox processing follows one decision per turn; mind-sweep trigger batches do not create ops from rambling; calendar steps read but never write calendar events; waiting-for uses the `Waiting` tag; Someday activation creates an active OF project; new ideas capture to inbox.
- **Verification:** Golden op-set fixtures expand beyond Stage A before the stages ship.

---

## Acceptance Examples

- AE1. Given the user says "Call the plumber, tile is done, and put the whole remodel on hold until spring" while reviewing a project, when `submit_turn` returns three operations, then the engine stages the next action and task completion, requests inline confirmation for the project status/date change, and stays on the project until confirmation is resolved.
- AE2. Given the LLM returns `target_ref: "T9"` when only `T1` through `T3` exist, when validation runs, then no operation is staged and the assistant asks one clarification question.
- AE3. Given a completed OmniFocus inbox item exists, when the app reads inbox count, then that item is excluded from the remaining inbox list.
- AE4. Given the user shelves a KitchenLux project, when the stage commits, then the app writes a KitchenLux Someday note, verifies it, sets the OmniFocus project to dropped, verifies it no longer appears active, and records both applied operations.
- AE5. Given the app crashes after three turns and before commit, when reopened, then the same focus object, staged rail, transcript, and pending confirmations are restored and no live writes have occurred.
- AE6. Given OpenAI returns a spoken reply that says "saved", when validation runs, then the app rejects or rewrites the reply before TTS because uncommitted staged operations are not saved.
- AE7. Given the user switches from push-to-talk to tap-to-toggle, when a turn completes, then the same engine path, prompt, validation, staging, and TTS reply are used.

---

## Scope Boundaries

**MVP scope**

- Native macOS app shell and functional canvas.
- Stage A review only.
- Text fallback plus on-device voice.
- Real OmniFocus reads/writes behind staged commit.
- Real Obsidian project notes and Someday note writes behind staged commit.
- Transcript replay and golden op-set eval.

**Deferred for later**

- Visual polish beyond clean native functionality.
- Hosted STT/TTS upgrade.
- Mac App Store sandbox distribution.
- Full Stage B/C/D behavior after Stage A validates the brain and commit model.
- Simulated reviewer nightly eval and judge LLM scoring after golden op-sets are stable.

**Outside this product identity**

- A generic task manager integration layer.
- A rule-parser-first command assistant.
- Calendar writing.
- Replacing the existing OmniFocus-to-Obsidian sync system.

---

## Risks and Dependencies

| Risk | Mitigation |
|---|---|
| Apple Events permission or sandboxing blocks OmniFocus automation. | Choose direct-download non-sandboxed MVP, probe permission during onboarding, and keep clear retry/error states. |
| LLM latency misses the spoken target. | Use compact cached instructions, small volatile context, low-latency reasoning settings, and latency metrics per turn. Evaluate smaller models only against golden op-sets. |
| LLM emits unsafe or overconfident operations. | Validate operation schema, refs, allowed ops, confidence, and destructive confirmation in code before staging. |
| Obsidian sync races project-page note appends. | Use the existing sync lock convention and preserve only user-zone content below the heading. |
| Someday note schemas drift. | Validate Base files during onboarding and fail writes with an explicit setup error if required fields are missing. |
| Partial commit across OmniFocus and Obsidian leaves mixed state. | Apply operations in deterministic order, verify each write, record partial success, and keep failed ops staged for retry. |
| Voice endpointing cuts off thinking pauses. | Default to push-to-talk, keep tap/open-mic behind settings, and evaluate turn-taking separately from prompt quality. |
| Golden tests become flaky against a live LLM. | Keep fake-output tests in CI, run live LLM replay as an opt-in eval, and stamp prompt/model versions on every result. |

---

## Documentation and Operational Notes

- The app README should name `docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md` as the UX source of truth and this plan as the architecture source.
- The old `docs/SPEC.md` should be deleted or clearly replaced during U1 so implementers do not accidentally revive the old rule-parser/voice-cascade model.
- Live integration tests must be opt-in and clearly marked because they touch real OmniFocus or the live Obsidian vault.
- Session transcripts should export to a user-visible app data location and also remain queryable in the local session store.
- Prompt resources and schema versions should be treated as product artifacts, not incidental config.

---

## Sources and Research

- Origin UX spec: `docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md`.
- Codex handoff: `docs/plans/2026-06-04-codex-handoff.md`.
- OpenAI Responses API and model docs: [Responses API](https://platform.openai.com/docs/api-reference/responses/create), [Function calling](https://platform.openai.com/docs/guides/function-calling?api-mode=responses), [Models](https://platform.openai.com/docs/models).
- Apple platform docs: [Apple Events entitlement](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.security.automation.apple-events), [App Sandbox temporary Apple Event exceptions](https://developer.apple.com/library/archive/documentation/Miscellaneous/Reference/EntitlementKeyReference/Chapters/AppSandboxTemporaryExceptionEntitlements.html), [SpeechAnalyzer](https://developer.apple.com/documentation/speech/speechanalyzer), [AVSpeechSynthesizer](https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer), [EventKit access](https://developer.apple.com/documentation/eventkit/accessing-the-event-store).
- OmniFocus automation docs: [OmniFocus Project](https://www.omni-automation.com/omnifocus/project.html), [OmniFocus Task](https://www.omni-automation.com/omnifocus/task.html), [AppleScript changes in OmniFocus](https://support.omnigroup.com/omnifocus-applescript-changes/).
- Obsidian docs: [Obsidian URI](https://obsidian.md/help/uri), [Bases](https://obsidian.md/help/bases), [Bases syntax](https://obsidian.md/help/bases/syntax), [Plugin Vault API](https://docs.obsidian.md/Plugins/Vault).
