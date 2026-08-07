---
title: Hosted model-quality + provider-timeout concern
type: tracked-concern
date: 2026-06-22
status: RESOLVED — hosted Stage A gate GREEN against production config (glm-5.2, strict-medium-reasoning, .enabled) on 2026-06-22; see Resolution. Caveat: single-trial; model is non-deterministic.
origin: U10 hosted acceptance failure (confirmation-contract rebuild)
related:
  - docs/plans/2026-06-22-confirmation-contract-rebuild-plan.md
  - docs/review-artifacts/2026-06-22-u10-acceptance.md
  - docs/review-artifacts/2026-06-22T17-16-12Z-stage-a-sentinel-hosted.md
---

# Hosted model-quality + provider-timeout concern

Split out from the confirmation-contract rebuild (U1–U10, completed `3188bf8`).
The contract is proven on offline + code evidence. The single hosted acceptance
row failed on grounds **orthogonal to the contract**, so those grounds are
tracked here as a separate concern.

## What failed (U10 hosted row)

Config: `hosted-openrouter`, spoken+edit model `google/gemma-4-31b-it`, policy
`strict-exclude-reasoning`, deterministic mode `disabled`, runtime provider
timeout 45s. Result: `exact=0/3`, `semantic=FAIL 0/3`, `errors=1`, `providerTimeout`.

| Turn | Utterance | Boundary | What happened |
|---|---|---|---|
| 1 | "…mark the first coach reply check done" | `edit-plan` | Model returned `addNote + markTaskDone`; expected `createNextAction + markTaskDone`. **Model edit-plan quality** (non-confirmation turn). |
| 2 | "No, scratch that" | `provider` | Provider timed out at the 45s runtime timeout (trial wall 92.8s). Contract routed the decline to the model correctly; the **provider was slow**. |
| 3 | "Put Pith installed-app trust repair on hold until spring" | `final-state` | Correct ops (`setProjectStatus + setDeferDate`) but final state failed because the **stale turn-1 op was still active after the turn-2 timeout**. Cascade. |

None of these is a confirmation-contract defect. The one confirmation turn
(turn 2 decline) routed correctly and died on a provider timeout.

## Three threads to investigate

1. **Model quality.** Is `gemma-4-31b-it` (current shipping hosted edit model)
   adequate for edit-planning? The `addNote`-vs-`createNextAction` error is a
   planning-quality miss. Synthesize prior eval data (June 19–20 OpenRouter
   model comparisons, hosted quality gates) and current `RuntimeProfile` config.
2. **Timeout.** The 45s runtime provider timeout (`RuntimeProfile.swift:26`)
   fired on turn 2 (trial wall 92.8s). Why did the turn exceed 45s — slow model,
   reasoning tokens, the `strict-exclude-reasoning` policy, or network? Is 45s
   the right value?
3. **Timeout cascade robustness (most likely in-scope code fix).** A timed-out
   turn left a stale staged op that polluted a later turn's final state. Should a
   provider timeout roll back / not leave partial staged state? This is engine/
   backend robustness, independent of model choice.

## Findings

### 1. Model quality — root cause of turn 1 (and most of the failure)

`RuntimeProfile.hostedOpenRouter` pins **both** spoken and edit brains to
`google/gemma-4-31b-it` (`RuntimeProfile.swift:266-280`), mirrored as the
`BrainProviderFactory` default (`:63-64`). **It was never chosen on merit** — it's
the legacy baseline. The June 13 scorecard already said "do not ship as default"
(0/3, `2026-06-13-openrouter-model-candidate-research-and-replay.md:111`); it
persisted by inertia. In the only head-to-head where it was measured it scored
**1/13 (semantic 0.31)** vs peers at 6/13 (0.87) — the worst model ever
benchmarked here.

Current edit-model ranking (43-turn all-golden, `2026-06-20-openrouter-lesser-current-all-golden.md:62-68`):

