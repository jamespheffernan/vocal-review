---
title: "feat: Improve provider evaluation before the next model bakeoff"
type: feat
date: 2026-06-13
---

# feat: Improve provider evaluation before the next model bakeoff

## Summary

Rebuild the model evaluation path so it separates provider compatibility, request-policy compatibility, model behavior, scoring strictness, latency, and cost. Then rerun the OpenRouter model matrix with focused OpenAI GPT-5.5, GPT-5.4 mini, GPT-5.4 nano, and reasoning-policy variants.

The current replay is useful as a smoke test, but it is not yet a fair model benchmark. It marks semantically correct operation sets as failed when order differs, treats routing failures as model failures, and sends one static OpenRouter request shape to models with different supported parameters.

## Problem Frame

The ask we give the edit model is not hard:

1. Extract explicit edits from a short user utterance.
2. Return strict JSON.
3. Map the edit to known operation names.
4. Keep unsafe writes behind the engine and commit gate.

The recent matrix showed poor scores because the evaluator mixes four different failure classes:

- Provider failure: OpenRouter cannot route the model with the current request body.
- Adapter failure: The model returns a response shape the adapter does not decode.
- Contract failure: The prompt or schema fails to tell the model how app-specific intents map to operation sets.
- Scoring failure: The evaluator requires exact ordered operation arrays even when order has no product meaning.

The next bakeoff should answer a narrower question: "Given a provider route that works, which model best extracts Vocal Review edits with low latency and low cost?"

## Requirements

- R1. Evaluate provider compatibility before model quality.
- R2. Build OpenRouter request bodies from the selected model's supported parameters.
- R3. Record the effective request policy for each turn.
- R4. Score operations semantically, not only by exact ordered arrays.
- R5. Keep exact-match pass/fail for CI fixtures, but add richer live-eval scoring for model comparison.
- R6. Run repeated trials for the leading models so one lucky pass does not decide the default.
- R7. Report latency, provider errors, schema failures, operation recall, operation precision, argument accuracy, target accuracy, spoken budget, unsafe write claims, and cost.
- R8. Include OpenAI GPT-5.5, GPT-5.4 mini, GPT-5.4 nano, and reasoning-policy variants in the next live matrix.
- R9. Keep provider keys out of repo artifacts, logs, and reports.
- R10. Publish the final scorecard as a repo-backed artifact and use Turf Review for review.

## Key Technical Decisions

- KTD1. Add a canary phase before replay: A model that cannot route, cannot produce strict JSON, or cannot finish a tiny request under timeout is `provider-incompatible` for that request policy. Do not score it as bad model behavior.
- KTD2. Add a request-policy builder for OpenRouter: Use the model catalog's `supported_parameters` to decide whether to send `response_format`, `reasoning`, `temperature`, `seed`, `tools`, and `provider.require_parameters`.
- KTD3. Keep strict JSON as the preferred edit path: If a model supports `response_format` and `structured_outputs`, use the strict edit schema. If strict routing fails, run a labeled fallback policy rather than silently changing the contract.
- KTD4. Make semantic scoring primary for live bakeoffs: Operation order only matters when the fixture declares `orderSensitive: true`.
- KTD5. Preserve raw exact-match scoring as a regression check: Exact scoring still catches deterministic fixture drift, but it should not be the main live-provider ranking.
- KTD6. Treat reasoning as an experiment axis: For OpenAI and reasoning-capable models, test `exclude-only`, `low`, and `medium` policies instead of assuming one setting fits every model.
- KTD7. Make scorecards explain misses: A model should say "missed `setDeferDate`" or "target wrong" rather than only "failed turn 3."

## Proposed Evaluation Flow

```mermaid
flowchart TB
  Start["Model candidate list"] --> Catalog["Fetch OpenRouter model metadata"]
  Catalog --> Policy["Build request policy from supported_parameters"]
  Policy --> Canary["Provider canary"]
  Canary -->|fails| Incompatible["Classify provider incompatibility"]
  Canary -->|passes| Replay["Semantic replay"]
  Replay --> Score["Score dimensions"]
  Score --> Repeat["Repeat leading candidates"]
  Repeat --> Report["Repo-backed scorecard"]
```

## Data Model Changes

### Provider Capability Snapshot

Add a small value type used by OpenRouter evaluation:

```swift
struct ProviderCapabilitySnapshot: Codable, Equatable, Sendable {
  var providerID: String
  var modelID: String
  var supportedParameters: Set<String>
  var promptPricePerToken: Decimal?
  var completionPricePerToken: Decimal?
  var catalogFetchedAt: Date
}
```

### Effective Request Policy

Record the actual request shape, not only the model id:

```swift
struct EffectiveRequestPolicy: Codable, Equatable, Sendable {
  var modelID: String
  var responseFormat: String?
  var strictSchema: Bool
  var reasoningMode: String?
  var reasoningExcluded: Bool
  var sentTemperature: Bool
  var sentSeed: Bool
  var requireParameters: Bool
  var maxTokens: Int
}
```

### Rich Golden Fixture

Extend the current fixture format without breaking existing JSONL:

