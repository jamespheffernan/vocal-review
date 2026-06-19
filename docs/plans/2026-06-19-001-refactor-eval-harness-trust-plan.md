---
title: "refactor: Close the remaining Vocal Review eval-trust gaps"
type: refactor
date: 2026-06-19
---

# refactor: Close the remaining Vocal Review eval-trust gaps

## Decision Brief

The original assessment was right: a green `fixture-offline` run cannot prove coach quality. It uses a deterministic fixture brain and should certify only replay plumbing, `ReviewEngine` state transitions, staging, confirmation, retraction, snapshot assertions, and commit-gate flow.

Several corrective pieces now exist in the working tree: `fixture-offline` is labeled as orchestration smoke, the manifest marks held-out fixtures, the replay output reports held-out metrics and deterministic attribution, hosted runs can use multiple trials, the schema constrains operation kinds, `scripts/run-hosted-quality-gate.py` adds caching and a full-corpus hosted gate, and wrapper credential prechecks ask `VocalReviewReplay check-setup` for the app credential contract.

The corpus split is explicit: `fixture-offline all-golden` runs 42 smoke turns, the manifest has 1 hosted-only held-out fixture, and hosted `matrix --all-golden` covers all 43 manifest turns.

Do not rebuild those from scratch. The remaining work is narrower and more important:

1. Make the harness auditable in git.
2. Record hosted model/runtime drift against the installed app. U1 wrapper credential parity is done; U2 owns model/runtime drift.
3. Pick one model policy: gate what ships, or ship what clears the gate.
4. Add live-app audit replay for real-session breadth. Keep the fixed empty-ASR confirmation bug as a regression test; do not treat it as still open.
5. Keep `FixtureCoachBrain` out of quality claims and keep held-out answers unknown to it.
6. Finish the model-contract and scorer work that reduces the job the model has to do.

Full evidence: `docs/2026-06-19-harness-test-suite-assessment.md`.

## Items to review

- [ ] Treat git auditability as the first trust gate, not cleanup (U0).
- [x] Keep U1 wrapper credential prechecks marked implemented; leave model/runtime drift in U2.
- [ ] Pick one shipping model policy: gate what ships, or ship what clears the gate (U2).
- [ ] Add live-app audit replay for broader real-session regression coverage (U3).
- [ ] Retire `FixtureCoachBrain` from quality reporting; keep it only as an orchestration smoke brain (U4).
- [ ] Finish schema and prompt constraints: target/tag enums, non-held-out few-shot examples, one op vocabulary (U5).
- [ ] Move scoring toward intent and stable state invariants, while keeping destructive-operation guards exact (U6).
- [ ] Keep hosted rigor practical: cached full gate for nightly/pre-release, focused matrices during active work (U7).
- [ ] Track corpus health by behavior coverage and close the three named product gaps (U8).

---

## Current State

### Already Landed Or Partially Landed

- `Fixtures/golden-opsets/README.md` now says `fixture-offline` is orchestration smoke, not coach quality.
- `Fixtures/golden-opsets/corpus-manifest.json` marks held-out fixtures and records the held-out edit rule.
- `VocalReviewReplay` exposes held-out metrics, deterministic operation counts, and a `--deterministic-policy-mode` flag.
- `scripts/run-hosted-quality-gate.py` runs full-corpus hosted matrices with cache keys and default `trials = 5`.
- `scripts/run-pre-release-gates.sh` runs offline smoke, then hosted quality.
- Hosted wrapper prechecks accept either shell `OPENROUTER_API_KEY` or the app credential contract from `VocalReviewReplay check-setup`.
- `SubmitTurnJSONSchema.swift` constrains `op` to `OperationKind`.
- `ReviewEngine` gates deterministic preflight behind `deterministicPolicyMode` and attributes deterministic preflight turns.

### Still Untrusted

- The harness and fixtures remain largely untracked, so history cannot yet show whether golden edits and engine edits moved together.
- U1 wrapper credential parity is implemented. The gate can still optimize a model or runtime policy that the installed app does not use; keep that drift in U2.
- The golden corpus still under-tests the live path: real audit/session replay, installed-app settings drift, microphone recovery UX, and real OmniFocus write boundaries.
- `FixtureCoachBrain` still exists as a tempting answer key. It is fine for smoke. It should not appear in any quality leaderboard or know held-out answers.