| Model | Semantic | Provider errors | Notes |
|---|---|---|---|
| `z-ai/glm-5.2` | 40/43 | 1 | best accuracy |
| `qwen/qwen3-coder` | 38/43 | 0 | clean, ~95s |
| `deepseek/deepseek-v3.2` | 38/43 | 2 | invalidJSON ×2 |
| `openai/gpt-5.5` | 38/43 | 0 | clean (fewshot) |
| **`google/gemini-2.5-flash`** | **37/43** | **0** | **fastest (~35s); passes the exact U10 `stage-a-project-walk` fixture 3/3** |

The `addNote`-vs-`createNextAction` miss is *partly* prompt ambiguity on the
`complete-then-new-action-followup` case (even strong models miss it), but gemma
additionally collapses on JSON/timeouts. Prompt tuning is a secondary fix; it
won't rescue gemma.

### 2. Timeout — a symptom of the model choice

The 45s timeout is **per-call (per-lane)** via `withProviderTimeout`, applied
independently to the spoken (`InProcessReviewBackend.swift:276`) and edit (`:310`)
lanes — a turn can run ~90s before tripping. Turn 2 died on the **spoken** lane,
which never returned a trace (cold provider tail; spoken latency varied
2.5s→13.8s within the trial). **Not** reasoning-token leakage (reasoning is off on
the spoken lane) and **not** two-call doubling — it's gemma's cold-tail latency on
a non-SLA route. A faster model (gemini-2.5-flash, ~35s, 0 errors) largely
dissolves this.

### 3. The turn-3 "cascade" — NOT an engine bug; a harness-fidelity gap

The engine is already **all-or-nothing per turn**: `session.stagedOperations` is
mutated only by `apply()` (`ReviewEngine.swift:4191`), which runs *after* both
provider calls return. A timed-out turn throws before `apply()`, so it stages
**nothing** — no partial/stale op is created (`submitText` catch at `:491`
rethrows after only appending audit events). Turn-1's op remaining active is
**by design** (Pith stages across turns, writes only at the commit gate).

The "pollution" is a **harness artifact**: `FullSessionDryRun.swift:103-104` runs
`try await submitText` with no per-turn catch, so turn-2's throw aborts the whole
loop — turn-3 never runs, and the inspected "final state" is the post-turn-1
state, mislabeled as turn-3's failure. Real-app callers treat a thrown turn as
recoverable (`recordRecoveryTurn`, `ReviewEngine.swift:1227`).

## Recommendation

Two small, **in-our-control** changes likely turn the hosted gate green, neither
touching the confirmation contract:

1. **Switch the hosted model off `gemma-4-31b-it` → `google/gemini-2.5-flash`**
   (`RuntimeProfile.swift:266-280`, `BrainProviderFactory.swift:63-64`). Highest
   leverage: fixes turn 1 (quality), dissolves turn 2 (fastest, 0 provider
   errors), and it already passes the exact U10 `stage-a-project-walk` fixture
   3/3. One config change addresses ~2 of the 3 failing turns. (Top-accuracy
   alternatives if cost/latency is acceptable: `z-ai/glm-5.2` 40/43 or
   `gpt-5.5` 38/43.)
2. **Make `FullSessionDryRun` resilient to per-turn provider errors**
   (`FullSessionDryRun.swift:103-104`): wrap the per-turn submit in `do/catch`,
   record a failed `TurnResult`, call `recordRecoveryTurn`, and `continue`.
   This makes the harness mirror real-app recovery, so one timeout no longer
   truncates the session and mislabels an earlier turn's staged op as a later
   turn's "final-state" failure. Fixes the turn-3 artifact; model-independent.

Lower priority / optional:
3. Raise the per-call timeout to ~90s and/or split per-lane (tight spoken, looser
   edit); or add OpenRouter `provider: {sort: "latency"}` routing. Largely moot
   if the model swap lands.
4. Prompt fix for the `addNote`/`createNextAction` ambiguity on
   `complete-then-new-action-followup` — a real but secondary accuracy gain that
   helps all models.

**Engine needs no change** — turn timeout is already atomic. The whole concern is
config (model), harness fidelity, and an optional timeout tweak.

