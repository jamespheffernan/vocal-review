# Vocal Review Harness Subagent Goal Prompts

Date: 2026-06-18
Branch: `codex/vocal-review-native-rebuild`
Repo: `/Users/jamesheffernan/GitHub/Vocal Review`

## Integration Goal

Make the Vocal Review replay harness trustworthy enough to compare weaker hosted models against older successful behavior, not just the current Stage A sentinel.

The harness now has named gates, provider traces, planner-eligible scoring, and opt-in `expectedSnapshot` checks. The next work should harden the corpus and measurement layer around those gates.

Every subagent must assume other agents are editing the repo. Do not revert unrelated files. Read nearby code before editing. Keep changes inside your lane unless a shared helper clearly belongs in `VocalReviewCore/Eval/GoldenReplay.swift` or `VocalReviewReplay/VocalReviewReplay.swift`; if so, state the integration risk in your handoff.

Final integration should pass:

```bash
xcodebuild test -scheme VocalReview -destination 'platform=macOS'
```

```bash
xcodebuild -scheme VocalReview -destination 'platform=macOS' build
/Users/jamesheffernan/Library/Developer/Xcode/DerivedData/VocalReview-bfvcxanrannmgkayojrqzzpxevre/Build/Products/Debug/VocalReviewReplay all-golden --profile fixture-offline
```

## Shared Context

Use these files first:

- `docs/plans/2026-06-18-002-refactor-replay-harness-gates-plan.md`
- `docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md`
- `docs/review-artifacts/2026-06-18-vocal-review-harness-system-map.md`
- `Fixtures/golden-opsets/README.md`
- `Fixtures/golden-opsets/stage-a-project-walk.jsonl`
- `VocalReviewCore/Eval/GoldenReplay.swift`
- `VocalReviewReplay/VocalReviewReplay.swift`
- `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`

Keep `stage-a-project-walk.jsonl` as the fast sentinel. Do not let broad corpus work weaken it.

## Prompt 1: Older Successful Session Corpus

You are the corpus expansion agent for Vocal Review.

Goal: convert older successful sessions into a broader redacted replay corpus. The user has asked for this before, so treat it as the highest-priority lane.

Start from `docs/review-artifacts/2026-06-18-older-successful-session-corpus-candidates.md`. Build the P0 fixtures first. Prefer real app sessions over synthetic bakeoff sessions. Redact private task names, checkout URLs, account names, and people unless exact wording is needed to define the expected operation.

Own these files:

- `Fixtures/golden-opsets/*.jsonl`
- `Fixtures/golden-opsets/README.md`
- Optional source notes under `docs/review-artifacts/`

Avoid Swift code unless the fixture shape cannot express a needed truth. If you must change Swift schema code, stop and explain the needed field before editing.

Deliverables:

- Add at least three P0 fixture files from the candidate list.
- Each fixture must include source provenance, confidence, redaction notes, expected operation assertions, expected flow, and any forbidden operations.
- Use deterministic staged-ref aliases when a later turn retracts or modifies an earlier staged operation.
- Run `VocalReviewReplay all-golden --profile fixture-offline` and include the result.

Acceptance:

- The fixtures catch target, argument, or flow mistakes that operation-kind scoring alone would miss.
- `stage-a-project-walk.jsonl` still passes.
- Existing fixtures still pass.

## Prompt 2: Final-State Assertion Retrofit

You are the final-state assertion agent for Vocal Review.

Goal: add `expectedSnapshot` coverage to the highest-signal existing fixtures, so replay proves state, not only emitted operations.

Start with:

- `Fixtures/golden-opsets/stage-a-project-walk.jsonl`
- `Fixtures/golden-opsets/june-12-mark-reviewed.jsonl`
- `Fixtures/golden-opsets/june-12-someday-route.jsonl`
- `Fixtures/golden-opsets/june-12-drop-open-actions.jsonl`
- `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl`

Own these files:

- Existing `Fixtures/golden-opsets/*.jsonl`
- `VocalReviewCoreTests/GoldenReplayTests.swift` only if a missing test would let bad snapshot behavior pass.

Deliverables:

- Add `expectedSnapshot` assertions to at least five turns across at least three fixtures.
- Cover active staged refs, absent active staged refs, staged operation count, focus index, stage or substep, and pending confirmation where appropriate.
- Add or update focused tests if the current scorer would accept a false positive.

