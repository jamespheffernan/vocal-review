---
title: "refactor: Split Vocal Review replay into agent tool and harness gates"
type: refactor
date: 2026-06-18
---

# refactor: Split Vocal Review replay into agent tool and harness gates

## Decision Brief

Yes: this is a case where Vocal Review should put a sharper tool contract in the agent path instead of asking the model to generate the whole turn.

The model should infer fuzzy intent and fill slots. The app should own target binding, product policy, flow, state mutation, final-state proof, and voice safety. Today the code already has the pieces: `EditExtractionResult.operations` works like a tool-call list, `OperationPolicy.validate` protects the mutation path, `ReviewEngine` has deterministic preflights, and replay scores operation, argument, target, flow, voice, and provider error signals. The weak point is that the harness still compresses most of those signals into `semanticPassed`.

The next codebase change should split replay into named gates, add thin provider traces, then tighten the edit model contract around typed operation tools. That gives us better model selection and a better product boundary.

## Items to review

- [ ] Treat edit extraction as typed agent tool selection, not full-turn generation.
- [ ] Split `semanticPassed` into provider, tool-plan, target, policy, final-state, flow, and voice gates while keeping the existing rollup.
- [ ] Add final-state assertions before broadening the corpus again.
- [ ] Add provider-call attribution so `invalidJSON`, `missingContent`, and timeouts name the spoken or edit lane and preserve bounded failed-response evidence.
- [ ] Report planner-eligible quality separately from provider compatibility.
- [ ] Extract deterministic review policy from `ReviewEngine` only after the harness can score the policy gate.

---

## Problem Frame

The recent matrices show two different failure classes. Some providers fail compatibility: invalid JSON, missing content, or timeout. Other models choose good edits but lose because flow or voice remains model-owned. The current scorecard records useful fields, but the final answer still reads as one semantic pass or fail.

That makes model selection noisy. A provider-format failure should not count as the same failure as a wrong destructive target. A correct edit plan with a bad reply should not hide that the planner did its job. A deterministic policy repair should not be treated as model intelligence.

The latest OpenRouter sweep adds one more constraint. Qwen 3.7 Plus and Max failed every current request policy with `invalidJSON`, while Kimi K2.7 Code failed intermittently with `missingContent`. Those failures are not debuggable from error class alone. The harness needs lane attribution plus bounded failed-response evidence before we can tell whether a provider needs a parser repair, retry, prompt change, or exclusion.

The code is ready for a cleaner split. `GoldenReplay.swift` already loads per-turn operation assertions and computes operation recall, precision, argument accuracy, target accuracy, flow, voice budget, and provider error class. `ProviderEvaluationReport.swift` already aggregates core metrics. `VocalReviewReplay.swift` already emits matrix rows and failed-turn boundaries. `ReviewEngine.swift` already contains deterministic rules for retracting the latest staged change, hold-until-date, complete-and-waiting, complete-task-plus-project-done, multi-drop, due today, Someday, and mark-reviewed.

The proposed change does not make Vocal Review command-driven. The user still speaks naturally. The model gets fewer things to invent.

---

## Requirements

**Harness gates**

- R1. Replay exposes separate gates for provider, tool-plan, argument slots, target binding, policy, final state, flow, and voice.
- R2. `semanticPassed` remains as a compatibility rollup for existing CLI output and tests.
- R3. Failed-turn output names all failed gates, not only the first failed boundary.
- R4. Provider errors stay out of model-quality gates and keep their existing classes.
- R5. Reports compute planner-eligible quality only over turns where the provider gate passed and the edit response was parseable.

**Tool contract**

- R6. The edit model returns typed operation proposals as tool requests, with target refs and slot fields. It does not own writes.
- R7. The engine validates every tool request through the existing policy and staging path.
- R8. Deterministic policy may add, repair, or prune tool requests only when product rules make the result unambiguous.
- R9. Planned turns clamp spoken replies against accepted staged operations, so a reply cannot claim a write that the ledger rejected. Clamping must preserve a natural spoken style.

**State proof**

- R10. Golden fixtures can assert post-turn state: active staged refs, retracted refs, staged count, focus index, stage, substep, and confirmation state.
- R11. Alias binding uses the pre-turn snapshot. Final-state checks use the post-turn snapshot.
- R12. Fixture validation rejects destructive expected operations without targets before any provider call.
- R13. Corpus additions include source confidence and redaction notes.

**Runtime attribution**