## Status

- **DONE (`2adc593`): model swap + timeout.** Hosted profile switched
  `gemma-4-31b-it → z-ai/glm-5.2` (spoken + edit), `timeoutSeconds 45 → 90`
  (hosted profile only), glm-5.2 added to the test catalog fixture. Build green,
  `PithCoreTests` 290/0, `PithBackendTests` 21/0. Open follow-up: confirm
  glm-5.2's real OpenRouter pricing and update the `costPerMillionOutputTokens`
  placeholder.
- **DONE (`b0451d5`): `FullSessionDryRun` resilience.** A mid-session provider
  timeout no longer aborts the dry-run: the loop recovers only recoverable
  provider errors (rethrows everything else), records a recovery turn, tags the
  `TurnResult` with `providerErrorClass`, and continues — provider errors stay
  attributed (`providerErrorCount`), not scored as content misses. Test
  `testProviderTimeoutRecoveryRecordsTurnAndContinuesDryRun` reproduces the U10
  turn-2 timeout and asserts turn 3 still runs. `PithBackendTests` 23/0,
  offline gate PASS. (Original spec retained below for reference.)

  Original spec:
  1. In the turn loop (`FullSessionDryRun.swift:103-104`), wrap
     `backend.submitText` in `do/catch`. Catch **only** provider errors
     (`ProviderTimeoutError` / `ProviderCallTraceError` with
     `errorClass == "providerTimeout"`); rethrow anything else.
  2. On a provider error: call `backend.recordRecoveryTurn(...)` to mirror
     real-app recovery, record the turn as a **provider-error** turn, and
     `continue` so later turns still run.
  3. Preserve sentinel accounting: a mid-session provider error must still
     surface as `errors >= 1` / `providerTimeout` in the report, and must **not**
     be scored as a content/recall miss. This likely needs a provider-error
     marker on `TurnResult` (or a parallel error list) — that's why it's a
     careful change, not an inline patch.
  4. Add a test: a fake brain that throws a provider timeout on turn 2, asserting
     (a) turn 3 still executes, (b) the run is attributed a provider error,
     (c) turn-1's staged op is not mislabeled as turn-3's final-state failure.
  5. Verify `PithBackendTests` + the offline gate stay green.

## Validation after both land

Re-run the hosted acceptance **once** (now a principled validation of a
merit-chosen model + a fixed harness, not a model bake-off):
`python3 scripts/run-stage-a-sentinel.py --mode hosted --matrix docs/review-artifacts/2026-06-22-u10-hosted-acceptance-matrix.json` (point the matrix at `z-ai/glm-5.2`).
If it still fails, triage once and report — do not iterate models.

## Hosted re-run results + corrections (2026-06-22, evening)

Two earlier claims in this doc were wrong; corrected here from measurement.

**Correction 1 — glm-5.2 is NOT slow.** Direct calls return in ~1.4–4s (plain,
json-schema, reasoning-exclude); a full hosted run completes in ~36–45s. The
earlier "7-minute run" was a one-off provider/network stall, not model latency.
The 90s timeout bump (still reasonable headroom) stands, but it was not needed
for speed.

**Correction 2 — gemini-2.5-flash does NOT pass stage-a.** The model-quality
investigation claimed it passes `stage-a-project-walk` 3/3; the eval actually
shows it **FAILS 0/3**. The recommendation to prefer gemini was built on that
misread. Full stage-a results (June 20 eval, `deterministicPolicyMode: enabled`,
`strict-medium-reasoning`):

| Model | stage-a-project-walk |
|---|---|
| gemini-2.5-flash | FAIL 0/3 |
| qwen3-coder | FAIL 0/3 |
| kimi-k2.7-code | PASS 3/3 |
| minimax-m3 | PASS 3/3 |
| deepseek-v3.2 | PASS 3/3 |
| deepseek-v4-pro | PASS 3/3 |
| z-ai/glm-5.2 | PASS 3/3 |

