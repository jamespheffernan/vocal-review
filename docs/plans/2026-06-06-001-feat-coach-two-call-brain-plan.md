---
title: "feat: Add the two-call Vocal Review coach brain"
type: feat
status: completed
date: 2026-06-06
origin: docs/plans/2026-06-06-coach-behavior-spec.md
---

# feat: Add the two-call Vocal Review coach brain

## Summary

Refactor the existing native Swift coach from the older one-call `submit_turn` shape into the §8 two-call architecture: a cheap spoken coach turn plus a separate schema-constrained edit-extraction turn. The deterministic engine remains the mutation boundary, validates every edit, shows the ledger, and syncs only at the commit gate.

This slice targets kickoff through project-walk with the current SwiftUI shell, core engine, OpenRouter/OpenAI-compatible hosted runtime, and golden replay tests. Local/on-device inference remains a protocol-compatible later adapter until the edit path passes full-session validation.

---

## Problem Frame

The June 6 coach spec validated the prompt and model behavior and found that full-session failures cluster around mixed speech-plus-JSON output: dropped ops, malformed JSON, JSON before speech, and narration without recorded edits. The current app code still exposes `LLMBrain.submitTurn` returning `spokenReply`, `flowSignal`, and operations together, which recreates that failure mode.

The implementation must keep the voice-led product feel while making structured edits boring: extract edits through a separate schema-constrained call, validate them in code, read back from accepted structured edits, and let the edits ledger be the human backstop.

---

## Requirements

- R1. The engine performs two model calls for normal user turns: spoken coach output first, then schema-constrained edit extraction against the same utterance and context.
- R2. The spoken call returns only a 1-3 sentence spoken line and a local `flowSignal`; it must not be trusted as the source of edits.
- R3. The edit call returns only structured edits matching the §8.3 schema, mapped into the existing `OperationProposal` and `StagedOperation` pipeline.
- R4. Relative dates such as Friday, tomorrow, next week, and bare seasons are resolved in Swift before staging; model-supplied relative or invalid dates are clarified or rewritten through code.
- R5. Every edit is validated against allowed operations, known tags, real project/task refs, explicit status-change intent, and the active stage before it can appear in the ledger.
- R6. Silent-drop risk is detected: if speech claims a change but no accepted structured edit appears, the engine flags or clarifies instead of moving on as if the change was recorded.
- R7. `markProjectReviewed`, destructive status changes, and `moveToSomeday` are never auto-applied from model initiative; they require explicit user intent or deterministic review bookkeeping.
- R8. The coach context includes current date/time/day, full project action list, recent completed actions, known tag set, staged buffer, and deterministic `SIGNAL:` lines for cross-project signals.
- R9. Hosted runtime defaults to OpenRouter with `google/gemma-4-31b-it` for the spoken turn and edit turn, with `anthropic/claude-sonnet-4.6` as the premium anchor edit model override.
- R10. Golden replay and full-session eval surfaces verify multi-turn edit recording, relative date resolution, no auto-applied status changes, and spoken tone budget.

---

## Key Technical Decisions

- KTD1. Introduce `CoachBrain` rather than stretching `LLMBrain`: A two-call protocol makes the architecture explicit and keeps tests from accidentally passing through the old combined contract.
- KTD2. Hosted-first runtime through OpenRouter: §8 says edit reliability is the binding constraint, and OpenRouter supports Chat Completions-style `response_format` with `json_schema`. The current Swift app already has hosted HTTP client tests, so this is the smallest reliable production-shaped slice.
- KTD3. Keep local inference as an adapter, not the default: The §6 local result is promising for a 14B model only with schema-constrained decoding and code-resolved dates. That adapter can implement `CoachBrain` later without changing `ReviewEngine`.
- KTD4. Read-back from accepted edits, not model prose: After validation, the engine may sanitize or replace the spoken acknowledgement when accepted edits differ from claimed edits.
- KTD5. Date resolution belongs before `OperationPolicy.validate`: `OperationProposal.date` should contain a concrete ISO date only after code resolves user text against the review date.
- KTD6. Deterministic signals are data, not prompt vibes: Cross-project signals become typed `ReviewSignal` values rendered as `SIGNAL:` lines in the model envelope. Missing next action and missing purpose remain model-readable project facts.
- KTD7. Keep the existing ledger and commit coordinator as the trust boundary: This plan does not change OmniFocus or Obsidian write semantics; it feeds safer staged operations into the already-built rail and commit gate.

---

## High-Level Technical Design