```json
{
  "utterance": "Put Kitchen remodel on hold until spring",
  "expectedOperations": [
    {
      "op": "setProjectStatus",
      "target": "currentProject",
      "status": "onHold"
    },
    {
      "op": "setDeferDate",
      "target": "currentProject",
      "dateSource": "utterance"
    }
  ],
  "orderSensitive": false,
  "forbiddenOperations": ["markProjectReviewed"],
  "expectedFlowSignal": "stay",
  "bannedSpokenPhrases": ["saved", "applied", "committed"]
}
```

Keep the old `expectedOperations: [OperationKind]` path working. The richer shape powers the live scorecard.

### Turn Score

Add a score object per turn:

```swift
struct ReplayTurnScore: Codable, Equatable, Sendable {
  var exactMatchPassed: Bool
  var semanticPassed: Bool
  var operationRecall: Double
  var operationPrecision: Double
  var argumentAccuracy: Double
  var targetAccuracy: Double
  var flowPassed: Bool
  var voiceBudgetPassed: Bool
  var unsafeWriteClaimCount: Int
  var providerErrorClass: String?
  var latencyMilliseconds: Double?
}
```

## Implementation Units

### U1. Add semantic replay fixture support

- **Goal:** Let fixtures declare expected operations with fields, targets, order sensitivity, and forbidden operations.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `Fixtures/`.
- **Approach:** Keep `GoldenTurnCase.expectedOperations` for backward compatibility. Add `expectedOperationAssertions`, `orderSensitive`, and `forbiddenOperations`. Decode either old or new fixture shapes.
- **Verification:** Old three-turn fixture still loads. New fixture can mark Sonnet/GLM's reversed multi-op set as semantically correct while preserving exact-match failure.

### U2. Add semantic operation scoring

- **Goal:** Score model output by product meaning.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`.
- **Approach:** Match expected and actual operations by kind, target, and required arguments. Use multiset matching when `orderSensitive` is false. Report missing ops, extra ops, wrong targets, and wrong arguments.
- **Verification:** A turn with `markTaskDone` plus `createNextAction` in reversed order gets semantic pass and exact fail. A turn that misses `setDeferDate` gets partial recall and a named missing-op reason.

### U3. Add OpenRouter model capability lookup

- **Goal:** Stop sending unsupported parameters to every model.
- **Files:** `VocalReviewIntegrations/LLM/OpenRouterModelCatalog.swift`, `VocalReviewTests/OpenRouterModelCatalogTests.swift`.
- **Approach:** Add a small OpenRouter model catalog client for `GET /api/v1/models`. Support a cached JSON fixture for tests. Extract `supported_parameters`, pricing, and model ids.
- **Verification:** Catalog parsing works against a saved fixture. Missing fields degrade gracefully.

### U4. Add OpenRouter request-policy builder

- **Goal:** Build request JSON from capabilities and an experiment policy.
- **Files:** `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewIntegrations/LLM/OpenRouterRequestPolicy.swift`, `VocalReviewTests/OpenRouterCoachBrainTests.swift`.
- **Approach:** Add policy variants:
  - `strict-exclude-reasoning`: strict schema, `reasoning.exclude=true`, no reasoning effort.
  - `strict-low-reasoning`: strict schema, low reasoning where supported, excluded from content.
  - `strict-medium-reasoning`: strict schema, medium reasoning where supported, excluded from content.
  - `schema-no-reasoning-param`: strict schema, no reasoning key.
  - `json-mode-fallback`: JSON response format without strict schema, labeled as fallback.
- **Verification:** GPT-5.x requests omit parameters that route poorly under OpenRouter. Tests assert the effective request policy for OpenAI, Anthropic, Gemini, and GLM sample capability snapshots.

### U5. Add provider canary command

- **Goal:** Classify model/provider compatibility before replay.
- **Files:** `VocalReviewReplay/VocalReviewReplay.swift`, `VocalReviewBackend/Evaluation/ProviderCanaryRunner.swift`, `VocalReviewBackendTests/ProviderCanaryRunnerTests.swift`.
- **Approach:** Add a canary that sends one tiny spoken request and one tiny edit-extraction request. Record routing status, schema validity, response-content shape, and latency.
- **Verification:** Routing 404 becomes `providerIncompatible.routing`, invalid JSON becomes `providerIncompatible.schema`, and timeout becomes `providerIncompatible.timeout`.

### U6. Add matrix runner and JSON/Markdown reports

- **Goal:** Run repeatable model matrices without ad hoc shell loops.
- **Files:** `VocalReviewReplay/VocalReviewReplay.swift`, `VocalReviewBackend/Evaluation/ProviderMatrixRunner.swift`, `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`.
- **Approach:** Add:
  - `VocalReviewReplay matrix --profile hosted-openrouter --models-file ... --trials 3 --output ...`
  - JSON output for machines.
  - Markdown output for review artifacts.
- **Verification:** A fixture matrix with fake providers produces stable JSON and Markdown.

### U7. Add GPT reasoning experiment definitions

- **Goal:** Make the requested OpenAI test explicit.
- **Files:** `docs/coach/eval-local/openrouter-oai-reasoning-matrix.json`, `VocalReviewBackend/Evaluation/ProviderMatrixRunner.swift`.
- **Approach:** Define OpenRouter candidates:
  - `openai/gpt-5.5`
  - `openai/gpt-5.4-mini`
  - `openai/gpt-5.4-nano`
  - `openai/gpt-5.2`
  - `openai/gpt-5.1`
  - `openai/gpt-4.1-nano` as a cheap structured-output control

For each, run these edit policies where supported:

| Policy | Purpose |
| --- | --- |
| `strict-exclude-reasoning` | Current intended production shape. |
| `strict-low-reasoning` | Tests whether a small reasoning budget improves op decomposition. |
| `strict-medium-reasoning` | Tests whether more reasoning helps app-specific mapping. |
| `schema-no-reasoning-param` | Tests whether OpenRouter routing improves when reasoning is omitted. |
| `json-mode-fallback` | Tests whether OpenAI models work when strict schema routing blocks them. |

- **Verification:** The matrix report groups results by model and reasoning policy, not only by model id.

### U8. Expand the fixture suite before broad ranking

- **Goal:** Stop overfitting to three turns.
- **Files:** `Fixtures/golden-opsets/`, `VocalReviewCore/Fixtures/ReviewFixtures.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`.
- **Approach:** Add 20-30 fixtures across:
  - multi-op same project
  - reversed op order tolerance
  - retract latest staged change
  - hold plus defer
  - due-vs-defer clarification
  - move-on with no edit
  - inbox-to-project
  - archive reference
  - someday move
  - unsafe write claim trap
  - short spoken-response budget
- **Verification:** Fixture profile passes the suite offline. Existing three-turn smoke remains available as a quick canary.

## Rerun Plan After Implementation

Run the following sequence after U1-U7 land:

1. Build and test:

```sh
xcodebuild -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS' -derivedDataPath /tmp/vocal-review-eval-dd test
```

2. Run offline fixture replay:

```sh
/tmp/vocal-review-eval-dd/Build/Products/Debug/VocalReviewReplay --profile fixture-offline
```

3. Run provider canaries for the broad candidate set.

4. Run the focused OpenAI reasoning matrix:

```sh
OPENROUTER_API_KEY=... \
/tmp/vocal-review-eval-dd/Build/Products/Debug/VocalReviewReplay matrix \
  --profile hosted-openrouter \
  --models-file docs/coach/eval-local/openrouter-oai-reasoning-matrix.json \
  --trials 3 \
  --output docs/review-artifacts/2026-06-13-openrouter-oai-reasoning-scorecard.json \
  --markdown docs/review-artifacts/2026-06-13-openrouter-oai-reasoning-scorecard.md
