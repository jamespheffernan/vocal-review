---
title: "refactor: Add deterministic operation planning for Vocal Review"
type: refactor
date: 2026-06-18
---

# refactor: Add deterministic operation planning for Vocal Review

## Decision Brief

Vocal Review should stop asking the model to invent the whole operation set from a raw utterance. The failed eval did not show Gemini losing to GPT-5.5. It showed both models missing the same paired obligation: the user asked for a new next action and a focused-task completion, but both models staged only the completion.

The fix is a narrow refactor, not a broader model hunt. Add a deterministic operation planner inside `ReviewEngine` that identifies required operation obligations before edit extraction. The model then fills uncertain slots. `ReviewEngine` still owns validation, staging, confirmation, and commit safety.

V1 should target the proven failure class: multi-intent project-walk utterances that combine a new imperative action with completion of a visible focused task. Other deterministic lanes can migrate later, but this plan should not become a second intent system.

## Items to review

- [ ] Adopt deterministic obligations before model edit extraction for the failed multi-intent class.
- [ ] Generate the spoken reply from accepted staged operations after assembly, rather than trusting an independent model readback.
- [ ] Treat replay plus installed-app proof of the exact Stage A failure as the release gate.

---

## Problem Frame

The current architecture already has the right safety boundary. `ReviewEngine` stages operations, validates targets, resolves dates, enforces confirmation, and holds real writes until the commit gate. The weak point sits earlier: edit extraction asks the model to decompose a spoken turn into all required `OperationProposal` values.

That is too much model latitude for common weekly-review speech. A user can say "call X and mark Y done" as one natural decision. The app can deterministically detect the two obligations because it knows the focused project, visible tasks, staged refs, and operation policy. The model should not have to rediscover that structure every turn.

This plan keeps the model where it helps: ambiguous GTD judgment, useful coaching questions, free-form titles, and wording. It moves low-entropy operation obligations into code.

---

## Requirements

**Operation planning**

- R1. The app detects a project-walk utterance that contains a new imperative next action and a visible-task completion, then requires both `createNextAction` and `markTaskDone`.
- R2. Each deterministic obligation records operation kind, target, source text span, required slots, allowed model-filled slots, confidence, and fallback behavior.
- R3. The model may fill open slots, but it may not silently drop required obligations.
- R4. Unsupported model extras fail closed into a single clarification unless the preflight plan opened an extra-operation slot.

**Safety and architecture**

- R5. `ReviewEngine` remains the mutation boundary; no new component writes to session state outside the existing proposal path.
- R6. The operation assembler stays internal to the engine and produces candidate `OperationProposal` values before existing policy validation.
- R7. Spoken replies describe accepted staged operations after assembly and validation, so the user never hears a model claim that does not match the ledger.

**Evaluation**

- R8. Replay scoring reports missed obligations, unsupported extras, partial invalidity, target accuracy, argument accuracy, and spoken-ledger mismatch.
- R9. Fixtures include adversarial variants of the Stage A failure, not only the exact failing sentence.
- R10. The refactor ships only after source replay and installed-app proof pass for the exact failing transcript.

---

## Key Technical Decisions

- KTD1. Start narrow with multi-intent project-walk repair. The adversarial review caught scope creep in the first proposal. V1 should fix the measured miss before migrating retract, status, inbox, reference, or someday logic into a generalized planner.
- KTD2. Represent preflight output as obligations, not final operations. An obligation can say "this turn must create one next action against the current project" while leaving the action title open for model extraction when code cannot extract it safely.
- KTD3. Keep assembly inside `ReviewEngine`. A standalone `OperationAssembler` would look like a second mutation boundary. The implementation can use small private helpers or internal value types, but `ReviewEngine.apply` remains the only path that accepts, stages, or rejects proposals.
- KTD4. Move spoken reply generation after accepted operations for the planned path. Spoken-first is useful for coaching, but it caused reply/ledger risk. For planned operation turns, the app should generate or rewrite the spoken line from accepted refs and operations.
- KTD5. Fail closed when code and model disagree about obligations. If preflight requires `createNextAction` and the model omits the title, clarify. Do not stage only the completion and leave the project without the required next action.
- KTD6. Expand evals with counterexamples before broad model ranking. A fixture that only encodes today's sentence invites brittle pattern matching. The suite must include reordered, filler-heavy, ambiguous, duplicate, and partial-invalid variants.

---

## High-Level Technical Design