---

## Problem Frame

The harness must answer three different questions:

| Question | Correct signal | Current direction |
| --- | --- | --- |
| Is the replay/state-machine plumbing intact? | `fixture-offline` smoke over 42 manifest-eligible turns | Keep. Label as smoke. |
| Does the coach choose the right edits? | Hosted full-corpus and held-out replay over all 43 manifest turns against the shipped model/prompt/schema | Make this the quality gate. |
| Does the installed app behave correctly in real use? | App-support audit/session replay plus live smoke checks | Add this. The latest bad chat proved the gap. |

The latest confirmation-state failure now has a committed unit regression: empty ASR recovery preserves `.confirming`, and the next "yes" confirms without a model call. The remaining live-app gap is broader: real sessions can still fail through mic suspension, ASR confidence, audit import, installed settings drift, or UI/runtime paths that clean golden replay does not exercise.

The plan should therefore stop treating eval trust as only a model-bakeoff problem. The trust boundary is now: committed harness, hosted parity with installed settings, shipped-model gate, and replay of real app audits.

---

## Requirements

**Auditability**
- R1. Harness files, fixtures, scripts, and docs are tracked in git.
- R2. Golden `.jsonl` edits and engine behavior edits land in separate commits, or the commit message explains why they must land together.
- R3. Reports record fixture hash, manifest hash, prompt/schema hash, replay binary hash, model, policy, deterministic-policy mode, and credential/runtime source.

**Hosted parity**
- R4. Hosted replay uses `AppCredentialStore`; hosted wrappers accept either shell `OPENROUTER_API_KEY` or the app credential contract, then inject the resolved key through the replay process environment.
- R5. Hosted gate output records installed-app runtime settings when available: runtime profile, spoken model, edit model, policy id, and development-profile flag.
- R6. A run fails or warns loudly when the gated model differs from the installed app's configured model, unless an explicit `--allow-model-drift` flag is supplied.

**Quality gate**
- R7. The quality gate runs hosted full-corpus replay over committed plus held-out fixtures against the shipped model/prompt/schema.
- R8. Held-out expected values are never edited to make a model pass.
- R9. `fixture-offline` never contributes to model-quality rankings or pass/fail claims.
- R10. Hosted scoring uses multiple trials and reports pass@k, median semantic rate, held-out rate, provider-clean trials, final-state-clean trials, and variance/flake signals.

**Live-app replay**
- R11. App-support sessions/audits can be converted into replayable audit cases without hand-bending expected values to engine output.
- R12. Audit replay covers empty ASR recovery, low-confidence turns, pending confirmation, commit gate decisions, and installed settings drift.
- R13. The empty-ASR-then-yes case remains a committed regression test and is not reclassified as open work.

**Model job reduction**
- R14. The edit lane injects held-out-safe worked examples from the non-held-out split.
- R15. Operation kind and status enum constraints are done. Remaining schema work covers dynamic target refs, destination refs, and available tags where provider schema support allows it.
- R16. Prompt, schema, scorer, and `OperationKind` share one operation vocabulary or a tested lossless translation.
- R17. Deterministic slots that the app can own reliably stay app-owned: relative dates, obvious routing, confirmation acceptance/rejection, and flow when it derives from accepted operations.

**Scoring incentives**
- R18. Spoken-content and title checks score intent or rubric semantics. `bannedSpokenPhrases` and destructive-operation guards stay exact.
- R19. Final-state assertions prefer user-visible invariants and stable semantic refs over brittle internal counts.
- R20. Flow is emitted by the model or derived from accepted operations, not inferred only from keyword heuristics.

**Corpus health**
- R21. Reports track behavior coverage, not only turn count.
- R22. Duplicate-utterance fixtures are flagged and do not count as new behavior coverage.
- R23. Reference-to-Obsidian routing, two-minute momentum checks, and recurring-action freshness either have fixtures or dated owner/gap entries.

