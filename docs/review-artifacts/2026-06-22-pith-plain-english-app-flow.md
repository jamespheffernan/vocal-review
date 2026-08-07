# Pith Plain-English App Flow

This explains the app as it exists in the repo on June 22, 2026. It focuses on the real runtime path: launch the macOS app, load real review data, talk or type, let the model decide meaning, stage exact operations, and write only at the commit gate.

The core product rule is simple:

> Pith may interpret and stage decisions during the review, but it must not write to OmniFocus or Obsidian until the final commit gate.

## One-Screen Summary

Pith has three big jobs.

1. Show the current review item: a project or an inbox capture.
2. Turn your spoken decision into one or more staged operations.
3. Apply those staged operations only after explicit commit.

The most important architecture choice is where meaning lives. The model owns meaning. Swift should not decide, from raw words, whether you meant "drop this", "move on", "turn this into a project", or "no, do this other thing instead." Swift should only shape, check, stage, and verify the model's proposed operations.

The intended pipeline is:

```text
model interprets -> deterministic normalizer tidies -> deterministic policy validates -> model repairs once if needed -> human clarifies if still unsafe -> app stages -> commit gate writes and verifies
```

## Diagram

```mermaid
flowchart TD
  A["Launch Pith"] --> B["Create SwiftUI window and ReviewCanvasModel"]
  B --> C["Select runtime profile"]
  C --> D["Build backend, model brain, voice, OmniFocus, Obsidian, audit file"]
  D --> E["Load review data"]
  E --> F{"Real data loaded?"}
  F -- "yes" --> G["Replace fixture data with real projects, inbox captures, tags, routes, repos"]
  F -- "no, real profile" --> H["Block review startup"]
  F -- "no, fixture profile" --> I["Use practice data"]
  G --> J["Seed first coach question"]
  I --> J
  J --> K["User speaks or types a turn"]
  K --> L{"Pending confirmation or commit gate?"}
  L -- "bare yes/no/commit" --> M["Authorization fast path"]
  L -- "ordinary decision" --> N["Build context envelope"]
  M --> Z["Persist session and update UI"]
  N --> O["Model returns spoken reply, flow signal, operation proposals"]
  O --> P["Normalize mechanical fields"]
  P --> Q["Validate stage legality, refs, required fields, safety"]
  Q --> R{"Valid?"}
  R -- "no" --> S["Send validation issue back to model once"]
  S --> P
  R -- "still no" --> T["Ask one human clarification"]
  R -- "yes" --> U["Stage operations only"]
  T --> Z
  U --> V{"Destructive?"}
  V -- "yes" --> W["Pending confirmation"]
  V -- "no" --> X["Visible staged row"]
  W --> Z
  X --> Y["Advance, stay, clarify, or wrap"]
  Y --> Z
  Z --> AA["Final commit gate"]
  AA --> AB{"Explicit commit?"}
  AB -- "no" --> AC["Keep staged, write nothing"]
  AB -- "yes" --> AD["Apply staged operations through adapters"]
  AD --> AE["Read back and verify every write"]
  AE --> AF["Mark reviewed bookkeeping"]
  AF --> AG["Close review and write audit"]
```

## Step-by-Step Flow

### 1. The app launches

The macOS app creates an app settings store and a review model. The window shows the main review canvas.

Plain English: Pith starts the shell, reads settings, and creates the object that will coordinate the review.

Source: `Pith/PithApp.swift`, `Pith/UI/ReviewCanvasModel.swift`

### 2. Pith chooses a runtime profile

The runtime profile decides which model provider, speech-to-text, text-to-speech, prompt version, schema version, timeout, and deterministic policy mode the app will use.

The current default deterministic policy mode is `disabled`. That matters. It means the normal path should be model-owned rather than keyword-owned.

Profiles include:

- `hosted-openrouter`: OpenRouter model calls, local Parakeet speech-to-text, Apple speech.
- `direct-openai`: OpenAI Responses API, local Parakeet speech-to-text, Apple speech.
- `fixture-offline`: deterministic fixture path for tests and replay.
- `dev-codex`: development-only Codex App Server path.