- R14. Hosted matrix JSON records spoken model, edit model, request policy, supported parameters, schema mode, timeout, credential source, and call lane for provider errors.
- R15. Failed provider traces include a bounded, redacted response excerpt or artifact pointer for `invalidJSON`, `missingContent`, and timeout-adjacent decode failures.
- R16. Reports separate provider compatibility from edit-planner competence.

---

## Key Technical Decisions

- KTD1. Keep `OperationProposal` as the first tool-call shape. Do not add a second tool language until the current operation schema proves insufficient.
- KTD2. Add named gate statuses under `ReplayTurnScore`. Keep `semanticPassed` as `all required gates passed`.
- KTD3. Add `ExpectedSnapshotAssertion` beside `ExpectedOperationAssertion`. Operation assertions prove the requested tools; snapshot assertions prove the resulting state.
- KTD4. Bind aliases such as `latestStagedChange` from the pre-turn snapshot, then score final state against the post-turn snapshot.
- KTD5. Treat provider compatibility as a runtime gate. Do not rank a model's planning skill when the adapter produced no parseable edit response.
- KTD6. Add minimal provider traces with failed-response evidence before another broad hosted matrix.
- KTD7. Move policy scoring into the harness before moving more policy code out of `ReviewEngine`.
- KTD8. Admit older transcript fixtures only when they carry confidence, redaction, and post-state expectations.

---

## High-Level Design

```mermaid
flowchart TB
  Utterance["Natural utterance"] --> Spoken["Spoken lane"]
  Utterance --> Edit["Edit lane"]
  Utterance --> PreState["Pre-turn snapshot + aliases"]
  Edit --> ToolCalls["Typed OperationProposal tool requests"]
  ToolCalls --> Policy["OperationPolicy + deterministic review policy"]
  Policy --> Staging["Existing staging ledger"]
  Staging --> PostState["Post-turn ReviewSnapshot"]
  PreState --> Gates["Replay gate scorer"]
  PostState --> Gates
  Spoken --> Gates
  Spoken --> Trace["Provider call traces"]
  Edit --> Trace

  Gates --> Provider["Provider gate"]
  Gates --> Plan["Tool-plan gate"]
  Gates --> Args["Slot gate"]
  Gates --> Target["Target gate"]
  Gates --> Product["Policy gate"]
  Gates --> State["Final-state gate"]
  Gates --> Flow["Flow gate"]
  Gates --> Voice["Voice gate"]
  Gates --> Planner["Planner-eligible score"]
```

The agent still handles ambiguity. The app supplies tools, checks tool calls, applies deterministic product rules, and proves the ledger.

---

## Proposed Data Shapes

```swift
public enum ReplayGateStatus: String, Codable, Equatable, Sendable {
  case pass
  case fail
  case notMeasured
  case notEligible
}
```

```swift
public struct ReplayGateScores: Codable, Equatable, Sendable {
  public var provider: ReplayGateStatus
  public var toolPlan: ReplayGateStatus
  public var argumentSlots: ReplayGateStatus
  public var targetBinding: ReplayGateStatus
  public var policy: ReplayGateStatus
  public var finalState: ReplayGateStatus
  public var flow: ReplayGateStatus
  public var voice: ReplayGateStatus
  public var plannerEligible: Bool
  public var failedGateIDs: [String]
}
```

```swift
public struct ExpectedSnapshotAssertion: Codable, Equatable, Sendable {
  public var activeStagedRefs: [String]?
  public var retractedStagedRefs: [String]?
  public var absentActiveStagedRefs: [String]?
  public var stagedOperationCount: Int?
  public var focusIndex: Int?
  public var stage: ReviewStage?
  public var subStep: ReviewSubStep?
  public var pendingConfirmationRefs: [String]?
  public var acceptedRefs: [String]?
}
```

```swift
public struct ProviderCallTrace: Codable, Equatable, Sendable {
  public var lane: ProviderCallLane
  public var providerID: String
  public var modelID: String
  public var requestPolicyID: String?
  public var schemaMode: String?
  public var supportedParameters: [String]
  public var timeoutMilliseconds: Int?
  public var latencyMilliseconds: Double?
  public var errorClass: String?
  public var responseByteCount: Int?
  public var failureExcerpt: String?
  public var failureArtifactPath: String?
  public var redactionApplied: Bool
}
```

The names can change during implementation. The contract matters: one turn can expose all gate results, post-state checks, and provider-call facts.

---

## Implementation Units

### U1. Add named replay gates