---

## Key Technical Decisions

- KTD1. Do not build a smarter fake `FixtureCoachBrain`. Keep it as a deterministic smoke brain and remove it from quality reporting.
- KTD2. Treat the hosted held-out gate as the model-quality signal. Held-out fixtures must not be hardcoded into `FixtureCoachBrain`.
- KTD3. Treat live app audit replay as regression breadth, not as proof that the fixed empty-ASR confirmation bug is still broken.
- KTD4. Credential parity is implemented for wrapper prechecks. `VocalReviewReplay check-setup` owns the credential contract, and U2 now owns model and runtime drift.
- KTD5. The shipping model policy must be explicit: either the app default follows the gated winner, or the gate only tests models eligible to ship.
- KTD6. Use cached/nightly full gates. During active harness work, run focused matrices against the behavior under change.
- KTD7. Preserve exact unsafe-write guards. Loosen only the places where exact strings reward memorization instead of correctness.

---

## Relationship To 2026-06-18-002

`2026-06-18-002` built the instrument: named gates, final-state assertions, provider traces, policy extraction, and corpus metadata. This plan now closes the trust gaps around that instrument.

Do not redo `002`. Extend what landed:

- Extend provider/runtime traces so hosted gates prove installed-app parity.
- Extend corpus metadata so behavior coverage and held-out source rules drive reports.
- Extend deterministic attribution so offline smoke cannot be mistaken for model quality.
- Extend final-state and recovery fixtures so live audit failures join the regression suite.

---

## Implementation Units

Each unit lists goal, likely files, outcome, and proof. File lists are starting points; Codex confirms exact paths before editing.

### U0. Commit And Audit The Harness Baseline

- **Goal:** Make the eval system reviewable before more tuning.
- **Requirements:** R1, R2, R3.
- **Files:** repo git state, `Fixtures/golden-opsets/`, `Fixtures/session-fixtures/`, `scripts/`, `docs/coach/eval-local/`, `docs/review-artifacts/`, `docs/plans/2026-06-19-001-refactor-eval-harness-trust-plan.md`, a harness README or contributing note.
- **Outcome:** Harness source, fixtures, runners, and plan docs are tracked. Commit hygiene rule is documented. Generated artifacts are either tracked intentionally or ignored intentionally.
- **Proof:** `git ls-files` includes the harness inputs. `git status --short` no longer hides key harness code as untracked. The docs state the golden-edit/engine-edit split rule.

### U1. Implemented: Remove Shell-Only Hosted Wrapper Prechecks

- **Goal:** Stop wrapper scripts from blocking hosted replay when the app Keychain credential exists.
- **Requirements:** R3, R4, R5, R6.
- **Files:** `VocalReviewReplay/VocalReviewReplay.swift`, `scripts/run-hosted-quality-gate.py`, `scripts/run-pre-release-gates.sh`, credential docs.
- **Outcome:** Implemented. Hosted wrapper prechecks call `VocalReviewReplay check-setup`, which reports the Swift-owned credential contract. The wrapper validates that Keychain item and injects the key through `OPENROUTER_API_KEY`, so hosted replay still uses `AppCredentialStore`. Runtime and model drift stay in U2.
- **Proof:** Hosted gate setup reaches the replay binary without `OPENROUTER_API_KEY` when the app credential exists. The wrapper records credential source in gate metadata.

### U2. Reconcile The Shipping Model With The Gate