Plain English: before the review begins, Pith picks the brain and voice stack. If the required API key or profile setup is missing, startup blocks instead of silently pretending everything is fine.

Source: `PithBackend/Runtime/RuntimeProfile.swift`, `PithBackend/Runtime/AppBackendFactory.swift`

### 3. Pith builds the backend

The backend factory creates:

- A review session.
- A JSON session store.
- A model brain.
- A voice turn controller, if local voice is enabled.
- A speech synthesizer, if speech output is enabled.
- An OmniFocus client.
- An Obsidian client, if the vault is found.
- An operation applier that knows how to write to OmniFocus and Obsidian later.
- An audit file URL.

Plain English: this is the wiring stage. No review decision has happened yet. The app is just assembling the parts it will need.

Source: `PithBackend/Runtime/AppBackendFactory.swift`

### 4. Pith loads review data

When the UI starts the session, it asks the backend data loader for:

- Active OmniFocus projects due for review.
- Remaining unassigned OmniFocus inbox tasks.
- OmniFocus tags.
- OmniFocus routing destinations, including projects and single-action lists.
- Local GitHub repositories.
- Obsidian excerpts for matching project notes.

If real review data cannot load, a real profile blocks the session. The app does not fall back to practice data for a real review. Fixture mode can still use practice data.

Plain English: Pith must know what you are reviewing before the model sees a turn. If it cannot load real data, the honest result is "blocked", not a fake green run.

Source: `Pith/UI/ReviewCanvasModel.swift`, `PithBackend/Runtime/AppBackendFactory.swift`, `PithIntegrations/OmniFocus/OmniFocusAutomationClient.swift`

### 5. The UI shows the current focus

The left side shows the current project or inbox capture. The right rail shows staged edits. The transcript can be opened from the voice overlay. The toolbar shows runtime profile and data source state.

Plain English: the UI is a review cockpit. It should show state, not infer intent.

Source: `Pith/UI/ReviewCanvasView.swift`, `Pith/UI/FocusPaneView.swift`, `Pith/UI/StagedRailView.swift`

### 6. Pith seeds the first coach turn

The app starts with a seed instruction: guide the weekly review, orient to the current focus, ask one useful first question, and do not stage operations.

The current code often creates the opening line deterministically from the first focus item. That is presentation, not edit intent. It should be judged as a UX choice, not as the old front-end intent classifier problem.

Plain English: Pith asks the first question before you say anything. It should not stage an edit during this opening.

Source: `Pith/UI/ReviewCanvasModel.swift`, `PithCore/Engine/ReviewEngine.swift`

### 7. You speak or type

If voice is enabled, the turn controller listens, waits for the end of speech, transcribes, and submits the text. If voice is disabled, the text box submits directly.

The app records voice events and confidence. If speech capture fails or produces an empty transcript, it records a recovery turn and stages nothing.

Plain English: voice is only an input method. Once Pith has text and confidence, typed and spoken turns use the same review engine.

Source: `Pith/UI/ReviewCanvasModel.swift`, `PithIntegrations/Voice/*`

### 8. The review engine checks hard gates before model interpretation

Before asking the model what a new turn means, the engine checks two special states.

First: pending confirmation. If a destructive operation is waiting for confirmation, a bare approval or decline can promote or retract it.

Second: commit gate. If the review is at the final write gate, a bare commit approval can request the actual commit.

These gates are authorization, not general intent interpretation. They should stay narrow. "Yes" can approve. "Commit" can commit. A mixed utterance like "yes, but reschedule it" should route to the model as meaning, not auto-promote a destructive change.

Plain English: a bare yes/no is allowed to unlock a dangerous staged item. Anything richer should be interpreted by the model.

Source: `PithCore/Engine/ReviewEngine.swift`

### 9. Pith builds the model context

The context sent to the model includes:

- Current review stage and sub-step.
- Progress through the review.
- Current project or inbox item.
- Visible tasks.
- Recently completed tasks.
- Obsidian excerpt.
- Available OmniFocus tags.
- Known routing destinations.
- Known GitHub repositories.
- Current staged operations.
- Recent transcript turns.
- The latest utterance.
- Speech recognition confidence.
- Review date and day.
- Review signals.
- Validation feedback, when this is a repair attempt.