```mermaid
flowchart TB
  Input["User utterance + TurnContextEnvelope"] --> Preflight["IntentPreflight inside ReviewEngine"]
  Preflight --> Obligations["Operation obligations"]
  Obligations --> SlotPrompt["Slot extraction prompt"]
  SlotPrompt --> Model["Model fills open slots"]
  Model --> Assembly["Engine assembles candidate proposals"]
  Assembly --> Policy["Existing OperationPolicy + normalization"]
  Policy --> Staging["Existing staging ledger"]
  Staging --> Reply["Reply generated from accepted operations"]
  Reply --> Eval["Obligation-aware replay + installed-app proof"]
```

The flow changes the model contract. Instead of "infer every operation," the model receives a small plan and fills the fields code cannot safely derive. Existing normalization, date resolution, tag policy, confirmation policy, staging, and commit gate remain in the engine path.

---

## Proposed Data Shapes

These names are directional. The contract matters more than the final type names.

```swift
IntentPreflight
  obligations: [OperationObligation]
  allowedExtraOperations: [OperationKind]
  fallback: clarify | modelMayDiscover | noWrite

OperationObligation
  kind: OperationKind
  targetRef: String?
  sourceSpan: String
  requiredSlots: [SlotName]
  modelFillableSlots: [SlotName]
  confidence: Double
  fallbackClarification: String
```

The first V1 obligation pair is:

- `createNextAction` against the current project, with `title` fillable from the imperative action span.
- `markTaskDone` against the matched visible task, with no model-filled target.

---

## Implementation Units

### U1. Add obligation fixtures for the failing class

- **Goal:** Make the current miss impossible to hide behind model choice.
- **Requirements:** R1, R8, R9.
- **Dependencies:** None.
- **Files:** `Fixtures/golden-opsets/stage-a-project-walk.jsonl`, `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `VocalReviewCore/Eval/GoldenReplay.swift`.
- **Approach:** Extend fixture assertions with operation obligations and spoken-ledger consistency. Keep existing semantic scoring, but add a reason code when a required obligation is missing.
- **Patterns to follow:** Current `ExpectedOperationAssertion` and failed-turn matrix output in `VocalReviewReplay`.
- **Test scenarios:**
  - Given "Call the installed app from Applications and mark the first coach reply check done," replay fails unless both `createNextAction` and `markTaskDone` stage.
  - Given "Mark the first coach reply check done, and call the installed app from Applications," order does not matter.
  - Given filler speech around both intents, replay still requires both operations.
  - Given "Call the installed app from Applications?" replay expects clarification or no write, not a staged next action.
  - Given multiple visible tasks and "mark the first one done," replay expects a clarification unless the target resolves deterministically.
- **Verification:** The existing hosted scorecard would have named the missed `createNextAction` as a required obligation, not only a semantic failure.

### U2. Add `IntentPreflight` for project-walk multi-intent turns

- **Goal:** Detect the measured operation pair before model extraction.
- **Requirements:** R1, R2, R3, R5.
- **Dependencies:** U1.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Brain/TurnContextEnvelope.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`.
- **Approach:** Add engine-internal preflight values and a classifier for project-walk turns. V1 should detect two spans: an imperative next-action span and a focused-task completion span. The completion target must resolve from current task refs; the next action target is the current project.
- **Patterns to follow:** Existing deterministic lanes in `ReviewEngine`, especially GitHub issue handling, inbox project first-action extraction, relative-date resolution, and target normalization.
- **Test scenarios:**
  - Current project plus one visible task produces two obligations.
  - Reordered utterance produces the same obligations.
  - Duplicate-looking task names produce clarification rather than a guessed target.
  - A bare imperative question does not create an obligation.
  - Low ASR confidence suppresses write obligations unless the utterance is still unambiguous under existing confidence policy.
- **Verification:** Preflight emits no session mutations. It only returns obligations and fallback behavior.

### U3. Change edit extraction to slot filling for planned turns

- **Goal:** Reduce the edit model's job from operation invention to slot completion.
- **Requirements:** R2, R3, R4.
- **Dependencies:** U2.
- **Files:** `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift`, `VocalReviewCore/Brain/SubmitTurnResult.swift`, `VocalReviewBackendTests/InProcessReviewBackendTests.swift`.
- **Approach:** When preflight returns obligations, include them in the edit prompt and schema. The model fills titles, note text, tags, destinations, or clarifying questions for open slots. The prompt must say that missing required slots should produce clarification, not a partial operation set.
- **Patterns to follow:** Current strict JSON edit extraction and OpenRouter request-policy handling.
- **Test scenarios:**
  - A model output that fills the next-action title and returns no extra operations assembles cleanly.
  - A model output that omits the required next-action title clarifies instead of staging only completion.
  - A model output that adds `markProjectReviewed` when no extra slot is open gets rejected.
  - A model output that proposes a dangerous extra operation in an open slot gets rejected by policy.