Acceptance:

- A retract operation fails if the target staged ref remains active.
- A `move on` or `markProjectReviewed` case fails if focus does not advance as expected.
- A destructive confirmation turn preserves pending confirmation state when required.
- All offline golden fixtures pass.

## Prompt 3: Repeat-Trial Model Matrix Runner

You are the model measurement agent for Vocal Review.

Goal: run repeat-trial matrices that use the new gate outputs, then summarize variance by model, fixture, gate, and provider error class.

Start with the current OpenRouter model files in `docs/coach/eval-local/`. Use the app credential path that replay already supports. Do not assume environment-only keys.

Own these files:

- New matrix config files under `docs/coach/eval-local/`
- New report artifacts under `docs/review-artifacts/`
- No production Swift unless the report command cannot expose already-computed data.

Run at least:

- Stage A sentinel, 5 trials, current contenders.
- All-golden corpus, 3 trials, a smaller shortlist.
- A compatibility sweep for latest OpenRouter contenders if model metadata has changed.

Before choosing "latest" model IDs, look them up from OpenRouter metadata or the replay catalog path. Do not rely on old names.

Deliverables:

- JSON and Markdown reports for each matrix.
- A short summary that separates provider compatibility, planner quality, final-state failures, flow failures, and voice failures.
- A recommendation table: keep, retest, exclude, or needs harness fix.

Acceptance:

- Provider failures are excluded from planner-quality denominators.
- Repeated trials expose variance rather than a single lucky pass.
- Slow models report latency in a way that affects practical model choice.

## Prompt 4: Gate Dashboard Artifact

You are the harness visualization agent for Vocal Review.

Goal: build a local dashboard or report that shows what parts of the system do what and how often each part succeeds.

Start from the latest matrix JSON files in `docs/review-artifacts/`, especially:

- `2026-06-18-openrouter-expanded-all-golden-matrix.json`
- `2026-06-18-openrouter-coding-candidate-all-golden.json`
- `2026-06-18-openrouter-deepseek-gates-smoke.json`

Own these files:

- Dashboard/report files under `docs/review-artifacts/`
- Optional scripts under `scripts/` if the repo already has a suitable pattern.

Deliverables:

- A human-readable HTML or Markdown dashboard.
- Charts or tables by model, fixture, gate, provider error class, and latency.
- A system-flow view that maps gates to the runtime stages: provider adapter, planner, target resolver, policy, state apply, flow router, spoken reply.

Acceptance:

- A reader can identify the weakest step without reading raw JSON.
- Stage A and all-golden results can appear together without hiding corpus size.
- Provider compatibility and planner competence are visually separate.

## Prompt 5: Fast Stage A Regression Sentinel

You are the regression-sentinel agent for Vocal Review.

Goal: make Stage A the fast harness health check that runs before broader expensive matrices.

Own these files:

- `VocalReviewReplay/VocalReviewReplay.swift`
- `docs/coach/eval-local/*stage-a*`
- `scripts/*` if an existing script pattern fits
- Tests only where needed

Deliverables:

- A single command or script that runs Stage A against a configured shortlist and emits JSON plus Markdown.
- Clear pass/fail thresholds for provider, planner, final-state, flow, and voice gates.
- A cheap offline mode that proves the fixture and deterministic scorer before any provider call.

Acceptance:

- Fixture validation runs before OpenRouter metadata fetches or hosted calls.
- A model with provider errors fails compatibility but does not count as a planner-quality failure.
- A model with correct operations but wrong final state fails the sentinel.
- The command is documented in `Fixtures/golden-opsets/README.md` or a nearby eval README.

## Prompt 6: Integration Agent

You are the integration agent for the Vocal Review harness hardening swarm.

Goal: merge the subagent lanes into one coherent harness step.

Process:

1. Read each handoff before editing.
2. Inspect diffs file by file.
3. Resolve fixture schema conflicts manually.
4. Keep the corpus broadening, snapshot assertions, repeat matrices, dashboard, and Stage A sentinel independent where possible.
5. Run the full verification commands.
6. Write a concise integration report under `docs/review-artifacts/`.

Acceptance:

- Full Xcode tests pass.
- Offline all-golden passes.
- Stage A sentinel passes offline and hosted for at least one known-good model.
- The dashboard names the weakest gates.
- The report states which models need retest, which failures are provider compatibility, and which failures reveal harness gaps.