Plain English: the model does not get a vague prompt. It gets the current board, legal refs, staged rows, recent conversation, and your exact turn.

Source: `PithCore/Engine/ReviewEngine.swift`, `PithCore/Brain/TurnContextEnvelope.swift`

### 10. The model interprets the turn

The model returns:

- A short spoken reply.
- A flow signal: stay, advance, go back, clarify, wrap, or checkpoint response.
- Zero or more operation proposals.
- One clarifying question if needed.

An operation proposal says what to stage. Examples:

- Create a next action.
- Update a task title.
- Mark a task done.
- Drop a task.
- Move something to Someday/Maybe.
- Create a project.
- Process an inbox item into a project or single-action list.
- Archive reference material to Obsidian.
- Add a waiting-for.
- Add a note.
- Retract a staged operation.

Plain English: the model decides what you meant and expresses that meaning as structured operations.

Source: `PithCore/Brain/SubmitTurnResult.swift`, `PithCore/Operations/OperationProposal.swift`, `PithIntegrations/LLM/OpenRouterCoachBrain.swift`, `PithIntegrations/LLM/OpenAIResponsesBrain.swift`

### 11. The schema constrains model output

The model cannot return arbitrary text as an edit. It must choose known operation names, known flow signals, and the required operation fields. In the OpenRouter edit path, the schema can also restrict target refs, destination refs, and tag values to the current turn's known context.

Plain English: the model owns interpretation, but it has to speak through a locked form. That form is how we avoid "the model said something persuasive but unusable."

Source: `PithIntegrations/LLM/SubmitTurnJSONSchema.swift`

### 12. The normalizer tidies the model's operations

The normalizer does mechanical work:

- Resolve relative dates.
- Convert external IDs to local refs when there is a single match.
- Convert tag names to canonical tag paths.
- Fill safe default targets from the current focus.
- Deduplicate identical operations.
- Put retractions before creations.
- Wire a same-turn new project to the first action that belongs to it.

The normalizer should not decide intent. It should not read your utterance and guess what you meant. It only reshapes an already proposed operation into the canonical form the engine can stage.

Plain English: this is the tidy-up desk, not the decision-maker.

Source: `PithCore/Operations/OperationNormalizer.swift`, `PithCore/Operations/RelativeDateResolver.swift`, `PithCore/Operations/OperationPolicy.swift`

### 13. The policy validates safety and structure

The policy checks whether the proposed operation is legal in the current stage and has the required fields.

Examples:

- You cannot do ordinary edits at the commit gate; only retractions are allowed there.
- A next action needs a project target and a title.
- An inbox item processing operation needs the inbox task target, a title, and a known routing destination.
- A task completion needs a task target.
- A project status change needs a project target and a status.
- A tag must exist in the known OmniFocus tag list.
- Destructive operations require confirmation.

Plain English: the model can propose, but the policy can say "not safe enough to stage."

Source: `PithCore/Operations/OperationPolicy.swift`

### 14. If validation fails, the model gets one repair attempt

In model-owned mode, Pith sends the validation issue back to the model once. The model can return corrected operations or ask a human clarification.

If the repair also fails validation, the app does not keep looping. It asks the user one clarification and stages nothing risky.

Plain English: bad structured output is first treated as a model repair problem. If that does not fix it, Pith asks you.

Source: `PithCore/Engine/ReviewEngine.swift`, `PithCore/Brain/TurnContextEnvelope.swift`

### 15. The engine stages operations

After validation passes, the engine turns each operation proposal into a staged operation row.

Each staged row gets:

- A staged ref like `S1`.
- Operation kind.
- Target ref and external OmniFocus ID.
- Target name and kind.
- Destination details when relevant.
- Tags.
- Text.
- Date.
- Status.
- Summary.
- Confidence.
- State: staged or pending confirmation.

Nothing writes to OmniFocus or Obsidian at this point.

Plain English: Pith records an exact proposed write in its own ledger. It does not touch the outside systems yet.

Source: `PithCore/Engine/ReviewEngine.swift`, `PithCore/Operations/StagedOperation.swift`

### 16. Destructive operations pause for confirmation