- **Goal:** Stop hiding distinct failures behind `semanticPassed`.
- **Requirements:** R1, R2, R3, R4, R5.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`, `VocalReviewBackendTests/RuntimeProfileTests.swift`, `VocalReviewReplay/VocalReviewReplay.swift`.
- **Approach:** Add `ReplayGateScores` to `ReplayTurnScore`. Compute gates from existing values first: provider error class, missing or extra operations, argument accuracy, target accuracy, forbidden operations, flow, voice budget, banned phrases, and required phrases. Keep `semanticPassed` as the rollup. Mark `policy` as `notMeasured` until U6 emits policy events. Add planner-eligible aggregate counts to the backend report and matrix markdown.
- **Tests:**
  - Provider error fails the provider gate and the rollup.
  - Provider error makes planner quality `notEligible`, not failed.
  - Wrong title fails the slot gate, but target and flow gates remain green.
  - Wrong task target fails only the target gate when the operation and slot text match.
  - Long or unsafe reply fails voice without erasing a correct tool plan.
  - Multiple failed gates appear together in score output.
  - Matrix output includes planner-eligible denominator and pass count.

### U2. Add thin provider-call traces

- **Goal:** Make provider failures debuggable before running more broad matrices.
- **Requirements:** R4, R14, R15, R16.
- **Files:** `VocalReviewCore/Brain/SubmitTurnResult.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewIntegrations/LLM/CodexAppServerBrain.swift`, `VocalReviewBackend/Evaluation/BackendReplayRunner.swift`, `VocalReviewReplay/VocalReviewReplay.swift`.
- **Approach:** Capture one trace per provider call. Start with lane, provider, model, request policy, schema mode, supported params, timeout, latency, error class, and a bounded redacted failure excerpt or artifact pointer. Attach traces to `ReplayTurnResult` and matrix JSON. Markdown should summarize counts by lane and link failed-response artifacts when present.
- **Tests:**
  - `invalidJSON` from edit extraction marks the edit lane and stores bounded failed-response evidence.
  - `missingContent` from spoken response marks the spoken lane.
  - `missingContent` from edit extraction marks the edit lane.
  - Matrix rows include request policy, schema mode, and supported-parameter metadata.
  - A top-level provider failure still emits fixture-level provider metadata when available.
  - Redaction removes obvious credentials and caps excerpt length.

### U3. Add final-state assertions

- **Goal:** Prove state, not only emitted operations.
- **Requirements:** R1, R2, R10, R11.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `VocalReviewBackend/Evaluation/BackendReplayRunner.swift`, `Fixtures/golden-opsets/stage-a-project-walk.jsonl`, `Fixtures/golden-opsets/june-12-mark-reviewed.jsonl`.
- **Approach:** Add `expectedSnapshot` to `GoldenTurnCase`. Capture both pre-turn alias context and post-turn snapshot in `ReplayTurnResult`. Resolve aliases such as `latestStagedChange` against the pre-turn snapshot, then test active staged refs, retracted staged refs, staged count, focus index, stage, substep, and pending confirmation against the post-turn snapshot.
- **Tests:**
  - A retract turn fails when the operation appears but the staged ref stays active.
  - A successful retract passes when `latestStagedChange` existed only in the pre-turn snapshot.
  - A "move on" turn fails when `markProjectReviewed` stages but focus does not advance.
  - A confirmation turn fails when a destructive operation loses its confirmation state.
  - Existing fixtures still load when `expectedSnapshot` is absent.

### U4. Validate fixtures before provider calls

- **Goal:** Keep bad fixtures from polluting provider matrices.
- **Requirements:** R12, R13.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `VocalReviewReplay/VocalReviewReplay.swift`, `Fixtures/golden-opsets/README.md`.
- **Approach:** Add a `GoldenFixtureValidator` that runs after JSONL load. It should reject destructive expected operations without target assertions, duplicate ambiguous staged-ref aliases, unknown snapshot assertion keys, and mismatched assertion counts where order matters.
- **Tests:**
  - `dropTask`, `markTaskDone`, `setProjectStatus`, `moveToSomeday`, and `retract` require target or staged-ref assertions.
  - Matrix mode stops before fetching OpenRouter metadata when fixture validation fails.
  - All committed fixtures pass validation.

### U5. Make edit extraction a stricter tool-selection lane

- **Goal:** Reduce model-owned generation without removing natural speech.
- **Requirements:** R6, R7, R8, R9.
- **Files:** `VocalReviewCore/Brain/SubmitTurnResult.swift`, `VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewCoreTests/SubmitTurnSchemaTests.swift`.
- **Approach:** Keep `EditExtractionResult.operations`, but describe it as tool selection in prompts and schema comments. Add source span and model confidence where useful. Force unsupported extras through existing policy rejection. Clamp spoken replies against accepted operations, but keep the natural spoken lane when it is truthful and concise. Do not replace the voice model with a mechanical ledger readout unless the ledger and spoken reply conflict.
- **Tests:**
  - A model may fill a next-action title, waiting-for title, date, destination, or note text.
  - A model may not silently drop a required deterministic operation.
  - A model extra that policy rejects does not appear in the final spoken reply.
  - The reply names accepted staged refs or uses a concise generic readback when clamping is needed.
  - A truthful natural reply stays natural and does not regress into command-like wording.

### U6. Split deterministic policy into a scored boundary

- **Goal:** Make product rules testable as product rules.
- **Requirements:** R1, R8.
- **Files:** `VocalReviewCore/Engine/ReviewEngine.swift`, `VocalReviewCore/Engine/ReviewPolicyResolver.swift`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewCoreTests/OperationPolicyTests.swift`.
- **Approach:** Extract the existing deterministic review rules into an internal resolver after U1 through U3 land. Preserve behavior first. The resolver should accept utterance, context, proposed tool requests, and fixed review date, then return repaired proposals, pruned proposals, deterministic reply hint, and policy events. Those events turn the policy gate from `notMeasured` into pass or fail.
- **Tests:**
  - `move on` stages `markProjectReviewed` and advances.
  - `due today` binds to the focused task and the fixed review date.
  - `complete and waiting on X` stages completion plus waiting-for and prunes project-done.
  - `hold until <date>` stages status plus defer date.
  - `delete them all` expands across visible open actions.
  - `scratch that` retracts the latest active staged change.
  - Ambiguous utterances still clarify.