**The decisive finding — eval config ≠ production config.** That eval ran with
`deterministicPolicyMode: enabled` + `strict-medium-reasoning`. The U10 hosted
gate runs the production config: `deterministicPolicyMode: disabled` +
(originally) `strict-exclude-reasoning`. Both are adverse:

| | June 20 eval (glm-5.2 PASS) | U10 gate (glm-5.2 FAIL) |
|---|---|---|
| deterministic policy | enabled | **disabled** (production) |
| reasoning policy | strict-medium-reasoning | strict-exclude-reasoning |

Two hosted U10 runs on glm-5.2 under `.disabled`:
- `strict-exclude-reasoning` → 0/3; turn 1 `missingContent` (a reasoning model
  with reasoning stripped returns empty content).
- `strict-medium-reasoning` → 0/3; turn-1 `missingContent` cleared (became a
  clean-but-wrong edit plan) but `missingContent` reappeared on turn 3 — so it's
  **intermittent**, not purely config-driven. Underlying planning still wrong.

**Conclusion.** glm-5.2 passed stage-a 3/3 only with deterministic policy ON;
under production `.disabled` it fails. This is **broader than the confirmation
contract** (which is proven correct): `.disabled` also turns off deterministic
*operation-planning* preflight, and that is what the model now has to do itself —
unreliably, on hard fixtures, plus glm-5.2's intermittent empty-content quirk.

### Open decision for a deliberate session (not a quick fix)
1. **Production policy mode.** Should hosted run fully `.disabled`, or keep
   deterministic operation-planning assistance ON while confirmation stays
   model-owned? `deterministicPolicyMode` governs more than confirmation; the
   rebuild only required confirmation to be model-owned.
2. **Model.** If staying `.disabled`, evaluate the stage-a passers *under
   `.disabled`* (kimi-k2.7-code, deepseek-v3.2/v4-pro) — the rankings so far are
   all `.enabled`. Don't trust `.enabled` scores to predict `.disabled`.
3. **Reasoning policy.** Don't use `strict-exclude-reasoning` on reasoning models
   — it causes empty content. But it's not sufficient on its own.
4. **Fixture.** Decide whether `stage-a-project-walk` (which most models fail) is
   the right single acceptance fixture or an unrepresentative stretch case.
5. **glm-5.2 flakiness.** Intermittent `missingContent` needs a retry/guard
   regardless of model choice.

Current shipping model remains `z-ai/glm-5.2` (committed `2adc593`) — strictly
better than the worst-benchmarked gemma, and the right placeholder until the
above is decided. Not validated under `.disabled` hosted.

## Resolution: helper ON was the decided architecture (the profile was misconfigured)

This was not actually an open question — the intended design is deterministic
operation-PLANNING help ON, confirmation model-owned. The hosted profile was
wrongly set to `.disabled` (everything off). Fixed: `hostedOpenRouter.deterministicPolicyMode = .enabled`.
Confirmation stays model-owned regardless — `submitText` runs
`handlePendingConfirmation` BEFORE the `.enabled` planning branch
(`ReviewEngine.swift:262` vs `:276`), and the confirmation phrase helpers were
deleted in U1 so they cannot return.

Hosted validation with `.enabled` + `strict-medium-reasoning` (glm-5.2):
provider **clean** (0 errors, no `missingContent`), fast (5.6s), and:

| Turn | Expected | Actual | Match |
|---|---|---|---|
| 1 "…mark…done" | `createNextAction, markTaskDone` | `updateTaskTitle, createNextAction, markTaskDone` | +1 spurious `updateTaskTitle` |
| 2 "No, scratch that" | `retract` | `retract` | ✓ |
| 3 "…on hold until spring" | `setProjectStatus, setDeferDate` | `setProjectStatus, setDeferDate` | ✓ |

So the gate is **one spurious op from green.** Remaining work (narrow):

### Spurious `updateTaskTitle` — FIXED (`d74cf48`)