Some operations enter `pendingConfirmation` instead of `staged`.

Examples:

- Drop a task.
- Move something to Someday/Maybe.
- Put a project on hold, drop it, or mark it done.

The app waits for confirmation before those operations become committable. If you decline, the pending operation becomes retracted.

Plain English: Pith can prepare a dangerous change, but it cannot quietly add it to the commit set.

Source: `PithCore/Operations/OperationPolicy.swift`, `PithCore/Engine/ReviewEngine.swift`

### 17. The engine decides movement through the review

The model returns a flow signal, but the engine still applies structural rules.

Examples:

- If an inbox decision has been staged and does not require confirmation, the app can advance to the next inbox item.
- If a new project was created from an inbox item but no first action or waiting-for exists, the app stays and asks for the first physical action.
- If the review reaches the end, the app enters the commit gate.

Plain English: the model says where it thinks the conversation should go. The engine enforces review mechanics so the session does not skip required work.

Source: `PithCore/Engine/ReviewEngine.swift`

### 18. The UI updates

The model snapshot updates the visible screen:

- The staged rail shows new rows.
- Pending rows show confirmation required.
- The focus pane may highlight the affected item.
- The transcript records user and coach turns.
- The coach reply is spoken if speech is enabled.
- Auto-listen may restart after speech finishes.

Plain English: you see and hear the result of the staged decision. You can still undo.

Source: `Pith/UI/ReviewCanvasModel.swift`, `Pith/UI/StagedRailView.swift`, `Pith/UI/FocusPaneView.swift`

### 19. Retraction is always local until commit

Undo and "scratch that" retract staged rows. Retraction changes the session ledger. It does not need to undo an external write because no external write has happened yet.

Plain English: before commit, undo is cheap because staged edits live only inside Pith.

Source: `Pith/UI/ReviewCanvasModel.swift`, `PithCore/Engine/ReviewEngine.swift`

### 20. The final commit gate starts the only write phase

The user can click "Finish review" or approve commit by voice at the commit gate. Only then does the app call `commitStage`.

The commit phase:

- Finds staged operations that have not already been applied.
- Applies them through a commit coordinator.
- Resolves dependencies between staged operations, such as a new action targeting a project created earlier in the same commit.
- Calls the real operation applier.
- Requires each operation to report `verified=true`.
- Marks staged operations as applied.
- Runs reviewed-project bookkeeping.
- Closes the review.

Plain English: this is the first time Pith writes outside itself. Every write must verify.

Source: `Pith/UI/ReviewCanvasModel.swift`, `PithCore/Engine/ReviewEngine.swift`, `PithCore/Commit/CommitCoordinator.swift`

### 21. OmniFocus and Obsidian adapters do the real writes

The OmniFocus adapter can create projects and tasks, process inbox items, add waiting-for tasks, complete tasks, drop tasks, rename items, apply tags, set dates, set project status, and mark projects reviewed.

The Obsidian wrapper handles operations that cross systems:

- Archive reference material to Obsidian, then drop the OmniFocus source after verification.
- Append notes to project pages.
- Move project or task material to Someday/Maybe, then drop or status-change the OmniFocus source after verification.

Plain English: operation adapters are the only place real external state changes. They must verify their own writes.

Source: `PithIntegrations/OmniFocus/OmniFocusAutomationClient.swift`, `PithIntegrations/Obsidian/ObsidianVaultClient.swift`

### 22. The audit is written throughout

Each session save writes both JSON and a Markdown audit file. The audit includes:

- Conversation transcript.
- Decision ledger.
- Provider profile.
- Provider traces.
- Event timeline.

Plain English: if something goes wrong, the audit is the first truth surface. It tells us what the app believed, what it staged, which model/profile ran, and where provider calls failed.

Source: `PithCore/Persistence/SessionStore.swift`

## Where Determinism Belongs

Determinism is good when it enforces mechanics, safety, or proof.

Keep it for:

- Runtime/profile selection.
- Real-data blocking versus practice-data fallback.
- Context construction.
- JSON schema constraints.
- Mechanical normalization.
- Stage legality.
- Target/ref/tag existence checks.
- Destructive confirmation requirements.
- Bare approval/decline authorization.
- Flow mechanics after operations are known.
- Commit gate.
- External write verification.
- Audit export.

