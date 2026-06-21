# Vocal Review Harness Integration Status

Date: 2026-06-19

## Current State

The committed corpus has 42 turns across 27 golden fixtures. The manifest marks 16 turns across 7 fixtures as held-out and tracks 28 behavior tags.

`fixture-offline` is now an orchestration smoke lane. It proves fixture wiring, engine flow, scoring, and final-state assertions. It does not rank coach quality because `FixtureCoachBrain` still returns deterministic answers for known utterances.

The current full hosted matrix still comes from the earlier 39-turn run. That run found the same state-management failures across GPT-5.5, DeepSeek V3.2, and DeepSeek V4 Pro. The 42-turn hosted full-corpus gate has not run yet after this trust refactor.

## Trust Refactor

The harness now separates smoke from quality:

- Offline all-golden smoke labels `Fixture Offline Smoke` and `all-golden-smoke`.
- Hosted matrix rows label quality runs and emit pass@k verdicts.
- Matrix defaults to 5 trials and a semantic pass@k threshold of 0.8.
- `scripts/run-hosted-quality-gate.py` wraps the full hosted gate, streams progress, handles interrupts, and caches by model, policy, fixture, prompt, schema, threshold, trial count, and deterministic-policy mode.
- `scripts/run-pre-release-gates.sh` runs the offline smoke and then the hosted quality gate as the pre-release check.
- The manifest owns corpus membership, held-out status, behavior tags, and coverage gaps.
- Golden fixtures can assert semantic staged refs such as `staged:active:createProject:first`.
- Scoring accepts intent-equivalent title and spoken-content matches while keeping banned phrases strict.
- Final operations record attribution: brain, deterministic preflight, deterministic policy, confirmation, or auto-review mark.
- Deterministic policy can run in `enabled` or `disabled` mode through profile config, CLI flags, and `VOCAL_REVIEW_DETERMINISTIC_POLICY_MODE`.

## Held-Out Corpus

Held-out fixtures:

| Fixture | Turns |
| --- | ---: |
| `june-09-existing-project-routing` | 2 |
| `june-09-single-action-routing` | 2 |
| `june-09-project-shape-before-action` | 4 |
| `june-12-complete-then-ongoing-verification` | 2 |
| `june-12-complete-then-new-action-followup` | 2 |
| `june-12-rename-due-name-dictionary` | 2 |
| `june-09-low-friction-pushback` | 2 |

Held-out expected values should not change to make a brain or model pass. If the product intent changes, update the manifest rule and treat the corpus edit as a separate review item.

## Hosted Read

The last full hosted matrix covered 39 turns, not the current 42-turn corpus.

| Model | Trials | Exact | Planner | Provider errors | Final-state failures | Read |
| --- | ---: | --- | --- | ---: | ---: | --- |
| `openai/gpt-5.5` | 3 | `26/39`, `26/39`, `23/39` | `32/39`, `31/39`, `29/38` | 1 total | 6, 6, 8 | Strong model, same state-lane misses. Treat these as harness failures. |
| `deepseek/deepseek-v3.2` | 3 | `26/39`, `23/39`, `26/39` | `30/39`, `31/39`, `32/39` | 0 | 9, 11, 7 | Functional and faster than v4-pro, but misses the same core lanes. |
| `deepseek/deepseek-v4-pro` | 3 | `26/39`, `25/39`, `27/39` | `32/38`, `30/39`, `32/39` | 1 total | 8, 10, 8 | Much slower, no accuracy gain, and still has provider instability. |

The weak lanes remain conversational state, target binding, and deterministic product policy. The new 42-turn corpus adds one single-action routing lane that still needs a full hosted read.

## Verification

Passed:

```bash
xcodebuild -project VocalReview.xcodeproj -scheme VocalReviewReplay -configuration Debug build
```

Passed:

```bash
/Users/jamesheffernan/Library/Developer/Xcode/DerivedData/VocalReview-bfvcxanrannmgkayojrqzzpxevre/Build/Products/Debug/VocalReviewReplay all-golden --profile fixture-offline --verbose
```

Result:

- Exact: `42/42`
- Semantic: `42/42`
- Planner: `42/42`
- Provider errors: `0`
- Final-state failures: `0`

Passed:

```bash
xcodebuild test -project VocalReview.xcodeproj -scheme VocalReview \
  -destination 'platform=macOS,arch=arm64' -parallel-testing-enabled NO \
  -only-testing:VocalReviewCoreTests/GoldenReplayTests \
  -only-testing:VocalReviewCoreTests/ReviewEngineTests \
  -only-testing:VocalReviewBackendTests/RuntimeProfileTests \
  -only-testing:VocalReviewBackendTests/InProcessReviewBackendTests/testFixtureOfflineRunsCommittedGoldenCorpus
```

Passed:

```bash
xcodebuild test -project VocalReview.xcodeproj -scheme VocalReview \
  -destination 'platform=macOS,arch=arm64' -parallel-testing-enabled NO \
  -only-testing:VocalReviewBackendTests/InProcessReviewBackendTests/testFixtureOfflineSmokeFailsUnwiredHeldOutStyleCase
```

Passed:

```bash
python3 scripts/run-stage-a-sentinel.py --mode offline \
  --replay-binary /Users/jamesheffernan/Library/Developer/Xcode/DerivedData/VocalReview-bfvcxanrannmgkayojrqzzpxevre/Build/Products/Debug/VocalReviewReplay \
  --output-json docs/review-artifacts/2026-06-19-stage-a-sentinel-offline.json \
  --output-md docs/review-artifacts/2026-06-19-stage-a-sentinel-offline.md
```

Passed:

```bash
python3 scripts/build-gate-history-report.py
```

Passed:

```bash
python3 -m py_compile \
  scripts/run-stage-a-sentinel.py \
  scripts/build-gate-history-report.py \
  scripts/run-hosted-quality-gate.py
bash -n scripts/run-pre-release-gates.sh
python3 scripts/run-hosted-quality-gate.py --print-cache-key
OPENROUTER_API_KEY=dummy python3 scripts/run-hosted-quality-gate.py \
  --replay-binary /bin/echo \
  --output-json /tmp/vocal-review-fake-gate.json \
  --output-md /tmp/vocal-review-fake-gate.md \
  --timeout-seconds 5
```

The fake-binary check exits nonzero because `/bin/echo` writes no matrix artifacts. That proves explicit `--replay-binary` selection works and a zero-exit child cannot fake a gate pass without JSON and Markdown outputs.

Passed hosted Stage A smoke over DeepSeek V3.2 and DeepSeek V4 Pro:

```bash
OPENROUTER_API_KEY="$KEY" /Users/jamesheffernan/Library/Developer/Xcode/DerivedData/VocalReview-bfvcxanrannmgkayojrqzzpxevre/Build/Products/Debug/VocalReviewReplay matrix \
  --models-file docs/coach/eval-local/openrouter-stage-a-sentinel-matrix.json \
  --fixture Fixtures/golden-opsets/stage-a-project-walk.jsonl \
  --session-fixture stage-a \
  --trials 1 \
  --allow-semantic-failures \
  --output docs/review-artifacts/2026-06-19-openrouter-stage-a-verdict-smoke.json \
  --markdown docs/review-artifacts/2026-06-19-openrouter-stage-a-verdict-smoke.md
```

Result:

- `deepseek/deepseek-v3.2`: exact `3/3`, semantic `3/3`, planner `3/3`, final-state failures `0`.
- `deepseek/deepseek-v4-pro`: exact `3/3`, semantic `3/3`, planner `3/3`, final-state failures `0`.
- Attribution counts show deterministic preflight and deterministic policy operations in the report.

## Artifacts

- `Fixtures/golden-opsets/corpus-manifest.json`
- `scripts/run-hosted-quality-gate.py`
- `scripts/run-pre-release-gates.sh`
- `docs/review-artifacts/2026-06-19-stage-a-sentinel-offline.md`
- `docs/review-artifacts/2026-06-19-stage-a-sentinel-offline.json`
- `docs/review-artifacts/2026-06-19-openrouter-stage-a-verdict-smoke.md`
- `docs/review-artifacts/2026-06-19-openrouter-stage-a-verdict-smoke.json`
- `docs/review-artifacts/2026-06-18-vocal-review-gate-history-report.md`
- `docs/review-artifacts/2026-06-18-vocal-review-gate-history-summary.json`

## Remaining Gaps

The full 42-turn hosted matrix still needs a completed 5-trial run. A manual attempt on 2026-06-19 was interrupted after it proved too slow for normal iteration. Use the cached hosted wrapper as a nightly or pre-release job, not as the main harness-development loop.

The pre-release script is wired locally, but no external scheduler or CI runner invokes it yet.

Keep model rankings provisional until the 42-turn hosted gate has current data.