- **Verification:** The edit prompt carries fewer operation-choice instructions for planned turns than the current all-purpose operation guide.

### U4. Assemble obligations inside the existing engine proposal path

- **Goal:** Merge deterministic obligations and model-filled slots without creating a second mutation boundary.
- **Requirements:** R4, R5, R6.
- **Dependencies:** U3.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Operations/OperationPolicy.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`.
- **Approach:** Convert obligations plus slots into candidate `OperationProposal` values immediately before the existing normalization, `RelativeDateResolver`, `OperationPolicy.validate`, and staging path. The assembler must return a clarification if any required obligation cannot become a valid proposal.
- **Patterns to follow:** Existing `apply` flow, `normalizedProposal`, `retractTarget`, and `confirmationBypassReason`.
- **Test scenarios:**
  - One valid obligation and one invalid obligation produce a clarification rather than partial staging, unless the plan marks partial staging as safe.
  - Duplicate model output for an already-required operation dedupes without losing the required target.
  - Known target refs survive assembly unchanged.
  - Unknown refs still clarify through `OperationPolicy`.
- **Verification:** No new code path appends to `session.stagedOperations` outside the existing accepted-proposal branch.

### U5. Generate spoken replies from accepted operations for planned turns

- **Goal:** Make spoken output match the staging ledger.
- **Requirements:** R7, R8.
- **Dependencies:** U4.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`.
- **Approach:** For planned turns, produce a compact deterministic readback after accepted refs exist. Keep the model for coaching questions when no operation plan exists. Existing reply safety checks still run.
- **Patterns to follow:** Current `finalizedReply`, `replyWithCreateProjectDisclosure`, and accepted-tag disclosure logic.
- **Test scenarios:**
  - If accepted ops are `createNextAction` and `markTaskDone`, the reply names both staged outcomes or uses a concise combined readback.
  - If the model draft mentions an operation that was rejected, the final reply omits it.
  - If flow advances, the reply does not ask a placeholder next-project question.
  - Unsafe write verbs still fail reply scoring.
- **Verification:** Replay can detect spoken-ledger mismatch as a distinct failure class.

### U6. Expand model evals around obligations, extras, and partial invalidity

- **Goal:** Prevent the new planner from overfitting to one sentence.
- **Requirements:** R8, R9.
- **Dependencies:** U1, U5.
- **Files:** `VocalReviewReplay/VocalReviewReplay.swift`, `VocalReviewBackend/Evaluation/BackendReplayRunner.swift`, `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`, `docs/coach/eval-local/openrouter-regression-focused-matrix.json`, `docs/review-artifacts/`.
- **Approach:** Add scorecard fields for missed obligations, unsupported extras, partial-invalid behavior, and spoken-ledger mismatch. Keep exact, semantic, argument, and target scoring.
- **Patterns to follow:** The current focused matrix reports in `docs/review-artifacts/2026-06-18-openrouter-new-infra-stage-a-focused.md` and `docs/review-artifacts/2026-06-18-openrouter-new-infra-inbox-focused.md`.
- **Test scenarios:**
  - Matrix output groups failures by obligation, not only by turn.
  - A provider timeout remains a provider error, not a model-quality failure.
  - A model that returns extra unsupported operations loses precision and records the rejected extra.
  - A reply that claims a rejected operation fails spoken-ledger scoring.
- **Verification:** Gemini, Gemma, GPT-5.5, and one timeout-prone control can all run through the same focused matrix.

### U7. Prove the installed app against the failing transcript

- **Goal:** Move acceptance back to the real app boundary.
- **Requirements:** R10.
- **Dependencies:** U6.
- **Files:** `scripts/install-vocal-review.sh`, `docs/review-artifacts/`.
- **Approach:** After local replay passes, rebuild and relaunch the installed app through the repo install path. Drive the Stage A utterance through the installed app and capture the audit artifact that proves both operations staged before commit.
- **Patterns to follow:** Existing installed-app trust-repair workflow and audit persistence.
- **Test scenarios:**
  - The installed app receives the first coach reply.
  - The exact failing utterance stages both operations.
  - The UI or audit surface shows both staged refs.
  - Commit gate remains the only write path to OmniFocus.