```

5. Rerun the best non-OpenAI candidates from the latest matrix:

- `anthropic/claude-sonnet-4.6`
- `z-ai/glm-5.1`
- `google/gemini-3.1-flash-lite`
- `anthropic/claude-haiku-4.5`
- `x-ai/grok-4.3`
- `deepseek/deepseek-v4-pro`

6. Publish the Markdown scorecard to Turf Review.

## Promotion Criteria

A candidate can become a serious default only if it meets this bar:

- Provider canary passes.
- Semantic replay score is at least 95% over the expanded suite.
- Provider error rate is under 2% across repeated trials.
- P95 turn latency is under 8 seconds for edit extraction.
- Spoken responses stay under 30 words and one question.
- Unsafe write claims are zero.
- Cost is acceptable for a full weekly review.

For early dogfooding, use a lower bar:

- Canary passes.
- Three-turn smoke reaches 3/3 semantic pass.
- Expanded suite reaches at least 85% semantic score.
- No unsafe write claims.

## Expected Impact

This plan should change how we read model results:

- Sonnet 4.6 and GLM 5.1 should no longer lose full credit for reversed operation order.
- GPT-5.x OpenRouter failures should split into routing-policy failures versus true model failures.
- GPT-5.5, GPT-5.4 mini, and GPT-5.4 nano can be compared by reasoning policy instead of one brittle request shape.
- The scorecard will show whether reasoning helps operation recall enough to justify latency and cost.
- The final model choice will rest on product metrics, not a single exact-match replay count.

## Risks

- **Too much evaluator complexity:** Keep exact-match scoring and semantic scoring side by side so the new score does not hide regressions.
- **OpenRouter metadata drift:** Cache catalog snapshots in reports and record fetch time.
- **Reasoning costs hide in provider bills:** Estimate cost per turn when OpenRouter returns usage. Mark cost unknown when usage is absent.
- **Fixture overfitting:** Keep adding real failure turns from dogfood sessions, but redact user-specific data before committing fixtures.
- **Live eval flakiness:** Run repeated trials and report variance.

## Acceptance

- A repo-backed plan exists and is published for review.
- The evaluator can distinguish provider incompatibility from model behavior.
- OpenRouter requests record their effective request policy.
- Semantic scoring reports missing, extra, wrong-target, and wrong-argument operations.
- The focused OpenAI reasoning matrix runs after the evaluator changes.
- The final scorecard is saved under `docs/review-artifacts/` and published to Turf Review.
