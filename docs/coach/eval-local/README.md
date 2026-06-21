# Local Evaluation Commands

## Stage A Sentinel

Run Stage A before a broader hosted matrix:

```bash
python3 scripts/run-stage-a-sentinel.py \
  --matrix docs/coach/eval-local/openrouter-stage-a-sentinel-matrix.json \
  --mode hosted
```

The script writes JSON and Markdown under `docs/review-artifacts/` unless you pass `--output-json` and `--output-md`.

The runner enforces this order:

1. Read and validate `Fixtures/golden-opsets/stage-a-project-walk.jsonl`.
2. Run `VocalReviewReplay` with `--profile fixture-offline` as an orchestration smoke test.
3. Stop if fixture validation or the smoke replay fails.
4. Fetch OpenRouter metadata and run hosted models only after the offline gate passes.

Strict Stage A requires `expectedSnapshot` on every turn. Without that coverage, a model can emit the right operations while leaving the review session in the wrong state. The sentinel fails before hosted calls when the fixture lacks those assertions.

The default hosted shortlist lives in `openrouter-stage-a-sentinel-matrix.json`. It uses `google/gemini-2.5-flash` for the spoken lane and checks these edit models:

```text
deepseek/deepseek-v3.2
deepseek/deepseek-v4-pro
```

Pass thresholds:

| Gate | Threshold |
| --- | --- |
| Provider | `providerErrors == 0` |
| Planner | Provider-passing turns only; tool plan, arguments, targets, recall, and precision all equal `1.0` |
| Final state | Every Stage A turn has `expectedSnapshot`; `finalStateFailures == 0` |
| Flow | No flow-gate failed turns |
| Voice | No spoken-content failures, no unsafe write claims, budget passes, average words <= `30` |

Provider errors fail compatibility. They do not count as planner-quality failures because the planner did not return an eligible plan.

Hosted runs default to 5 trials. The Swift matrix runner emits a pass@k verdict and gates `--require-semantic-pass` on `semanticPassAtK >= 0.8` unless you pass `--semantic-pass-rate-threshold`. One flaky trial no longer flips an otherwise passing model.

## Session Harness

`run_sessions.py` now uses `VocalReviewReplay matrix` by default. That path runs the spoken lane, the edit-extraction JSON lane, schema decoding, operation staging, and provider tracing.

```bash
python3 docs/coach/eval-local/run_sessions.py \
  docs/coach/coach-system-prompt-v5.txt \
  docs/coach/eval-local/models_sessions.txt \
  docs/review-artifacts/readback-session-matrix.json
```

The script disables deterministic policy by default and fails if the matrix reports provider errors or if no operation is attributed to the brain. Use `--legacy-spoken-only` only for the old transcript visualizer; that mode does not prove JSON extraction.

Use offline mode when you only want fixture and scorer proof:

```bash
python3 scripts/run-stage-a-sentinel.py --mode offline
```

Build output is required. If the script cannot find `VocalReviewReplay`, build it first:

```bash
xcodebuild -project VocalReview.xcodeproj -scheme VocalReviewReplay -configuration Debug build
```

You can also point the session harness or gate wrappers at a specific binary:

```bash
VOCAL_REVIEW_REPLAY_BIN=/absolute/path/to/VocalReviewReplay \
  python3 docs/coach/eval-local/run_sessions.py \
    docs/coach/coach-system-prompt-v5.txt \
    docs/coach/eval-local/models_sessions.txt \
    docs/review-artifacts/readback-session-matrix.json
```

## Active Harness Iteration

Use focused matrices while changing the harness. They return quickly and keep the failure local to the behavior under work:

```bash
VocalReviewReplay matrix \
  --models-file docs/coach/eval-local/openrouter-stage-a-sentinel-matrix.json \
  --fixture Fixtures/golden-opsets/stage-a-project-walk.jsonl \
  --session-fixture stage-a \
  --trials 1 \
  --allow-semantic-failures \
  --output docs/review-artifacts/focused-stage-a.json \
  --markdown docs/review-artifacts/focused-stage-a.md
```

