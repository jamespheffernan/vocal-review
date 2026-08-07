# Fresh-start kickoff: confirmation-contract rebuild

**Date:** 2026-06-22
**Why this exists:** The previous Codex session (`019eeb58`, ~17 hours, 1,759 tool
calls, 262 failure outputs) stopped converging. It patched symptoms, added ~150+
hardcoded "phrase exceptions," and drifted into running hosted model evals instead
of executing the plan. This document is the clean handoff so a fresh session
succeeds without repeating that.

Do **not** resume the old thread. Start a new session. Its only inputs are this
file, the plan it points to, and the code.

---

## Baseline (already committed — recoverable)

- Working branch: `codex/vocal-review-native-rebuild`
  - `30fe7b0` — Checkpoint: confirmation-contract WIP (compiles; NOT behavior-verified)
  - `4b112b7` — docs: plans + eval artifacts
- Safety/archive branch: `archive/codex-confirmation-wip-2026-06-22` (identical, never delete)
- Last known-green commit before the WIP: `fbd2b9a` (project rename)

The WIP **compiles** (app + test targets) but has **not** been run to behavioral
green. Treat it as a starting point to edit down, not as correct.

### Keep
- The typed `targetKind` discriminator (`StagedOperation.swift`,
  `TurnContextEnvelope.swift`). This is the one real structural fix: it stops a
  project-scoped pending replacement from mis-targeting the focused task (the
  "drop this project" → `dropTask(T1)` bug). The rebuild plan builds on it.
- `OperationNormalizer.swift` — clean (ref-wiring / dedup / sort, no intent logic).

### Remove (this is the actual job — plan units U1/U2)
- The ~150+ hardcoded phrase tables in `ReviewEngine.swift`: drop/park/negation/
  ordinal literal lists, `referencesPriorPositiveConfirmation`,
  `explicitConfirmationRefs`, `scopedConfirmationOperations`, `utteranceTargets*`,
  `replacementInstructionConfirmedRefs`, and the other phrase-matchers the plan
  names. Intent moves to the model via typed `confirmPending` / `declinePending` ops.

### Known reds inherited from the baseline (you did NOT cause these)