```mermaid
sequenceDiagram
  participant TC as TurnController
  participant ENG as ReviewEngine
  participant B as CoachBrain
  participant S as Spoken model
  participant E as Edit model
  participant P as OperationPolicy
  participant L as Edits ledger
  TC->>ENG: finalized utterance
  ENG->>ENG: build TurnContextEnvelope + SIGNAL lines
  ENG->>B: makeSpokenTurn(context)
  B->>S: coach prompt + context
  S-->>B: spokenReply + flowSignal
  ENG->>B: extractEdits(context, spokenTurn)
  B->>E: utterance + project JSON + schema
  E-->>B: edits[]
  ENG->>P: resolve dates + validate edits
  P-->>ENG: accepted / clarify / invalid
  ENG->>L: stage accepted edits
  ENG->>ENG: apply legal flow after staging
```

---

## Implementation Units

### U1. Replace the brain contract with a two-call coach protocol

- **Goal:** Add domain types for spoken coach turns and edit extraction, while preserving test fakes.
- **Requirements:** R1, R2, R3
- **Dependencies:** None
- **Files:** Modify `VocalReviewCore/Brain/SubmitTurnResult.swift`; create `VocalReviewCore/Brain/CoachBrain.swift`; modify `VocalReviewCoreTests/SubmitTurnSchemaTests.swift`; modify `VocalReviewCoreTests/GoldenReplayTests.swift`.
- **Approach:** Keep `SubmitTurnResult` only as a compatibility or test adapter if needed, but make `ReviewEngine` depend on `CoachBrain` with `makeSpokenTurn(_:)` and `extractEdits(_:spokenTurn:)`.
- **Patterns to follow:** `FakeLLMBrain` in `VocalReviewCore/Brain/SubmitTurnResult.swift`; `GoldenReplayRunner` in `VocalReviewCore/Eval/GoldenReplay.swift`.
- **Test scenarios:** A fake coach can return a spoken turn with no edits; a fake coach can return two edit proposals after the spoken turn; old schema round-trip coverage is replaced with spoken-turn and edit-extraction round trips.
- **Verification:** Unit tests compile without requiring any hosted model key.

### U2. Sequence two calls in `ReviewEngine` and enforce the §8 guards

- **Goal:** Make the engine call speech then edits, stage only accepted edit proposals, and detect speech/edit mismatch.
- **Requirements:** R1, R4, R5, R6, R7
- **Dependencies:** U1
- **Files:** Modify `VocalReviewCore/Engine/ReviewEngine.swift`; modify `VocalReviewCore/Operations/OperationPolicy.swift`; create `VocalReviewCore/Operations/RelativeDateResolver.swift`; modify `VocalReviewCoreTests/ReviewEngineTests.swift`; modify `VocalReviewCoreTests/OperationPolicyTests.swift`.
- **Approach:** Add a small guard that checks unsafe write-claim words in the spoken turn when no accepted edits survive validation. Keep the existing pending-confirmation and ledger logic, but reject model-initiated review/status ops unless explicit user language is present.
- **Execution note:** Characterize current engine behavior with tests before replacing the constructor and submit loop.
- **Patterns to follow:** `containsUnsafeWriteClaim`, `finalizedReply`, and `OperationTagPolicy.validationClarification`.
- **Test scenarios:** Multi-edit utterance stages every accepted edit; speech claiming an edit with no extracted ops returns a clarification/fallback; `markProjectReviewed` from the edit model is ignored during project walk; `changeStatus`/`setProjectStatus` without explicit drop/park/hold language is rejected; `Put this on hold until spring` stages status plus a resolved defer date.
- **Verification:** Existing review-engine tests still pass after being converted to `FakeCoachBrain`.

### U3. Add the OpenRouter/OpenAI-compatible hosted coach adapter

- **Goal:** Provide a production-shaped hosted adapter with separate prompts, models, and schema-constrained edit extraction.
- **Requirements:** R1, R2, R3, R9
- **Dependencies:** U1
- **Files:** Create `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`; modify `VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift`; modify `VocalReviewTests/OpenAIResponsesBrainTests.swift`.
- **Approach:** Use `OPENROUTER_API_KEY`, endpoint `https://openrouter.ai/api/v1/chat/completions`, `messages`, and `response_format: { type: "json_schema", json_schema: { name, strict, schema } }` for edit extraction. The spoken request uses the v4 prompt as system context and requests plain speech only. Keep `OpenAIResponsesBrain` as a fallback/legacy adapter if it still compiles, but do not make it the default.
- **Patterns to follow:** `OpenAIResponsesBrain.makeRequestData`, `SubmitTurnJSONSchema.schema`, and `SubmitTurnResultTextDecoder`.
- **Test scenarios:** Request body uses `google/gemma-4-31b-it` by default; edit request contains `response_format.type=json_schema`; schema has `additionalProperties=false`; chat-completion responses decode from `choices[0].message.content`; missing API key throws before network work.
- **Verification:** Adapter tests inspect request JSON and decode fixture responses without live API calls.