### U7. Add corpus admission metadata

- **Goal:** Grow coverage without lowering trust.
- **Requirements:** R10, R12, R13.
- **Files:** `Fixtures/golden-opsets/README.md`, `Fixtures/golden-opsets/corpus-manifest.json`, `VocalReviewReplay/VocalReviewReplay.swift`, `docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md`.
- **Approach:** Register committed fixtures in a manifest with source session, confidence tier, fixture owner, redaction status, session fixture, and expected state coverage. Use the older June 9 and June 12 candidates only after U1 through U4 make failures interpretable.
- **Tests:**
  - All committed fixtures have manifest rows.
  - `all-golden` reads the manifest instead of a hard-coded fixture list.
  - Missing or unredacted source metadata fails fixture validation.

---

## Recommended Order

1. Land U1 plus the thin U2 provider trace first. Better gates and failed-response evidence will make every hosted result interpretable.
2. Land U3 final-state assertions next. Post-state proof will make policy and flow failures concrete.
3. Land U4 before another broad provider matrix. Bad fixtures waste runs and blur results.
4. Land U5 after the gates exist. That lets us prove whether the stricter tool contract improves planning without making the app feel robotic.
5. Land U6 as behavior-preserving extraction. The existing policy rules already work; the refactor should make ownership clearer.
6. Land U7 last. Corpus breadth helps only after the harness can explain failures.

---

## Acceptance Gates

- `xcodebuild test -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS' -only-testing:VocalReviewCoreTests/GoldenReplayTests -only-testing:VocalReviewCoreTests/ReviewEngineTests -only-testing:VocalReviewCoreTests/SubmitTurnSchemaTests -only-testing:VocalReviewBackendTests/RuntimeProfileTests` passes.
- `VocalReviewReplay all-golden --profile fixture-offline` passes all committed fixtures.
- A hosted matrix report includes gate counts, provider-call lane counts, planner-eligible counts, final-state failures, and bounded failed-response evidence.
- The latest contender matrix can distinguish provider compatibility failures from tool-plan failures and can say which turns counted toward model-quality scoring.
- The installed app path remains a separate release proof after code behavior changes.

---

## Source Evidence

- `docs/review-artifacts/2026-06-18-last30days-harness-research-summary.md`
- `docs/review-artifacts/2026-06-18-vocal-review-harness-system-map.md`
- `docs/review-artifacts/2026-06-18-coding-model-harness-analysis.md`
- `docs/review-artifacts/2026-06-18-openrouter-latest-contenders-all-golden.md`
- `docs/review-artifacts/2026-06-18-openrouter-latest-contenders-compat-all-golden.md`
- `VocalReviewCore/Eval/GoldenReplay.swift`
- `VocalReviewCore/Engine/ReviewEngine.swift`
- `VocalReviewCore/Operations/OperationPolicy.swift`
- `VocalReviewCore/Brain/SubmitTurnResult.swift`
- `VocalReviewBackend/Evaluation/BackendReplayRunner.swift`
- `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`
- `VocalReviewReplay/VocalReviewReplay.swift`