- **Verification:** The review artifact links the installed-app audit to the replay run.

---

## Acceptance Examples

- AE1. Given a current project with one visible open task named "Check first coach reply," when the user says "Call the installed app from Applications and mark the first coach reply check done," then the app stages one next action on the current project and one completion for the visible task.
- AE2. Given the same state, when the user says "Mark the first coach reply check done, and call the installed app from Applications," then the app stages the same two operations.
- AE3. Given multiple possible completion targets, when the user says "mark the first one done," then the app asks one clarification and stages nothing.
- AE4. Given the planner requires `createNextAction`, when the model omits the action title, then the app clarifies and does not stage only the completion.
- AE5. Given the model draft reply mentions an operation rejected by policy, then the final spoken reply describes only accepted staged refs.

---

## Scope Boundaries

### In scope

- Project-walk multi-intent utterances with a new imperative next action and a focused-task completion.
- Slot-filling prompt changes for planned turns.
- Engine-internal assembly before existing proposal validation.
- Replay and installed-app proof for the failure class.

### Deferred to Follow-Up Work

- Generalizing the planner to retract, status, due/defer, inbox, reference, someday, and waiting-for lanes.
- Changing the default hosted model.
- Replacing the two-call architecture across all turns.
- Adding a broader human transcript corpus beyond the targeted obligations needed here.

### Out of scope

- Relaxing the commit gate.
- Allowing the model to write directly to OmniFocus or Obsidian.
- Treating provider routing failures as model-quality failures.

---

## Oppositional Review and Refinements

An adversarial reviewer attacked the first proposal before this plan was written. The strongest objections changed the plan:

- The first draft said "explicit next action creation." That would miss the actual phrase, where "Call the installed app" implies a next action. The final plan targets imperative action spans, not only explicit "add action" language.
- The first draft let `OperationAssembler` look like a second engine. The final plan keeps assembly inside `ReviewEngine` and forbids staging outside the existing accepted-proposal branch.
- The first draft left spoken sequencing open. The final plan chooses post-assembly replies for planned turns.
- The first draft tried to pull too many deterministic lanes into v1. The final plan narrows v1 to the measured multi-intent failure and defers broader migration.
- The first draft lacked adversarial tests. The final plan requires reordered, filler-heavy, ambiguous, duplicate-target, unsupported-extra, partial-invalid, and spoken-mismatch cases.

---

## Risks & Mitigations

| Risk | Mitigation |
| --- | --- |
| The planner becomes a brittle regex system. | Limit v1 to one measured class; require adversarial fixture variants before install proof. |
| The assembler duplicates engine authority. | Keep it private to `ReviewEngine` and route candidates through existing validation and staging. |
| Post-assembly reply generation weakens coaching quality. | Apply it only to planned operation turns; keep the model for open coaching turns. |
| Partial staging hides a missing obligation. | Fail closed when a required obligation cannot assemble. |
| The model still adds unsafe extras. | Reject extras unless preflight opened a slot; report them in replay. |
| Local replay passes but the installed app regresses. | Make installed-app proof of the exact failing transcript an acceptance gate. |

---

## Sources and Research

- Current failure evidence: `docs/review-artifacts/2026-06-18-openrouter-new-infra-stage-a-focused.md`.
- Transcript fixture evidence: `docs/review-artifacts/2026-06-18-openrouter-new-infra-inbox-focused.md` and `docs/review-artifacts/2026-06-18-vocal-review-transcript-eval-sources.md`.
- Existing architecture precedent: `docs/plans/2026-06-13-003-improve-provider-evaluation-plan.md`, `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Operations/OperationPolicy.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`.
- Prior local learning: the durable shape is split brain, deterministic mutation boundary, and replay fixtures as proof; the GitHub issue lane already uses deterministic recognition before normal flow.
- External guidance: OpenAI's agent guide recommends eval baselines before model optimization and guardrails around production agents: https://openai.com/business/guides-and-resources/a-practical-guide-to-building-ai-agents/.
- External guidance: OpenAI's developer track recommends structured outputs when model output feeds the application: https://developers.openai.com/tracks/building-agents.
- External guidance: Anthropic's tool guidance frames tools as contracts between deterministic systems and nondeterministic agents, which supports making the operation boundary explicit: https://www.anthropic.com/engineering/writing-tools-for-agents.
- External guidance: Anthropic's eval guidance separates code-based, model-based, and human graders, which matches replay plus installed-app proof: https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents.