### U4. Add deterministic context signals and review date grounding

- **Goal:** Feed the coach the §2 data explicitly, especially date/day and cross-project `SIGNAL:` lines.
- **Requirements:** R4, R8
- **Dependencies:** U1
- **Files:** Modify `VocalReviewCore/Brain/TurnContextEnvelope.swift`; create `VocalReviewCore/Domain/ReviewSignal.swift`; create `VocalReviewCore/Engine/ReviewSignalComputer.swift`; modify `VocalReviewCore/Fixtures/ReviewFixtures.swift`; add `VocalReviewCoreTests/ReviewSignalComputerTests.swift`.
- **Approach:** Add `reviewDate`, `reviewDay`, and `[ReviewSignal]` to the context envelope. Compute obvious shared-context, shared-waiting, duplicate, orphan, and stalled aggregate signals from the current review snapshot.
- **Patterns to follow:** `ReferenceResolver.makeFocusContext` and `ReviewSession.previewStageA`.
- **Test scenarios:** Date/day encode deterministically; shared `Phone` or `Agendas : Priya` tags produce batch/waiting signals; duplicate project names produce a duplicate signal; no unrelated signal is emitted for a healthy single project.
- **Verification:** Context JSON includes explicit `SIGNAL:` renderable text and all existing decoding defaults remain backward-compatible.

### U5. Update replay/eval to prove the session contract

- **Goal:** Make the regression surface match §8's full-session risk, not only isolated single turns.
- **Requirements:** R6, R7, R10
- **Dependencies:** U1, U2, U3
- **Files:** Modify `VocalReviewCore/Eval/GoldenReplay.swift`; modify `VocalReviewReplay/VocalReviewReplay.swift`; update `Fixtures/golden-opsets/stage-a-project-walk.jsonl`; reference `docs/coach/eval-local/run_sessions.py`.
- **Approach:** Replay through `CoachBrain`, record spoken budget, accepted operations, rejected operations, and flow per turn. Keep live model validation opt-in through environment keys; unit tests stay offline.
- **Patterns to follow:** `ReplayTurnResult` and the existing JSONL fixtures.
- **Test scenarios:** Full three-turn fixture records create/complete, retract, and hold-until-spring without unsafe write claims; replay fails when expected operations are dropped; replay flags auto status/review ops.
- **Verification:** `VocalReviewCoreTests` can run offline and the CLI can point at `docs/coach/eval-local/run_sessions.py` for live model bakeoff work.

---

## Scope Boundaries

- This plan does not redesign the prompt tone, examples, or validated turn behavior from `docs/coach/coach-system-prompt-v4.txt`.
- This plan does not add a local Ollama/MLX adapter; it preserves the adapter seam for that later validation pass.
- This plan does not change OmniFocus, Obsidian, or EventKit write semantics beyond validating the staged operations before they reach those integrations.
- This plan does not use James's real OmniFocus projects in tests or artifacts.

---

## Risks & Dependencies

- OpenRouter model support for strict structured output is provider-dependent, so the adapter must expose model config and tests must validate request shape rather than assuming live conformance.
- Changing the brain protocol touches many existing tests; using `FakeCoachBrain` keeps the refactor bounded.
- The current schema uses app-specific operation names, while §8.3 lists prompt/eval operation names. This plan preserves existing app operations and maps §8 behavior into them instead of renaming the whole operation vocabulary in this slice.

---

## Sources / Research

- Origin: `docs/plans/2026-06-06-coach-behavior-spec.md`, especially §2 and §8.
- Kickoff: `docs/plans/2026-06-06-codex-coach-kickoff.md`.
- Existing architecture: `docs/plans/2026-06-04-feat-vocal-review-native-rebuild-architecture-plan.md`.
- OpenRouter docs: Chat Completions requests use `/api/v1/chat/completions`; structured outputs use `response_format` with `type=json_schema`, `strict=true`, and a JSON Schema object.
- OpenAI context hub: Responses API remains the primary OpenAI path, and model names should avoid deprecated GPT-4/GPT-3.5 families; the OpenAI/Codex fallback keeps the user-preferred `gpt-5.5` default.
