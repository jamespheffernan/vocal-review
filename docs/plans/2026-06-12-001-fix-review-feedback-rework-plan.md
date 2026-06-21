---
title: "fix: Address full-audit feedback and reviewed-project bookkeeping"
type: fix
date: 2026-06-12
---

# fix: Address full-audit feedback and reviewed-project bookkeeping

## Summary

This plan groups the full-audit review into seven implementation tracks: review bookkeeping, voice turn-taking, confirmation policy, coach judgment, compound operations, UI visibility, and backend/voice foundations. The immediate trust repair is that the reviewed projects from session `3AC42567-0EF3-4983-A5EC-35BB30829ECF` were not all marked reviewed after the S35 commit failure, even though the app later showed the review as closed.

---

## Problem Frame

The Turf Review decision was `Rework`. The user feedback says the app cut speech off too often, asked for confirmation too often, hid new edits at the bottom of the right rail, failed to update the main task panel clearly, misread recurring actions as stale, missed 2-minute action opportunities, stumbled on project-plus-action turns, and needs a real backend and voice path.

The saved session adds a hard data-integrity issue. It has 34 focus objects and 37 applied staged operations, but the event log shows the original commit failed at S35 before `commit.reviewBookkeeping.started` could run. The session now reports `close`, so the UI can overclaim that reviewed projects were marked reviewed.

---

## Requirements

### Review Integrity

- R1. A closed review must mark every reviewed OmniFocus project reviewed, with read-after-write verification.
- R2. If a commit fails and later resumes, review bookkeeping must resume idempotently instead of being skipped.
- R3. Session `3AC42567-0EF3-4983-A5EC-35BB30829ECF` needs a one-time repair path that marks the 34 reviewed projects reviewed and records evidence.

### Conversation And Voice

- R4. Auto-listening must stop cutting off trailing speech, especially before the user has finished a sentence.
- R5. The coach must reduce confirmation prompts for clear, reversible, high-confidence instructions.
- R6. Destructive or ambiguous changes still require confirmation, but the prompt must be short and varied.
- R7. The coach should avoid stale repeated phrases such as "What else should we decide here?" and "Is that still accurate..." when context already supports a lighter response.

### Coach Judgment

- R8. Recurring actions must distinguish old templates from old active instances: an old recurrence template is not stale by itself, but an old next instance should trigger normal stuck-action review.
- R9. Clear 2-minute actions should trigger an in-the-moment suggestion instead of routine capture.
- R10. Replacement instructions must update the existing task instead of creating a second task.
- R11. A single utterance that creates a project and gives the first action must stage both operations and attach the action to the staged project.
- R12. Good pushback and good waiting-on follow-up questions should remain available.

### UI And Trust

- R13. The right rail must show newest edits at the top and keep fresh changes visible without scrolling.
- R14. Staged edits must update the main panel where the user is looking, not only the rail.
- R15. The rail and main panel must distinguish staged, pending confirmation, applied, and bookkeeping changes without visual clutter.

### Backend And Voice Foundation

- R16. The app needs a real local backend boundary for session state, commit recovery, audit export, and replay.
- R17. Voice transcription needs a correction dictionary for names and recurring domain terms, including `Manon`.
- R18. The implementation must add replay coverage from the full-audit turns so these failures stay fixed.

---

## Key Technical Decisions

- KTD1. Treat reviewed-project marking as commit bookkeeping with its own durable state. It is not a normal staged user edit, and it must survive partial commit recovery.
- KTD2. Make commit recovery idempotent. Re-running a failed or repaired commit should skip already verified user operations and continue bookkeeping from the evidence ledger.
- KTD3. Keep the final commit gate. Reduce mid-review confirmation prompts, but preserve the final write approval before OmniFocus and Obsidian writes.
- KTD4. Put pacing in the voice layer, not only the prompt. The cutoff complaint points at trailing-silence timing and capture state, so prompt edits alone will not fix it.
- KTD5. Render newest rail rows first and project staged changes into the main panel. The rail remains the audit ledger; the main panel carries the live working state.
- KTD6. Separate recurrence template age from active-instance age. Recent completions or recurrence metadata should suppress stale-template prompts; an old live next instance still follows ordinary stale-action logic.
- KTD7. Build replay fixtures from the reviewed session before changing behavior. The audit annotations are the acceptance source for coach tone, confirmation friction, and compound-operation behavior.

---

## High-Level Technical Design