This is not the old front-end intent mistake. These parts do not decide what your sentence meant. They make the model's proposed consequence safe, executable, and inspectable.

## Where Determinism Is Dangerous

Determinism is dangerous when it reads raw user language and decides intent before the model sees the full context.

The old bad pattern is:

```text
if the user's words contain this phrase, fabricate or override the operation
```

That is the path that produced the "deterministic front end" failure mode.

The repo still contains a large legacy deterministic path behind `deterministicPolicyMode == enabled`. It includes old preflight and post-brain rule cascades. The current default is disabled, so this should not be the product proof path unless an environment variable flips it back on.

There is also a narrow confirmation fast path. It is meant to accept bare authorization. One thing to review: in the current disabled mode, the "bare" confirmation helper still contains extra reference/confirmation helper checks after exact approvals and declines. If those helpers ever accept a rich utterance as authorization, that reintroduces a smaller version of the same problem.

## Items to review

- [ ] Should pending destructive confirmation accept only exact bare approval/decline tokens, with all richer phrases routed back through the model?
- [ ] Should "move on" create visible `markProjectReviewed` ledger rows, or is commit-time reviewed-project bookkeeping enough?
- [ ] Should projects always be reviewed before inbox captures, as the current loader orders them, or should Get Clear run first?
- [ ] Should OpenRouter keep separate spoken and edit calls, given the spoken line can drift from the extracted operations?
- [ ] Should the legacy deterministic mode remain available, or should it move behind a stronger test-only/dev-only guard?
- [ ] Should every model-owned turn report attribution clearly enough in the audit for you to spot when a deterministic rule touched it?

## My Read

The main architecture is now pointed in the right direction. Meaning belongs to the model. Swift should normalize, validate, stage, and verify.

The remaining risk is not the normalizer or policy layer. Those are the right kind of deterministic code. The risk is any surviving helper that still reads raw utterance text and quietly treats it as intent. That includes legacy deterministic mode and any over-broad confirmation shortcut.

If we keep the boundary sharp, the review loop becomes inspectable:

1. Did the model choose the right operation?
2. Did normalization only tidy it?
3. Did policy validate the right invariants?
4. Did the staged rail show the exact consequence?
5. Did commit apply only after explicit approval?
6. Did the external adapter verify the write?

Those are the questions that catch logic errors without bringing back front-end intent parsing.

## Source Map

- App launch: `Pith/PithApp.swift`
- UI/session model: `Pith/UI/ReviewCanvasModel.swift`
- Main review UI: `Pith/UI/ReviewCanvasView.swift`
- Current focus view: `Pith/UI/FocusPaneView.swift`
- Staged edit rail: `Pith/UI/StagedRailView.swift`
- Runtime profile selection: `PithBackend/Runtime/RuntimeProfile.swift`
- Runtime wiring: `PithBackend/Runtime/AppBackendFactory.swift`
- Backend wrapper and provider traces: `PithBackend/Runtime/InProcessReviewBackend.swift`
- Review engine: `PithCore/Engine/ReviewEngine.swift`
- Model context: `PithCore/Brain/TurnContextEnvelope.swift`
- Model result types: `PithCore/Brain/SubmitTurnResult.swift`
- Operation proposals: `PithCore/Operations/OperationProposal.swift`
- Operation normalization: `PithCore/Operations/OperationNormalizer.swift`
- Operation policy: `PithCore/Operations/OperationPolicy.swift`
- Commit coordination: `PithCore/Commit/CommitCoordinator.swift`
- OpenRouter brain: `PithIntegrations/LLM/OpenRouterCoachBrain.swift`
- OpenAI Responses brain: `PithIntegrations/LLM/OpenAIResponsesBrain.swift`
- Structured schema: `PithIntegrations/LLM/SubmitTurnJSONSchema.swift`
- OmniFocus adapter: `PithIntegrations/OmniFocus/OmniFocusAutomationClient.swift`
- Obsidian adapter: `PithIntegrations/Obsidian/ObsidianVaultClient.swift`
- Session and audit files: `PithCore/Persistence/SessionStore.swift`