- `GoldenReplayTests.testGoldenReplayRunnerAppliesDeterministicSomedayPolicyAndAdvance`
  was **green at `fbd2b9a`** but the WIP regressed it: "Put this on the Someday
  Maybe list." no longer fires the deterministic `moveToSomeday` + `.advance`
  (the new `targetKind`/pending guards in `ReviewEngine.swift` ~2630–2742 now
  suppress it, so the brain's `.stay` passes through → `stay`, no op).
  **DECISION (owner: Jimmy): a confirmable `moveToSomeday` advances in the SAME
  turn.** The review walk does not block on confirmation — the someday move is
  staged as a confirmable op (`needsConfirmation: true`) AND the flow emits
  `.advance` in the same turn. So this test's `.advance` expectation is **correct
  and must be preserved** — the job is to *restore* the same-turn advance, not to
  change the test. Do **not** patch the old phrase-policy code to do it; restore
  the behavior as part of the model-owned someday rework (the model expresses the
  staged-someday + advance, validated by the contract), and re-run this golden
  case to green.
- `ReviewEngineTests` (161 tests) is otherwise **green** as of the U1-groundwork
  checkpoint (a contradictory `flowSignal`/`subStep` assertion in the GitHub-issue
  test was corrected to `.clarify`).

---

## The plan to execute

`docs/plans/2026-06-22-confirmation-contract-rebuild-plan.md`

It is sound, vertically sliced (U1–U10), and already reviewed by `claude -p`.
**The plan is not the problem — execution discipline was.** Follow it in order.

Plain-English contract (what "done" means):
- Bare `yes` / `no` (exact words only, no substrings) authorizes exactly one
  pending destructive row. Nothing else is interpreted by string matching.
  **DECISION (owner: Jimmy, post-U5): the pending-confirmation bare-auth grammar
  is exactly `{yes}` and `{no}` — frozen.** No synonyms ("yep", "ok", "confirm",
  "do it", "go ahead", "nope", "cancel", "scratch that", …). Everything other than
  a normalized `yes`/`no` routes to the model. This applies to
  `barePendingConfirmationDecision` in `ReviewEngine.swift`. The separate commit
  gate (`bareCommitGateVoiceDecision`) is its own path and is **not** changed by
  this decision.
- Anything richer ("yes but reschedule it", "I already said yes") goes to the
  **model**, which expresses intent through typed `confirmPending(S#)` /
  `declinePending(S#)` ops against stable staged refs — never via new phrase lists.
- Declining + proposing a destructive replacement creates a **new** pending row;
  it is never auto-confirmed.
- Pending-confirmation and final-commit are separate gates. Nothing writes to
  OmniFocus/Obsidian until explicit commit.

---

## Hard rules (these are what prevent a repeat)

1. **No new phrase exceptions.** If a fix is "add this wording to a list," it is
   wrong. The set of human phrasings is infinite — that loop never converges. Fix
   the contract instead. (Plan U1 says this explicitly; U10 enforces it.)
2. **Offline proof first, hosted evals last.** The per-edit signal is the
   deterministic offline gate (below). Hosted model sentinels
   (`--mode hosted`, DeepSeek/Gemma) are the *final* acceptance check only —
   never the inner loop. They are slow, flaky, and partly measure model quality,
   not your code. The last session inverted this and never got a clean green.
3. **One slice → prove → commit.** Do U1, run the offline gate, commit. Then U2.
   Each commit is a restore point. Never carry a huge uncommitted diff again.
4. **The goal is the current slice, not "execute the plan."** Reframe each turn as
   "complete U#, prove it, commit it." Do not wander into eval triage, model
   bake-offs, or the native-task-backend design — those are separate efforts.
5. **Stop and ask if a slice won't go green in one repair attempt.** Do not
   patch-bug-patch. One repair try, then one human clarification.
6. **Never resolve a conflict-with-a-recorded-decision by editing a test or
   reversing the decision.** If a clean implementation collides with a decision
   recorded in this doc (e.g. the Someday same-turn-advance decision), that is a
   STOP-and-ask, not a repair. Changing the assertion to match new behavior that
   contradicts a documented decision is the "paper over" anti-pattern. Flag it.
   (U7 did this: it removed the Someday advance path for uniformity and flipped
   the golden test to `.stay`. Jimmy re-affirmed advance-same-turn; the path
   MUST be reinstated and the golden test restored to `.advance` as a forward-fix
   to U7 before U8.)

---

## The deterministic offline gate (fast inner loop)

```bash
# 1. Build the replay harness (xcodegen project; there is no `swift test`)
xcodebuild -project Pith.xcodeproj -scheme PithReplay -configuration Debug build

# 2. Offline, deterministic regression (golden-opsets under Fixtures/golden-opsets/)
REPLAY_BIN="$(ls -t "$HOME"/Library/Developer/Xcode/DerivedData/Pith-*/Build/Products/Debug/PithReplay | head -1)"
python3 scripts/run-stage-a-sentinel.py --mode offline --replay-binary "$REPLAY_BIN"

# 3. Run the FULL test target(s) that cover the files you changed — not just
#    PithCoreTests, and not just focused cases. Map the changed files to targets:
#      PithCore/*          -> PithCoreTests
#      PithIntegrations/*  -> PithTests        (e.g. schema/provider changes)
#      PithBackend/*       -> PithBackendTests
#    Run every target whose files you touched, e.g. a schema change:
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' \
  test -only-testing:PithTests -only-testing:PithCoreTests
```

**Verification rule:** run the *whole* target(s) covering your changed files, not
a focused subset. A focused pass that's green can still hide regressions in the
same target. (U3 touched `PithIntegrations` but was first verified only against
`PithCoreTests` — which it doesn't even touch. Don't repeat that.)

`scripts/run-pre-release-gates.sh` runs steps 1–2. The omni write-contract suite
is `scripts/run-omni-operation-suite.sh`. Run the **hosted** sentinel
(`--mode hosted`) only once, at the very end, as acceptance.

**"Hosted off until U10" defers ONLY the hosted dry run (plan U9 step 8).** It
does NOT excuse U9 step 9 — the *offline* no-external-write commit-gate proof
(R11): a real pending-confirmation turn that reaches the commit gate and invokes
no OmniFocus/Obsidian write before explicit commit approval. That proof is a
replay/unit check (assert the applier/sync layer is not called pre-commit) and
must be done IN U9. Only the hosted-model flavor carries to U10.

---

## Kickoff prompt (paste into the fresh session)

> Execute `docs/plans/2026-06-22-confirmation-contract-rebuild-plan.md`, units U1
> through U10, in order. Read `docs/plans/2026-06-22-codex-fresh-start-kickoff.md`
> first and obey its hard rules. Keep the `targetKind` structural fix; your first
> job (U1/U2) is to delete the ~150+ hardcoded phrase matchers in
> `ReviewEngine.swift` and move intent to model-owned `confirmPending` /
> `declinePending` ops. After each unit: build, run the **offline** Stage A gate
> (`scripts/run-pre-release-gates.sh`) plus that unit's focused unit tests, and
> commit before starting the next unit. Do not add any new phrase exceptions. Do
> not run hosted model evals until U10 acceptance. If a unit won't pass in one
> repair attempt, stop and ask me.