- **Goal:** Ensure eval work changes what users get.
- **Requirements:** R5, R6, R7.
- **Files:** `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, runtime profile defaults, settings UI/defaults if present, `docs/coach/eval-local/README.md`, hosted matrix config.
- **Outcome:** One model policy exists. Either the shipping default equals the gated winner, or the gate config tests only candidates that the product may ship. Installed-app saved settings are reported when they differ from repo defaults. This unit owns runtime/model drift; do not move the implemented U1 credential precheck back here.
- **Proof:** Report line shows `gatedModel == shippingDefault` or records a clear exception. Installed preferences no longer silently pin old models during local validation.

### U3. Add Live-App Audit Replay

- **Goal:** Catch failures that happen in the installed app but not in clean golden replay.
- **Requirements:** R11, R12, R13.
- **Files:** new audit replay importer under `scripts/` or `VocalReviewCore/Eval/`, `VocalReviewCoreTests/ReviewEngineTests.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, fixtures derived from `~/Library/Application Support/Vocal Review/Sessions/` and `Audits/`.
- **Outcome:** The harness can ingest a redacted app-support session/audit and produce a replayable case. It records ASR confidence, recovery turns, substep transitions, pending confirmations, provider attribution, and model calls skipped by deterministic confirmation handling.
- **Proof:** The existing `testEmptyRecoveryPreservesPendingConfirmationForNextYes` remains green. New audit replay work focuses on importing real app sessions and on gaps that the unit test cannot cover, such as mic suspension and installed settings drift.

### U4. Remove `FixtureCoachBrain` From Quality Claims

- **Goal:** Keep useful smoke coverage without pretending it measures model intelligence.
- **Requirements:** R7, R8, R9.
- **Files:** `VocalReviewBackend/Providers/BrainProviderFactory.swift`, `VocalReviewReplay/VocalReviewReplay.swift`, `scripts/run-stage-a-sentinel.py`, `scripts/build-gate-history-report.py`, `Fixtures/golden-opsets/README.md`.
- **Outcome:** `FixtureCoachBrain` remains available for `fixture-offline` smoke. Leaderboards, hosted scorecards, and quality summaries exclude it or label it as smoke-only. Held-out fixtures are not hardcoded into the fixture brain; hosted-only held-out fixtures can be excluded from offline smoke with manifest metadata.
- **Proof:** A generated report cannot rank `fixture-offline` beside hosted models. Stage A smoke still catches a broken staging/confirmation/final-state path. An off-script held-out tripwire fails under fixture-offline instead of scoring 100 percent by construction.

### U5. Finish Coach Input Constraints

- **Goal:** Make lesser models viable by reducing ambiguous generation.
- **Requirements:** R14, R15, R16, R17.
- **Files:** `VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `docs/coach/coach-system-prompt-v4.txt`, `docs/coach/turn-module-*.txt`, `Fixtures/golden-opsets/corpus-manifest.json`, `CONTEXT.md`.
- **Outcome:** The edit lane can inject static held-out-safe examples. Schema constrains available operation kinds, statuses, target refs, and tags where supported. Prompt vocabulary matches `CONTEXT.md` and `OperationKind`.
- **Proof:** Unit test proves selected examples contain zero held-out fixtures. Schema test rejects an unknown operation and unknown status. If provider schema support cannot constrain dynamic target/tag enums, the policy layer rejects out-of-set values and reports them as schema/policy misses.

### U6. Move Scoring Toward Intent And Stable State

- **Goal:** Reward correct behavior instead of memorized strings and brittle ref counts.
- **Requirements:** R18, R19, R20.
- **Files:** `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, affected fixture `.jsonl` files.
- **Outcome:** Required spoken/title checks use intent rubrics or curated paraphrase sets. `bannedSpokenPhrases` remains exact. Snapshot assertions express user-visible state: active staged decisions, pending confirmations, accepted refs, focus movement, and commit-gate readiness.
- **Proof:** A valid paraphrase passes. A false "I saved it" phrase fails. A benign internal ref rename does not fail final state. A wrong target still fails target binding.

### U7. Keep Hosted Rigor Practical

- **Goal:** End the expensive repeat-loop without making normal iteration slow.
- **Requirements:** R3, R7, R10.
- **Files:** `scripts/run-hosted-quality-gate.py`, `VocalReviewReplay/VocalReviewReplay.swift`, `docs/coach/eval-local/README.md`, matrix configs, cache directory policy.
- **Outcome:** Full hosted gate is cached and intended for nightly/pre-release use. Focused matrices are the default during active harness work. A stopping rule defines when to stop model bakeoffs.
- **Proof:** Re-running an unchanged full gate hits cache. Focused matrix command is documented. Stopping rule names threshold, trial count, model eligibility, and tie-breaks.

