# Vocal Review — Coach-Brain Eval Harness Assessment

_2026-06-19. Reviews the golden-opset replay harness, the Stage A sentinel gate, and the model bake-off process. Based on a multi-agent read of the harness (6 investigators + adversarial prosecutor/defender) cross-checked against a direct read of the crux files._

## Verdict in one paragraph

Your instinct is correct on both counts, and the evidence is unambiguous. The thing that actually blocks your pipeline — the `fixture-offline` Stage A gate — is a tautology: the "brain" it scores (`FixtureCoachBrain`) is a hand-written answer key keyed on the verbatim golden utterances, returning byte-identical operations, titles, tags, and spoken phrases that the goldens then assert. It cannot fail by construction, so a green offline run proves only that two hand-written constants still agree. Meanwhile the real product (a hosted LLM) is barely gated, the corpus has been partly bent to fit the deterministic stand-in, and the recent cadence is volume-led grinding (84 eval artifacts in one day; corpus doubled in turn-count while distinct behaviors stayed flat; a bake-off re-litigating a model choice that was settled on June 6 — for a model you don't even ship). **But the bones are good** and should not be thrown out: the golden _assertions_ are a genuine hand-authored, human-audited spec; there is no auto-recapture-of-engine-output (the worst failure mode is absent); the scorer is semantic and well-decomposed; and you already wrote a corrective plan (`2026-06-18-002`) that names this failure mode. The fix is a reframe plus a held-out set plus a stopping rule — not a teardown.

---

## 1. What you've actually built (the map)

| Layer | File(s) | What it is |
| --- | --- | --- |
| Ground-truth corpus | `Fixtures/golden-opsets/*.jsonl` (~27 fixtures / 42 turns) | Structured per-turn assertions: `expectedOperations`, `expectedOperationAssertions` (op/target/title/tags/needsConfirmation), `forbiddenOperations`, `expectedFlowSignal`, `required/bannedSpokenPhrases`, `expectedSnapshot`. Hand-authored from human-audit sessions. |
| Scorer | `VocalReviewCore/Eval/GoldenReplay.swift` (~1004 lines) | 8-gate scorer: provider / toolPlan / argumentSlots / targetBinding / policy / finalState / flow / voice. Multiset op matching, normalized strings, role-based targets. |
| Offline "brain" | `VocalReviewBackend/Providers/BrainProviderFactory.swift:97` `FixtureCoachBrain` | **A 27-branch `if utterance == "<verbatim golden line>"` lookup table** returning the golden's expected output. |
| Shipping engine | `VocalReviewCore/Engine/ReviewEngine.swift` (~4270 lines) | Real production state machine (staging, confirmation, retraction, snapshot, commit gate) that wraps a swappable `CoachBrain`. Also contains a large golden-shaped deterministic phrase cascade. |
| Shipping brain | `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift` | The hosted LLM that actually decides operations for users (default `google/gemma-4-31b-it`). |
| Gate orchestrator | `scripts/run-stage-a-sentinel.py` (~624 lines) | Runs offline preflight FIRST, **stops** if it fails, only then runs hosted models. |
| Bake-off | `docs/coach/eval-local/*matrix*.json` (16) + 5 python runners + 8 `models_*.txt` | Model selection sweeps. |
| History report | `scripts/build-gate-history-report.py` (~713 lines) | Chronological trend of matrices — your own thrash detector. |

The critical structural fact: **`ReviewEngine` is shared by both lanes** via the `CoachBrain` protocol. Offline it wraps `FixtureCoachBrain`; in production it wraps the hosted LLM. So the offline gate _does_ legitimately exercise the 4270-line state machine — that part is real. What it does **not** test is whether any real brain chooses the right operations, because offline that decision is hardcoded.

---

## 2. The overfitting thesis — confirmed, and literal

### 2.1 The offline gate grades its own answer key

`FixtureCoachBrain.submitTurn` is a chain of exact-string and substring matches against the golden utterances:

```swift
// BrainProviderFactory.swift
if utterance == "i completed it. i guess the action for today is..." {        // :259
    // returns markTaskDone + reply "...What is the new action for today?"
}
if utterance == "review the plan from the agent and approve it." {            // :269
    // returns createNextAction title "Review the plan from the agent and approve it", tags ["Tools : Computer"]
}
if utterance == "verify the automation is updating every day." {              // :243
    // returns createNextAction title "Verify the automation is updating every day", tags ["Tools : Computer"]
}
```

The matching goldens assert those exact titles and the exact required spoken substrings. The scorer then computes `normalized(actual.summary) == normalized(title)` ([GoldenReplay.swift:517](VocalReviewCore/Eval/GoldenReplay.swift)) — comparing two constants written to match each other. Quantified: **11 of 27 branches use exact `==` equality on verbatim golden lines; the rest are `contains()` substrings lifted from golden utterances.** Several even hardcode redacted corpus-specific titles (`"Redacted gift plan"`, `"Search Contacts for the redacted number"`) and a reverse-engineered epoch (`1_802_563_200` for "on hold until spring"). There is zero parsing of meaning; the brain cannot answer any utterance it was not pre-wired for.

### 2.2 Ground truth was bent to the stand-in

Your own README says so:

- "uses the root `Waiting` tag because the offline `stage-a` session fixture exposes that tag, not the `Waiting on : Reply` subtype from the source transcript." (`README.md:21`)
- "Some source requests remain outside the current fixture-brain envelope and are tracked in the source notes instead of forced into false ground truth." (`README.md:46`)
- "Direct single-item `Drop it`: the current offline brain stages `markTaskDone`; the committed case models the confirmation path from a pending drop." (`README.md:56`)
- P0 source-notes: fixtures registered "after adding ... deterministic support for replacing a pending confirmation" (`2026-06-18-p0-...-source-notes.md:21`) — engine code added to make fixtures pass.

That is spec-follows-implementation. You are honest about it (a real mitigant), but it means the corpus cannot fail the offline brain by design.

### 2.3 It's the *hard* gate, and it's tiny

`run-stage-a-sentinel.py:71-81` makes the offline preflight blocking — the pipeline stops and never reaches a hosted model if it fails. The default fixture is a single **3-turn** file (`stage-a-project-walk.jsonl`), with every threshold pinned at the maximum (recall/precision/argument/target all `1.0`). "passed 3/3, recall 1.00" against an answer key is reported as a pass while certifying nothing about the product.

### 2.4 The tautology leaks into production

The golden-shaped deterministic cascade is **not** offline-only. In `ReviewEngine.submitText`, `deterministicProjectWalkPreflightOutput(...)` runs at line ~187 **before** `makeCoachDecision(...)` at ~190, with no profile/`#if DEBUG` guard. So for exactly the utterances the test measures, hand-coded string matchers (`"we can complete this"`, `"delete them all"`, `"make it due today"`) can preempt the hosted LLM in production. Even a "hosted" pass is therefore confounded with the deterministic layer, and you can't currently tell which one answered.

### 2.5 The overfitting is empirically measured — by your own report

The gate-history report shows the identical 9-model shortlist:

| Corpus turns | Semantic | Planner failures |
| --- | --- | --- |
| 13 | pass (117/117) | 0 |
| 26 | fail (225/234) | ~8 |
| 36 | fail (236/324) | ~38 |
| 39 | fail (228/351) | ~43 |

A model that looks perfect at 13 turns fails ~35% the moment held-out turns appear. That is the textbook train-set-vs-held-out gap — overfitting, quantified.

---

## 3. The grinding thesis — confirmed

- **84 review artifacts in a single day (2026-06-18)**, dominated by re-running one frozen 13-turn matrix after each micro-tweak (`post-policy` → `post-preflight` → `post-completion-preflight` → `post-waiting-hold-target-preflight`). Gate-history deltas oscillate `+0.154 / −0.154` — a tighten/loosen/re-tighten signature, not monotone improvement.
- **Volume-led, not capability-led.** Corpus grew 13 → 26 → 36 → 37 → 39 → 42 turns, but exercises only **13 distinct operation kinds**, 19 distinct op-combos, with **6 verbatim-duplicate utterances** (e.g. "Put this on the Someday Maybe list." appears in 4 fixtures). Each expansion _added_ failures (+47 planner, +39 final-state at the 36-turn step) — surface area outran capability.
- **Bake-off re-litigates a closed question.** A polished design doc declared a winner on June 6 ("Only Sonnet and Gemma 4 run clean end to end"), yet 16 matrices kept running — several literal re-runs (`compat` → `compat-repeat`, `current-contenders` → `repeat-stage-a-current-contenders`, a single-model `oracle`).
- **Eval and product have diverged.** Every June-18 matrix optimizes `gemini-2.5-flash` / `deepseek` / `gpt-5.5`, but the shipping brain hard-defaults to `google/gemma-4-31b-it` (`OpenRouterCoachBrain.swift:19`). A clean "winner" wouldn't change what users get.
- **No statistical rigor.** Broad matrices and the sentinel run `trials = 1`. A single hosted-API flake flips a verdict and triggers another "repeat" round — the grinding loop. (Curated shortlists do use `trials=3`, so the awareness exists.)
- **No caching.** Every round re-hits OpenRouter live (all-golden rows take 1–5 min each); cross-round comparison is reconstructed after the fact.
- **Unauditable cadence.** The entire harness is untracked in git, so you can't even see whether golden `.jsonl` edits and `ReviewEngine.swift` edits land in the same commit (the classic test-and-impl-together smell).

---

## 4. What's genuinely good (don't throw this out)

- **No auto-recapture.** There is no `--record`/`--capture`/write-golden mode anywhere. Goldens must be hand-edited from human-audited sessions (`3AC42567` reached stage `close`, applied 37 decisions, has human feedback). The single most dangerous tautology — snapshotting actuals as expecteds — is **absent**. The golden _assertions_ are a real spec.
- **The scorer is well-engineered.** Multiset/count-aware op matching, order-insensitive by default, normalized title/tag comparison, role-based targets (`currentTask`/`S1`), eight attributable gate boundaries with correct `notEligible` cascading. This is good harness engineering wrapped around a weak gate.
- **The safety net is real and tautology-independent.** `forbiddenOperations` (40/42 turns) and `bannedSpokenPhrases` (42/42) catch destructive ops and false "I saved it" claims — exactly the high-stakes property for a tool that mutates a real OmniFocus database. Keep these substring-shaped.
- **Some engine pieces genuinely generalize.** `RelativeDateResolver` (real calendar math), the GitHub repo matcher (token-overlap + acronym scoring), and ~76% of the engine's 227 phrase literals are broad synonyms, not golden-verbatim.
- **You already diagnosed it.** `docs/plans/2026-06-18-002-refactor-replay-harness-gates-plan.md` states "A deterministic policy repair should not be treated as model intelligence" and sequences "Add final-state assertions before broadening the corpus again." This is a maturing harness, not a stuck one.

---

## 5. The reframe (the core idea)

You are conflating two questions and the green light comes from the wrong one:

| Question | Right test | Status today |
| --- | --- | --- |
| **Is the orchestration plumbing intact?** (staging, confirmation, retraction, snapshot, commit gate) | Deterministic offline replay of `ReviewEngine` | ✅ This is what `fixture-offline` actually tests — keep it, but **call it a plumbing smoke test**, not a quality gate. |
| **Does the coach decide correctly?** | Hosted LLM (the shipped model + prompt + schema) over a **frozen held-out** corpus | ❌ Barely gated: opt-in, 3-turn default, scored against goldens bent to the stand-in, on a model you don't ship. |

Everything below follows from separating these.

---

## 6. Recommendations (priority order)

### P0 — Stop the tautology from being the gate
1. **Demote `fixture-offline` to a labeled plumbing/smoke test.** Keep it (it really does protect the 4270-line state machine), but stop reporting its `1.00` metrics as product progress. Make the gate output say so in words.
2. **Make a hosted full-corpus run the real gate** (required nightly, or pre-release): `run-stage-a-sentinel.py --mode hosted` over all 42 turns, against the **actually-shipped** model/prompt/schema, with thresholds. Block releases on _its_ planner/voice/finalState gates.
3. **Reconcile the bake-off with what ships.** Either change `OpenRouterCoachBrain`'s default to the bake-off winner, or stop spending hosted-call budget on models you won't ship. Today they're disconnected.

### P1 — Make the test able to fail (break the overfit)
4. **Freeze a held-out corpus** the engine/brain was never tuned against, and **never edit it to make a model pass.** Track hosted pass-rate on it as the one non-gameable progress metric. The 13→39 collapse already proves the current corpus is train-shaped.
5. **Replace `FixtureCoachBrain`'s lookup with a few general rules — or delete it** and gate only hosted. Litmus test: add a held-out golden whose utterance is not in its switch and confirm the offline run **fails**. If it can't fail, it tests nothing.
6. **Author goldens from the human-audit transcripts independently of the engine.** Let the offline brain fail cases it can't produce. Stop bending ground truth to the fixture envelope (the Waiting-tag / drop compromises).
7. **Gate the production deterministic preflight behind a flag** so eval can run model-only vs model+deterministic, and so the shipped LLM isn't silently preempted by golden-shaped string matchers for exactly the tested utterances. Add a per-turn "deterministic-attribution" field to the report (did this op come from a policy branch or the brain?).

### P1 — Fix the scorer's overfitting incentives
8. **Replace exact-substring `requiredSpokenPhrases` and exact-title equality with semantic/intent assertions** (LLM-judge or a small paraphrase rubric). Reward "asked for the first action," not "emitted the magic string." **Keep `bannedSpokenPhrases`** (unsafe-write guard) as-is.
9. **Stop pinning exact `staged_operation_count` and literal `S1/S2/S3` refs on every turn.** Assert user-visible invariants via stable semantic refs, so benign refactors don't read as regressions.
10. **Add statistical rigor:** `trials ≥ 5`, gate on pass@k or median-with-variance, not single-shot all-pass. Surface per-gate flake rates.

### P2 — Fix the process
11. **Write a stopping rule before the next bake-off round** — e.g. "ship the cheapest model clearing ≥X% semantic on the FULL frozen corpus at `trials ≥ k`." Stop running matrices once it's met. The absence of a written stopping rule is what turns evaluation into grinding.
12. **Measure corpus health by distinct behavior tuples, not turn count.** Add a coverage metric to `build-gate-history-report.py` over `(op-combo, flow-signal, confirmation-state)`; refuse to count a duplicate-utterance fixture as progress (6 exist today). Cover the named-but-untested `CONTEXT.md` behaviors: reference→Obsidian routing, the two-minute momentum check, recurring-action freshness.
13. **Cache matrix rows** by `(model, policy, fixture-hash, prompt-hash)` so "repeat" rounds diff against stored results instead of re-billing live noise. **Consolidate** the 4 near-duplicate python runners + 8 `models_*.txt` into one parameterized harness (or delete in favor of the Swift `matrix` harness the gate actually uses).
14. **Commit the harness to git**, and land golden edits and engine edits in **separate commits** so test-and-impl-moving-together becomes visible.

### P2 — Close the real-path gaps
15. **`flowSignal` is computed by a keyword heuristic on _both_ paths** (`OpenRouterCoachBrain.swift:367-379`), so that golden assertion tests hand-coded logic, not the model. Have the model emit flow (or derive it from staged ops), then keep the assertion.
16. **No coverage of the spoken/live path:** ASR is bypassed (`asrConfidence` forced to `1.0`), TTS/latency untested, OmniFocus writes stubbed (`Preview` applier). Add a `transcription-noise` fixture family (realistic ASR errors, `asrConfidence < 1.0`) and a guarded live-write integration test against a disposable OmniFocus namespace (the `run-omni-operation-suite.sh --live` path already exists).

---

## 7. The one-sentence answer to each of your worries

- **"Grinding without progress"** — Yes, measurably: 84 same-day re-run artifacts, a corpus that doubled while distinct behaviors stayed flat (6 duplicate utterances, 13 op-kinds), single-shot flake-driven "repeat" rounds, and a bake-off optimizing a model you don't ship. Most of the recent motion is green-bar maintenance, not capability.
- **"Overfitting deterministic solutions that game the test"** — Yes, literally: the offline gate's brain is an answer key keyed on the exact golden utterances, the corpus was partly bent to its envelope, and the same golden-shaped cascade ships into production preempting the LLM. The gate that blocks your pipeline cannot fail by construction.

The good news is the asset worth keeping — a hand-authored, human-audited, semantically-scored spec with a real safety net — is intact. Move the gating weight to the hosted lane, freeze a held-out set, write a stopping rule, and the same corpus becomes a real measure of progress instead of a mirror.