Not a stale fixture and not the preflight. The `operationAttributions` in the
`.enabled` hosted JSON show all three turn-1 ops sourced from `deterministicPolicy`
with reason `projectWalkNextAction` — i.e. the **post-brain** helper
`deterministicProjectWalkNextActionEdits`, not the preflight. Mechanism: glm-5.2
reads the "Call the installed app from Applications" clause as a **rename of the
current task** (`updateTaskTitle`) instead of a new action, so its raw edits were
`[updateTaskTitle, markTaskDone]`. The helper (which owns this compound pattern)
correctly synthesized the `createNextAction` but left the stray rename, yielding
three ops. That extra op shifted every later staged ref by one, which is the entire
reason turns 2 and 3 also failed (ref-count/`absentActiveStagedRefs` mismatches, not
independent model errors).

Fix: when the helper fires it has already decided the non-completion clause is a NEW
action, so a concurrent `updateTaskTitle` on the focus task is a misclassification of
that same clause — drop it (and log `operation.deterministicProjectWalkNextActionDroppedRename`).
Regression test `testProjectWalkCompletionTurnDropsModelTaskRenameMisclassification`
reproduces the exact hosted brain output. PithCoreTests 290 → 291; offline Stage A
sentinel green. Turns 2/3 are expected to realign once turn 1 stages 2 ops — pending a
billed hosted re-run to confirm.

### Production reasoning policy — FIXED (`85b94af`)

glm-5.2 is a reasoning model; the default `strict-exclude-reasoning` edit policy strips
its reasoning and leaves the edit content empty (`missingContent`). The sentinel/matrix
already injected `strict-medium-reasoning`, but the shipped app path (`makeRuntime`) still
defaulted to exclude-reasoning. Added a profile-scoped `editRequestPolicyID` knob (peer to
`timeoutSeconds`/`deterministicPolicyMode`) and pinned `hostedOpenRouter` to
`strict-medium-reasoning`. Precedence: explicit param > `PITH_OPENROUTER_EDIT_POLICY` env >
profile default > `.defaultEdit`. Resolved policy surfaced on `AppBackendRuntime.openRouterEditPolicyID`.

### Decoder dropped valid turns on non-canonical flowSignal — FIXED (`ff79774`)

The first billed hosted re-run (with the helper fix + reasoning policy) still failed turn 1
with `providerErrorClass: invalidJSON`. The response excerpt was complete, well-formed JSON
carrying a valid `markTaskDone`, but `flowSignal` was `"continue"` — not a `FlowSignal` case.
`EditExtractionResult`/`SubmitTurnResult` decoded `flowSignal` eagerly, so the bad advisory
field threw and discarded the whole payload (operations included), zeroing the turn and
cascading. `decodeLenientFlowSignal` now maps absent/null/unknown → nil (edit lane falls back
to the spoken-lane signal; submit lane defaults to `.stay`); operations are preserved. This was
a harness-robustness gap, NOT model tuning — fully offline-reproduced and tested.

## Resolution: hosted gate GREEN (2026-06-22)

With all three fixes landed, the billed hosted Stage A gate passes cleanly against the true
production config — base profile `hosted-openrouter` (`.enabled`), glm-5.2 spoken+edit,
`strict-medium-reasoning`:

| Gate | provider | planner | finalState | flow | voice | semantic |
|---|---|---|---|---|---|---|
| `z-ai/glm-5.2` | pass | pass | pass | pass | pass | pass |

0 failed turns, 0 provider errors, 5 deterministic ops across the 3 turns. Artifact:
`docs/review-artifacts/2026-06-22T19-47-41Z-stage-a-sentinel-hosted.md`.

### Caveat — single trial, non-deterministic model
The gate runs `trials=1`. glm-5.2's raw output varied run-to-run (run A: valid + spurious
`updateTaskTitle`; run B: `invalidJSON` from `flowSignal`; run C: clean). Both observed failure
modes are now closed deterministically, so the variance that remains is whatever the model does
*next*. Before treating the hosted profile as production-trustworthy, consider raising trials /
adopting a pass@k threshold, and the deferred model/exemplar tuning (#2/#3) — now meaningfully
evaluable since the config and harness are correct.