```mermaid
flowchart TB
  Session["Saved review session"] --> Engine["ReviewEngine"]
  Engine --> Staged["User staged operations"]
  Engine --> Bookkeeping["Reviewed-project bookkeeping ledger"]
  Staged --> Coordinator["CommitCoordinator"]
  Bookkeeping --> Coordinator
  Coordinator --> Omni["OmniFocus adapter"]
  Coordinator --> Obsidian["Obsidian applier"]
  Omni --> Evidence["AppliedOperation evidence"]
  Obsidian --> Evidence
  Evidence --> Store["SessionStore"]
  Store --> UI["Focus pane and right rail"]
```

```mermaid
flowchart TB
  Listening["Listening"] --> Speech["Voice activity detected"]
  Speech --> Grace["Trailing-silence grace window"]
  Grace --> Candidate["Candidate transcript"]
  Candidate --> Guard{"Likely complete?"}
  Guard -->|yes| Submit["Submit turn"]
  Guard -->|no| Continue["Keep listening"]
  Continue --> Speech
  Submit --> Coach["Coach result"]
```

---

## Implementation Units

### U1. Repair reviewed-project bookkeeping

- **Goal:** Ensure reviewed projects are marked reviewed after successful user-operation commits and after repaired partial commits.
- **Requirements:** R1, R2, R3.
- **Dependencies:** None.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Commit/CommitCoordinator.swift`, `VocalReviewCore/Persistence/SessionStore.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewTests/LiveOmniFocusOperationSuiteTests.swift`, `docs/omni-operation-contract.md`.
- **Approach:** Add durable bookkeeping evidence for reviewed-project mark operations. `commitStage` should calculate reviewed projects once, persist planned bookkeeping refs, apply them after user operations, and resume missing ones when the session has applied user operations but lacks verified reviewed marks. Add a one-time repair command or test-only harness for session `3AC42567-0EF3-4983-A5EC-35BB30829ECF`, then run live read-back against OmniFocus before calling the repair complete.
- **Patterns to follow:** Existing `reviewedProjectBookkeepingOperations()`, `CommitCoordinator.apply`, and the live operation suite's `markProjectReviewed` verification.
- **Test scenarios:** A full commit applies user operations and then marks all reviewed projects; a commit that fails before bookkeeping resumes and marks only missing projects; a session in `close` with applied user operations but no bookkeeping evidence is detected as needing repair; live OmniFocus read-back proves last review dates changed for sacrificial projects; a bookkeeping failure leaves the session out of `close` or shows an explicit repair-needed state.
- **Verification:** The repaired real session shows 34 verified reviewed-project marks or an explicit blocker listing the projects OmniFocus refused.

### U2. Fix voice cutoff and turn-taking

- **Goal:** Stop auto-submit from ending turns before the user finishes speaking.
- **Requirements:** R4, R18.
- **Dependencies:** None.
- **Files:** `VocalReview/UI/ReviewCanvasModel.swift`, `VocalReviewIntegrations/Voice/LocalParakeetCppTranscriber.swift`, `VocalReviewIntegrations/Voice/PushToTalkTurnController.swift`, `VocalReviewIntegrations/Voice/VoiceProtocols.swift`, `VocalReviewTests/LocalParakeetCppTranscriberTests.swift`.
- **Approach:** Replace the single trailing-silence threshold with a completion guard that considers minimum utterance length, recent voice activity, transcript growth, and end-of-sentence cues. Keep manual stop immediate. Record cutoff diagnostics so future audits can distinguish user interruption from model reply timing.
- **Patterns to follow:** Existing `TrailingSilenceAwareTurnController` and `voice.silenceAutoSubmit.triggered` event logging.
- **Test scenarios:** Auto-listen keeps recording across a short pause in a mid-sentence utterance; auto-listen submits after a complete short answer such as "yes"; manual stop submits immediately; empty transcript recovery still works; diagnostics include whether auto-submit fired from silence, manual stop, or transcript-complete logic.
- **Verification:** A local voice smoke session can speak a long sentence with pauses without the transcript cutting off.

### U3. Ratchet down confirmations

- **Goal:** Confirm only when the user needs protection, not when the user has already given a clear instruction.
- **Requirements:** R5, R6, R7, R12.
- **Dependencies:** U7.
- **Files:** `VocalReviewCore/Operations/OperationPolicy.swift`, `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewCoreTests/OperationPolicyTests.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewTests/OpenAIResponsesBrainTests.swift`, `VocalReviewTests/OpenRouterCoachBrainTests.swift`.
- **Approach:** Define a confirmation matrix by operation risk, reversibility, target clarity, and inline approval. Non-destructive edits, due dates, tag changes, and clear replacements should stage with a short acknowledgement. Project closure, deletion, Someday moves, low-confidence ASR, and ambiguous targets keep confirmation. Add reply templates that vary wording and avoid stale momentum questions.
- **Patterns to follow:** Existing `confirmationBypassReason`, `requiresConfirmation`, and prompt safety sections.
- **Test scenarios:** "Mark this project as complete" gets the right confirmation because it closes a project; "make that due today" stages without asking again; repeated direct instructions confirm an existing pending operation without an LLM call; low-confidence ASR still clarifies; replies do not use the two stale phrases caught in the review annotations.
- **Verification:** Replay of annotated turns shows fewer confirmation prompts while destructive changes still pause.

### U4. Improve coach judgment for stale, recurring, and 2-minute actions

- **Goal:** Make the coach smarter about action freshness and GTD next-action handling.
- **Requirements:** R8, R9, R12, R18.
- **Dependencies:** U7.
- **Files:** `VocalReviewCore/Domain/TaskSnapshot.swift`, `VocalReviewCore/Domain/ProjectSnapshot.swift`, `VocalReviewCore/Engine/ReviewSignalComputer.swift`, `VocalReviewIntegrations/OmniFocus/OmniFocusAutomationClient.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewCoreTests/ReviewSignalComputerTests.swift`, `VocalReviewTests/OmniFocusAutomationContractTests.swift`.
- **Approach:** Carry recurrence template metadata, active next-instance dates, and recent completion metadata into the project snapshot. Suppress "has been sitting" prompts when only the template is old or recent completions show a healthy recurrence. Keep stale-action prompts when the active next instance is old and untouched. Add a 2-minute-action signal for obvious short physical tasks, with coaching that suggests doing it now or deciding not to.
- **Patterns to follow:** Existing snapshot enrichment in `OmniFocusAutomationClient` and existing `ReviewSignalComputer` signals.
- **Test scenarios:** A recurring "pack pills" action with an old template and repeated completions does not get stale wording; a recurring action with an old active next instance does get stale wording; a non-recurring untouched action still gets stale wording; a 2-minute task prompts "do it now?" rather than capture; the coach can still push back on avoided projects; waiting-on follow-up keeps the useful question style from the review.
- **Verification:** Golden replay includes the recurring-action annotation and a 2-minute-action fixture.

### U5. Harden replacement and compound operations

- **Goal:** Preserve all intended edits in one utterance and avoid duplicate tasks when the user means replace.
- **Requirements:** R10, R11, R18.
- **Dependencies:** U3, U7.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Operations/OperationPolicy.swift`, `VocalReviewCore/Commit/CommitCoordinator.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewCoreTests/OperationPolicyTests.swift`.
- **Approach:** Keep `createProject` plus `createNextAction` as an ordered pair and make staged-project targeting explicit before commit. Strengthen replacement-language handling so "replace" routes to `updateTaskTitle` when a current task exists, but still clarifies when the target task is unclear.
- **Patterns to follow:** Existing `deterministicInboxProjectNextActionEdits`, staged-project dependency resolution in `CommitCoordinator`, and replacement checks in `OperationPolicy`.
- **Test scenarios:** Project outcome plus first action stages exactly two operations in order; the first action targets the staged project ref and resolves to the created project id at commit; "replace this with X" updates the existing task; "add another task" creates a new task; ambiguous replacement asks which action to replace.
- **Verification:** Replay of the session turn that created "Get class photo framed" and "Look up photo size" passes without losing either operation.