### U8. Track Behavior Coverage And Close Named Gaps

- **Goal:** Stop measuring progress by turn count alone.
- **Requirements:** R21, R22, R23.
- **Files:** `scripts/build-gate-history-report.py`, `Fixtures/golden-opsets/corpus-manifest.json`, new or updated fixtures, `Fixtures/golden-opsets/README.md`.
- **Outcome:** Reports show distinct behavior coverage and duplicate-utterance flags. The three named gaps have fixtures or dated owner/gap entries: reference-to-Obsidian routing, two-minute momentum checks, recurring-action freshness.
- **Proof:** Gate-history output includes behavior coverage counts. Duplicate utterances do not raise coverage. Each named gap is either covered by a fixture or listed with owner/date/blocker.

---

## Immediate Hardening Order

1. Canonicalize the corpus manifest and fail loudly when fixture paths, held-out flags, smoke eligibility, or counts disagree.
2. Add the replay binary hash to the hosted cache key so cached quality gates cannot outlive the binary they claim to test.
3. Add a held-out contamination guard that runs independently from deterministic policy mode.
4. Add a wrapper setup check that proves the pre-release wrapper can reach the replay binary and credential source before spending hosted-call budget.

---

## Recommended Order

1. **U0**: commit/audit baseline. Without this, every later result is hard to trust.
2. **Immediate hardening**: canonical manifest and fail-loud checks, binary hash cache key, held-out contamination guard decoupled from deterministic policy, then wrapper setup check.
3. **U2**: shipping model and runtime reconciliation. U1 wrapper credential prechecks are already implemented.
4. **U4**: held-out hardening. This prevents offline smoke from becoming a fake quality signal again.
5. **U3**: live-app audit replay. Broaden coverage beyond the already-fixed empty-ASR unit case.
6. **U5**: input constraints and held-out-safe examples. This is the main lever for lesser models.
7. **U6**: scorer intent and stable state.
8. **U7 and U8**: cadence, stopping rule, cache hygiene, and coverage health.

---

## Acceptance Gates

- `xcodebuild test -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS' -only-testing:VocalReviewCoreTests/GoldenReplayTests -only-testing:VocalReviewCoreTests/ReviewEngineTests -only-testing:VocalReviewCoreTests/SubmitTurnSchemaTests -only-testing:VocalReviewBackendTests/InProcessReviewBackendTests` passes.
- `python3 scripts/run-hosted-quality-gate.py --print-cache-key` reports hashes for matrix, manifest, fixtures, prompt, schema, replay binary, model, policy, and deterministic-policy mode.
- Hosted quality wrapper can use the installed app's OpenRouter credential path without `OPENROUTER_API_KEY`.
- Hosted quality report records installed runtime settings and fails or warns on model drift.
- `fixture-offline` output and reports say smoke-only and never rank it beside hosted models.
- Manifest validation fails loudly when the 42-turn smoke set, 1 hosted-only held-out fixture, and 43-turn hosted manifest disagree.
- Held-out contamination checks run even when deterministic policy mode is off.
- Wrapper setup check proves binary and credential reachability before hosted calls.
- The empty-ASR-then-yes unit regression passes and proves no model call occurs for the confirming `yes`.
- Gate-history report includes held-out hosted rate, deterministic attribution, behavior coverage, duplicate flags, and named coverage gaps.
- `git ls-files` includes harness source and fixture inputs; generated artifacts are tracked or ignored by explicit policy.

---

## Open Questions

1. **Shipping model:** which model is allowed to ship now? The gate should target that model unless the product default changes.
2. **Hosted cadence:** nightly, pre-release, or required before harness merges? Recommended: nightly/pre-release full gate, focused matrices during development.
3. **Semantic scorer:** start with curated paraphrase/rubric checks or add an LLM judge? Recommended: curated first for cost and debuggability; add judge only where rubric coverage breaks down.
4. **Few-shot selection:** static curated examples or retrieval? Recommended: static first, from non-held-out fixtures only.
5. **Live-write coverage:** when do we add a guarded OmniFocus disposable-namespace test? Recommended: after audit replay, before claiming end-to-end product readiness.
