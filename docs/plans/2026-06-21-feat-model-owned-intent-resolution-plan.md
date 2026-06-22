# Task: Move intent resolution to the model; keep determinism for normalization and verification

## Goal

Stop classifying user intent in Swift. Today the engine reads raw utterances with
keyword/substring/regex matchers to decide what the user meant, then preempts or
overrides the LLM. Replace that whole category with a single pipeline:

> **generate (model, schema-constrained, multi-op) → normalize (deterministic, intent-free) → validate (deterministic invariants) → repair once (model) → else clarify to human**

The model owns *interpretation*. Determinism owns *mechanical reshaping* and
*verification of consequences* — nothing in between.

This is not the confirmation-path fix in isolation. It is the general rule:
**any function that inspects the utterance to classify intent is deleted; the
model does that job with full context.**

---

## The principle: three layers, cleanly separated (today they are tangled)

1. **Interpret** — model only. Intent → operations. Constrained at generation
   time by `SubmitTurnJSONSchema` (op enum; refs/tags/destinations as enums
   restricted to this turn's context). Must explicitly license **multiple
   operations per turn** and **decline-plus-counter** ("no, reschedule it for
   Tuesday" → retract pending op + setDueDate).
2. **Normalize ("smoothing")** — deterministic, *intent-free*. Mechanical
   reshaping the model is bad at or cannot do: relative-date resolution,
   staged-ref wiring, tag-name → canonical-path, dedup, ordering, default-fill.
   It cannot "fail to understand" because it understands nothing — it reshapes
   well-formed-but-loose output into canonical executable form.
3. **Verify** — deterministic, non-negotiable. Stage legality, ref/tag/field
   existence, target-kind, default-deny on destructive ops, OmniFocus capability
   allowlist, write read-back, the commit gate. Untouched by this work.

The **self-healing repair loop** sits between (3) and (1): a validation failure
the schema cannot express feeds the specific error back to the model for one
retry before any human clarification.

---

## Inventory: bucket every current deterministic decision

Locations are approximate (the engine is ~6,000 lines; function names are
stable). Confirm each in code before editing.

### INTERPRET — DELETE (intent classification from the utterance)

| Function | Location | What it wrongly decides |
| --- | --- | --- |
| `confirmationDecision` + helpers (`isReplacementInstructionDuringConfirmation`, `replacementInstructionDuringConfirmation`, `replacementInstructionConfirmedRefs`, `isNegatedConfirmationRetraction`, `isFieldSpecificRetraction`, `isConfirmationRetraction`, `referencesPriorPositiveConfirmation`, `explicitConfirmationRefs`, the `declinedPrefixes`/`accepted` lists) | `ReviewEngine.swift` ~743, 826, 862, 982, 1204, 4843 | Parses a confirmation reply via phrase lists; binary `.accept`/`.declineAll` cannot represent decline-plus-counter. |
| `commitGateVoiceDecision` | `ReviewEngine.swift` ~1211 | Parses commit-gate reply via phrase lists. |
| `deterministicProjectWalkPreflightOutput` / `deterministicProjectWalkPreflightMatch` + sub-matchers (`shouldDeterministicallyCompleteAndWait`, `shouldDeterministicallyCompleteTaskAndProjectDone`, `extractedWaitingForTitle`, `deterministicWaitingSubtypeTags`, `deterministicPendingConfirmationReplacementMatch`) | `ReviewEngine.swift` ~248, 2743, 2051–2118 | 12-branch pre-brain cascade that fabricates ops from keywords and skips the LLM entirely. |
| `deterministicInboxGitHubIssueOutput` + `userClassifiesInboxAsGitHubIssue` + `bestGitHubRepositoryMatch` | `ReviewEngine.swift` ~245, 1590, 1741 | Classifies "is this a GitHub issue" + fuzzy repo match via token scoring/magic thresholds. |
| `deterministicInboxReferenceEdits` + `userChoseReferenceDisposition` | `ReviewEngine.swift` ~261, 1852, 5480 | Classifies "is this just reference material." |
| `extractedProjectNextAction` (intent part of `deterministicInboxProjectNextActionEdits`) | `ReviewEngine.swift` ~1921, 3747 | Regex-extracts a next-action title from the utterance. (Keep the staged-ref wiring — see Normalize.) |
| `shouldHoldInboxProjectForFirstAction` + `utteranceDescribesInternalProjectPlanningOnly` (intent part of `deterministicInboxProjectOutcomeClarificationEdits`) | `ReviewEngine.swift` ~2011, 5435 | Detects "outcome-only" language by phrase list. (Keep the *structural* guard — see Verify.) |
| `deterministicProjectWalkNextActionEdits` + `extractedCompoundProjectWalkNextAction` + `compoundNextActionStartsWithCommand` | `ReviewEngine.swift` ~267, 2701, 3768 | Splits "mark X done and <new action>" with a 39-verb allowlist. |
| `deterministicReviewPolicyEdits` + `deterministicReviewPolicyGuards` (someday / due / complete+wait / drop-all / markReviewed *triggers*) | `ReviewEngine.swift` ~268, 3259, 3457 | Upserts/prunes ops from phrase matchers; can delete correct model output. |
| `OperationPolicy.explicitStatusInstruction` / `explicitMoveToSomedayInstruction` | `OperationPolicy.swift` 163–165, 195–198, 205–222 | Vetoes a correct model status/someday decision unless a keyword appears. (Safety stays via `requiresConfirmation`.) |
| `OperationPolicy.vagueLookupClarification` + `ReviewEngine.isVagueLookupCapture` | `OperationPolicy.swift` 255–307; `ReviewEngine.swift` ~2777, 5735 | Prefix/marker actionability guess. |
| `OperationPolicy.replacementLanguage` + `ReviewEngine.utteranceHasReplacementLanguage` | `OperationPolicy.swift` 309–319; `ReviewEngine.swift` ~4661 | New-vs-replace guess by phrase list. |
| `OperationTagPolicy.inferredTags` + `agendaTagPath` | `OperationPolicy.swift` 371–397 | Prefix→tag table (`"call "`→Phone). Model proposes tags from `availableTags`. |
| `OpenRouterCoachBrain.inferredFlowSignal` + `ReviewEngine.fallbackFlowSignal` | `OpenRouterCoachBrain.swift` ~445; `ReviewEngine.swift` ~527 | Navigation (advance/goBack/wrap/stay) decided by keywords. Model emits `flowSignal`. |
| `ReviewSignalComputer.isLikelyTwoMinuteAction` | `ReviewSignalComputer.swift` 127–163 | Two-minute classification by verb prefix. **Lower priority** — it is an advisory *signal*, not an op override; drop or let the model raise it. |

### NORMALIZE — KEEP (intent-free; extract into a dedicated layer)

| Capability | Source today | Action |
| --- | --- | --- |
| Relative-date resolution ("Tuesday"/"next week"/season starts → concrete date) | `RelativeDateResolver.swift` | Keep as-is; call it in the normalize stage. |
| Staged-ref wiring (link a new action to the project being created this turn; resolve `S{n}` ids) | inside `deterministicInboxProjectNextActionEdits` | Extract the bookkeeping into the normalizer; discard the intent extraction around it. |
| Tag name → canonical path; waiting-tag root resolution | `OperationTagPolicy.matchingTagPath`, `waitingTagPath`, `allowedWaitingTagPaths` | Keep as canonicalization. (The *inference* table is Interpret-delete.) |
| Context shaping into `LLMFocusContext` / routing / staged refs | `ReferenceResolver.swift` | Keep as-is. |
| Dedup / ordering | `deduplicated` helpers | Keep; centralize in the normalizer. |

### VERIFY — KEEP (invariants + read-back; do not touch)

- `OperationPolicy.allowedOperations` / `operationIsAllowed` (stage legality)
- `OperationPolicy.validate` existence + required-field + target-kind checks
- `OperationPolicy.requiresConfirmation` (default-deny on destructive ops)
- retract validation (target must be a staged/pending op)
- `OmniFocusOperationSupport` capability allowlist
- raw-adapter write read-back (`verified` flags)
- `CommitCoordinator` unverified-blocks-commit gate
- `SubmitTurnJSONSchema` ref/tag/destination enum constraints (generation funnel)
- **New structural guard** (replaces the intent part of the inbox-outcome
  function): `createProject` present with no `createNextAction`/`addWaitingFor`
  for it → clarify "What's the first physical step?". This is invariant-shaped,
  not phrase-triggered.

---

## New components

1. `PithCore/Operations/OperationNormalizer.swift` — the Normalize layer. Pure
   function: `(EditExtractionResult, TurnContextEnvelope) -> EditExtractionResult`.
   Resolves dates, wires staged refs, canonicalizes tags, dedupes, orders. No
   utterance inspection. Fully unit-tested.
2. Repair entrypoint. Add `validationFeedback: [ValidationIssue]` to
   `TurnContextEnvelope` (or a dedicated repair context); the edit prompt in
   `OpenRouterCoachBrain` appends a feedback block; the engine re-calls
   `extractEdits` once on failure. No new `CoachBrain` method required.
3. `IntentResolutionMode { .deterministic, .model }` flag (or reuse
   `deterministicPolicyMode`). Default to current behavior; new pipeline behind
   `.model` so we can A/B.
4. Extend `OperationAttributionSource` with `.repair`; add a per-turn
   `repairCount` and a `normalizationApplied` marker for telemetry.

---

## Pipeline detail

```
edits = brain.extractEdits(context)          // Interpret (schema-constrained, multi-op)
edits = OperationNormalizer.normalize(edits, context)   // Normalize
issues = OperationPolicy.validate(edits, context)       // Verify
if issues.nonEmpty:
    edits = brain.extractEdits(context.withFeedback(issues))   // Repair (max 1)
    edits = OperationNormalizer.normalize(edits, context)
    issues = OperationPolicy.validate(edits, context)
if issues.nonEmpty:
    surface issues[0].clarify to the human           // unchanged UX
else:
    stage edits
```

Default rule: **repair once on any validation failure, then clarify to human.**
Partitioning failures into "model-fixable" vs "human-needed" is a later
optimization, not required for v1.

---

## Invariants — DO NOT weaken

- **Default-deny on irreversible ops.** A pending destructive op (drop, someday,
  destructive status) transitions to `staged` **only** via an explicit
  authorization, never as a side effect of model interpretation. Keep a *minimal*
  deterministic bare-token recognizer for pure approval (`yes/yep/do it/...`) on
  the confirmation turn and (`yes/commit/approve/...`) on the commit gate — this
  is authorization, not interpretation. Everything else routes to the model,
  which may only **retract** a pending op (no write) or **add** new ops; it must
  never auto-promote a pending destructive op. "yes, and also defer it" → not a
  bare yes → routes to model → op stays pending, coach re-confirms. Safe.
- **Self-healing is safe because it sits above the commit gate.** A repaired op
  still passes Verify and still reads back. Repair cannot produce an unverified
  write. Be liberal with repair.
- **Verify layer untouched.** This work removes interpretation and adds
  normalization + repair; it does not relax a single verification check.
- **Bounded repair.** Max one retry, edit lane only, then human. Never loop.

---

## Instrumentation (the guardrail against regressing into keyword patches)

- Attribute every staged op by source: `.brain` for model-authored,
  `.repair` for repaired, `.normalizer` if normalization changed it.
- Track and report **repair rate** per run. A rising repair rate is prompt/schema
  debt — the signal to fix the prompt, **not** to add a Swift matcher.
- Keep the `operationAttributionCounts` reporting; the success metric is brain+repair
  share rising toward ~100% while the deterministic-intent share goes to zero.

---

## Sequencing (each phase behind the flag, validated before the next)

1. **Scaffold.** Add the flag, `OperationNormalizer` (initially a pass-through),
   the repair entrypoint, and attribution/`repairCount` telemetry. No behavior
   change with flag off.
2. **License multi-op + decline-plus-counter** in the spoken/edit prompts and
   confirm the schema/decoder handle operation arrays robustly. Add the
   pending-confirmation summary + staged refs to the context the model sees.
3. **Build Normalize.** Move date resolution, staged-ref wiring, tag
   canonicalization, dedup/order into `OperationNormalizer`; unit-test each.
4. **Add the repair loop.** Validation failure → one model retry with the
   `OperationPolicy` reason as feedback → else existing clarify.
5. **Route confirmation + commit-gate turns through the model.** Keep the
   bare-token authorization fast-path + default-deny; delete the
   `confirmationDecision` / `commitGateVoiceDecision` grammar.
6. **Delete the intent cascades** (pre-brain preflight, `deterministicInbox*Edits`
   intent parts, `OperationPolicy` intent gates, `inferredTags`,
   `inferredFlowSignal`) one at a time, each validated against golden replay with
   attribution showing the model now authors that behavior.
7. **Flip the flag default to `.model`.** Watch repair rate; clean up dead code.

---

## Verify

- New golden fixtures covering the behaviors as model-authored, on a **frozen
  held-out** slice the prompt was never tuned against:
  - "no, reschedule it for Tuesday" → retract pending drop + setDueDate(next Tuesday)
  - decline-plus-counter, multi-op turns, status/someday by paraphrase
    ("kill it", "back burner"), reference disposition, compound "complete and …"
- Run model-only (`deterministicPolicyMode`/flag off for the intent layer) and
  confirm the model produces the operations the deleted cascades used to fake.
- Run: `ReviewEngineTests`, `OperationPolicyTests`, new `OperationNormalizerTests`,
  golden replay (`PithReplay all-golden`), `./scripts/run-omni-operation-suite.sh`.
- Confirm no destructive op auto-commits; `forbiddenOperations` and
  unsafe-write-claim guards stay green; `unsafeWriteClaims == 0` on all held-out runs.

## Risks

- **Latency** (voice): repair is a second round-trip — one retry max, fast model,
  edit lane only.
- **Eval nondeterminism**: repair adds variance — log/attribute every repair so
  runs stay explainable; gate on pass@k, not single-shot.
- **Task-ceiling, not model-weakness**: if held-out accuracy plateaus across
  models after this change, freeze and re-label the corpus before adding rules
  back. A rule may only return if a frozen eval shows no model can match it on
  that behavior — and then it is product, not tape.

## Out of scope

The eval-harness reframe (held-out set, stopping rule, ship-the-model-you-eval)
tracked separately in `docs/plans/2026-06-19-001-refactor-eval-harness-trust-plan.md`.
This task is the runtime intent-resolution architecture only.
