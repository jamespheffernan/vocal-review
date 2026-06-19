---
title: "delta: merge notes for 2026-06-19-001 eval-trust plan"
type: delta
date: 2026-06-19
target: docs/plans/2026-06-19-001-refactor-eval-harness-trust-plan.md
status: for Codex to merge
---

# Delta for `2026-06-19-001` (eval-trust plan)

Reviewed the revised plan against the **actual working tree** (not the prose). Most "already landed" claims verified true. Four corrections below. Apply, don't re-plan. Each cites file:line so it's actionable cold.

Confirmed landed (no change needed): README/manifest smoke relabel; `--deterministic-policy-mode {enabled|disabled}`; per-turn brain-vs-policy attribution; `run-hosted-quality-gate.py` (cache keys, `trials=5`); `run-pre-release-gates.sh`; `SubmitTurnJSONSchema` enum-constrains `op` + `status`.

---

## Δ1 — U3: drop the "still-broken" framing; the bug is already fixed + tested

**Why:** The empty-ASR-then-"yes" confirmation bug U3/R11–R13 is premised on is **fixed and regression-tested in the tree.** `recordRecoveryTurn` ([ReviewEngine.swift:922](../../VocalReviewCore/Engine/ReviewEngine.swift)) never mutates `subStep`/staged ops; `handlePendingConfirmation` runs before the brain and resolves "yes" deterministically; `applyFlow` guards `subStep != .confirming`; and `testEmptyRecoveryPreservesPendingConfirmationForNextYes` ([ReviewEngineTests.swift:1455](../../VocalReviewCoreTests/ReviewEngineTests.swift)) passes with the fake brain set to fail if called on "yes." (Confirmed by James: Codex already fixed this.)

**Change:**
- Decision Brief / Problem Frame / Current State: stop citing this as an open failure. Reframe the "third question" motivation as *general real-session regression coverage*, not *a broken recovery→confirmation transition*.
- **R13** → restate as: "The empty-ASR-then-yes case is already a committed regression test (`ReviewEngineTests.swift:1455`). Keep it; do not re-litigate."
- **U3 priority:** P1 → **P2**. Live-app audit replay is still worth doing as regression breadth, but nothing live is currently broken to justify P1.
- New small note (separate from the fixed bug): the *likely residual* user-visible symptom is that recovery leaves `autoListenSuspendedForRecovery = true` ([ReviewCanvasModel.swift:480](../../VocalReview/UI/ReviewCanvasModel.swift)) — a spoken "yes" into a suspended mic is never captured. Track that as a mic/UX item if the symptom recurs; it is NOT a confirmation-state bug and audit-replay won't catch it (no "yes" reaches `submitText`).

## Δ2 — Harden "held-out" so the offline brain can't know the answers (the real overfitting fix)

**Why:** The 7 held-out fixtures trace to real human-audit transcripts (good), **but `FixtureCoachBrain` has a verbatim branch per held-out utterance**, so the offline smoke scores them 100% by construction. "Held-out" currently means *held out from the few-shot pool*, not *engine-independent*. Examples: `june-12-complete-then-new-action-followup` utterances are hardcoded at [BrainProviderFactory.swift:259,269](../../VocalReviewBackend/Providers/BrainProviderFactory.swift); `june-12-complete-then-ongoing-verification` at :233,243. The `held_out_edit_rule` forbids editing the fixture but not shaping the brain to it.

**Change (add to U4 + the manifest):**
- Extend `held_out_edit_rule` in `corpus-manifest.json`: *"No `FixtureCoachBrain` branch may match a held-out utterance (exact or substring). Held-out answers must be unknown to the offline brain."*
- Add an enforcement **tripwire regression**: offline replay of an off-script / held-out utterance must **FAIL** (assert recall/args ≠ 1.0). Verified the mechanism works today — `"Change the due date on this action to next Friday."` (not pre-wired) → offline emits fallback `createNextAction + markTaskDone`, scores 0/1. Commit a fixture like this as a permanent guard so offline can never be silently re-promoted to a quality signal.
- Reconcile the existing held-out set: either delete the `FixtureCoachBrain` branches that match held-out utterances, or move those fixtures out of `held_out` and replace them with cases the offline brain has never seen.
- Source the *next* held-out cases from app-audits the engine never round-tripped (ties to U3's importer) → genuinely engine-independent ground truth.

## Δ3 — U1: credential parity mostly exists; merge the residual into U2

**Why:** U1's "hosted gate is shell-only, app uses Keychain" premise is **false**. The replay `matrix` command already uses `AppCredentialStore` (env → Keychain fallback) — [VocalReviewReplay.swift:99-102](../../VocalReviewReplay/VocalReviewReplay.swift), [CredentialStore.swift:52-57](../../VocalReviewBackend/Providers/CredentialStore.swift) — the same Keychain the app writes ([AppSettings.swift:369](../../VocalReviewBackend/...)). Only the Python wrapper *precheck* (`run-hosted-quality-gate.py:92`) is shell-gated.

**Change:**
- Drop the "shell-only" framing from U1. The genuine residual is **settings/model-pinning drift** (the gate optimizing a model the installed app doesn't run) — that's already U2's job. **Fold U1's residual into U2** to avoid a near-duplicate unit.
- Keep one small item: let the wrapper precheck accept the Keychain key, not only `OPENROUTER_API_KEY` env.

## Δ4 — Minor: R15 status + don't-over-read-the-metrics

- **R15:** `op` + `status` enum constraints already shipped ([SubmitTurnJSONSchema.swift:79-91](../../VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift)) — mark done. Remaining R15 = **tags** (enum from `session.availableTags`) and **target/destination refs** (still free strings, :83-84, :92-95). Scope U5's schema work to just those.
- **Reporting caveats** (add a line so numbers aren't over-read): held-out + attribution metrics surface only in the `matrix` subcommand (not `all-golden`/plain replay); held-out separation is per-**fixture**, not per-turn; attribution is per-apply-**batch**, so a mixed brain+policy batch collapses to `.deterministicPolicy`.

---

## Sequencing reminder

U0 (commit/audit the harness) is still **first and urgent** — everything verified above is **uncommitted/untracked** (79/80 Swift files). All of Codex's recent work is one stray `xcodegen`/`git checkout` from gone. Commit before applying Δ1–Δ4.