### U6. Redesign the right rail and main-panel staging feedback

- **Goal:** Make new edits visible where the user can review them immediately.
- **Requirements:** R13, R14, R15.
- **Dependencies:** U1 for bookkeeping state labels.
- **Files:** `VocalReview/UI/StagedRailView.swift`, `VocalReview/UI/FocusPaneView.swift`, `VocalReview/UI/ReviewCanvasView.swift`, `VocalReview/UI/Theme.swift`, `VocalReviewTests/LocalParakeetCppTranscriberTests.swift`.
- **Approach:** Sort rail rows newest-first, keep the fresh row pinned at the top, and move undo affordances close to each row. Expand the main panel's staged projection so created tasks, replacements, completions, due dates, status changes, notes, and reviewed marks visibly alter the current dossier. Use restrained animation on the affected row or hero panel.
- **Patterns to follow:** Existing `latestNextActionOperation`, `stagedCompletionOperations`, and `LedgerRow` transition behavior.
- **Test scenarios:** Newest staged row appears at the top; undo removes the correct newest row; a new next action changes the main hero immediately; a replacement updates the existing row instead of adding a duplicate visual row; a completed task moves to Earlier; pending confirmation is visually distinct from staged.
- **Verification:** Desktop screenshot review shows the latest edit without scrolling and the main panel reflects the same edit.