Swap `--fixture` and `--session-fixture` to target the lane you changed. Use the full gate below only for cached nightly, pre-release, or final ranking work.

## Full-Corpus Hosted Gate

Use this gate for coach quality outside the active edit loop:

```bash
python3 scripts/run-hosted-quality-gate.py
```

The wrapper calls `VocalReviewReplay matrix --all-golden --require-semantic-pass` with 5 trials and `semanticPassAtK >= 0.8`. It streams matrix progress, handles interrupts cleanly, and caches by model list, policy list, fixture hashes, manifest hash, prompt and schema hashes, trial count, semantic threshold, deterministic-policy mode, and the built `VocalReviewReplay` binary hash. Swift scorer or engine changes now invalidate hosted cache entries once you rebuild the replay binary.

Corpus split as of 2026-06-19:

- `fixture-offline all-golden`: 42 smoke turns.
- Hosted-only held-out fixture: 1 fixture.
- Hosted `matrix --all-golden`: 43 total manifest turns.

The hosted gate accepts either `OPENROUTER_API_KEY` in the shell or the same Keychain item the app writes. The wrapper asks `VocalReviewReplay check-setup` for the Swift-owned credential contract, resolves that Keychain item non-interactively, then passes the key through the replay process environment. U2 owns model and runtime drift between hosted gates and the installed app.

`fixture-offline all-golden` skips manifest entries marked `fixture_offline_smoke: false`. Hosted `matrix --all-golden` keeps those entries so the held-out quality rate still tests cases the fixture brain does not know.

Use `--setup-check` or `--dry-run` before spending provider budget:

```bash
python3 scripts/run-hosted-quality-gate.py --setup-check
```

The setup check validates the matrix, manifest, cache key, replay binary discovery, replay binary hash, cache status, and credential source. It runs the replay binary's no-spend setup command and performs a non-interactive credential lookup, but it does not call OpenRouter or run a replay matrix.

Use `--refresh-cache` when you deliberately want new hosted calls. Use `--print-cache-key` to see the replay binary hash and source dependency hashes before spending provider budget.

The cache reuses passes and provider-clean quality failures by default. It skips cached provider-error or unclassified failure artifacts unless you pass `--reuse-failure-cache`, because transient provider failures should not become cached gate truth.

Run the full pre-release gate with:

```bash
scripts/run-pre-release-gates.sh
```

The gate must use the shipping prompt, schema, and default model. If the winner differs from the app default, either change the app default or record why the model is not eligible to ship.

## Immediate Hardening Order

1. Canonicalize the manifest and fail loudly when fixture paths, held-out flags, smoke eligibility, or expected counts disagree.
2. Add the replay binary hash to the hosted cache key.
3. Add a held-out contamination guard that runs independently from deterministic policy mode.
4. Add a wrapper setup check that proves the pre-release wrapper can reach the replay binary and credential source before hosted calls run.

## Bake-Off Stopping Rule

Stop a model round when the cheapest shippable model clears all of these:

- Hosted full-corpus `semanticPassAtK >= 0.8` at `trials >= 5`.
- Held-out semantic pass rate is no worse than the full-corpus rate by more than 0.05.
- Provider-clean trials meet the same pass@k threshold.
- Deterministic operation share is reported, so model quality is not confused with policy assistance.
- The app default matches the gated winner, or the exception is written beside the result.

Do not run another broad matrix until a new fixture, prompt, schema, policy, or model list changes the cache key. The hosted gate wrapper enforces that cache boundary.

## Commit Hygiene

Land golden `.jsonl` or manifest edits separately from `ReviewEngine.swift` and provider changes. If both change together, the review must call out why the expected behavior changed and why the engine change is not just fitting that edited expectation.