### U7. Add full-audit replay fixtures

- **Goal:** Turn the review annotations into executable acceptance coverage.
- **Requirements:** R5, R7, R8, R9, R10, R11, R18.
- **Dependencies:** None.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewCore/Fixtures/ReviewFixtures.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-feedback.md`.
- **Approach:** Encode the annotated turns as focused replay cases: cutoff-sensitive utterances, stale phrase avoidance, recurring-action freshness, confirmation burden, replacement, project-plus-action, and good-pushback retention. Use expected operation sets and banned spoken phrases rather than brittle full-response matching.
- **Patterns to follow:** Existing golden replay and coach eval artifacts.
- **Test scenarios:** Annotated "cut off" turns remain intact as input; banned phrases fail the replay; recurring-action fixtures fail if the coach treats an old template as stuck or ignores an old active next instance; project-plus-action fixture fails if either operation is missing; "Great push back" fixture fails if the coach becomes a clerk.
- **Verification:** The replay suite fails against at least one current behavior before implementation and passes after the relevant units land.

### U8. Add speech correction dictionary and backend boundary

- **Goal:** Stop name errors such as `Manhal` for `Manon` and move session state toward a real backend contract.
- **Requirements:** R16, R17.
- **Dependencies:** U2.
- **Files:** `VocalReview/UI/ReviewCanvasModel.swift`, `VocalReviewIntegrations/Voice/LocalParakeetCppTranscriber.swift`, `VocalReviewIntegrations/LLM/CodexAppServerBrain.swift`, `VocalReviewCore/Persistence/SessionStore.swift`, `VocalReviewTests/LocalParakeetCppTranscriberTests.swift`, `VocalReviewCoreTests/SessionStoreTests.swift`.
- **Approach:** Add a small user dictionary layer after transcription and before `submitText`, seeded from known tags, person names, and explicit corrections. Define the backend boundary as a local service or app-server interface that owns session load/save, replay, audit export, commit recovery, and voice transcript metadata.
- **Patterns to follow:** Existing `CodexAppServerBrain` boundary and `SessionStore` persistence contract.
- **Test scenarios:** "Manhal" corrects to "Manon" when the dictionary contains Manon; unrelated words do not over-correct; corrections are recorded in the audit trail; session save/load still works through the backend boundary; commit recovery can query backend state without loading SwiftUI.
- **Verification:** The annotated Manon turn replays with the corrected text and the correction appears in the audit log.

---

## Scope Boundaries

### In Scope

- Repairing the missed reviewed-project marks for the real June 12 session.
- Reducing confirmation burden without weakening the final commit gate.
- Fixing voice cutoff, coach semantics, right-rail order, and main-panel staged feedback.
- Adding replay coverage from the user's Turf Review annotations.

### Deferred to Follow-Up Work

- Full cross-device sync for sessions.
- A remote multi-user backend.
- Large visual redesign beyond the rail and main-panel staged-change feedback.
- Replacing OmniFocus as the source of truth.

---

## Risks And Dependencies

- **Live OmniFocus repair risk:** Marking reviewed is a real write. Mitigation: enumerate the exact project ids, run read-after-write verification, and keep an audit artifact.
- **Confirmation regression risk:** Reducing prompts can stage wrong edits faster. Mitigation: keep destructive and ambiguous operations behind confirmation and replay low-confidence ASR cases.
- **Voice timing risk:** Longer silence windows can make the app feel sluggish. Mitigation: use transcript-completion heuristics, not only a larger timeout.
- **Recurring metadata risk:** OmniFocus recurrence data may require extra automation fields. Mitigation: characterize the current script output before changing coach prompts.
- **UI trust risk:** Newest-first rail can confuse audit chronology. Mitigation: label rows by created time or staged ref while keeping the newest row visually first.

---

## Sources And Research

- `docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-feedback.md` captured the Turf Review decision, main feedback, and all 19 annotations.
- `VocalReviewCore/Engine/ReviewEngine.swift` owns turn submission, confirmation handling, commit, and reviewed-project bookkeeping.
- `VocalReview/UI/ReviewCanvasModel.swift` owns voice turn control, auto-listen, commit requests, and UI snapshot updates.
- `VocalReview/UI/StagedRailView.swift` and `VocalReview/UI/FocusPaneView.swift` own the right rail and main-panel staged projections.
- `VocalReviewCore/Operations/OperationPolicy.swift` owns confirmation and operation validation.
- `docs/omni-operation-contract.md` defines the live OmniFocus verification boundary.
