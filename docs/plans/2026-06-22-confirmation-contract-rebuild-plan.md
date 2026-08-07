---
title: Pith Confirmation Contract Rebuild Plan
type: refactor
date: 2026-06-22
origin: docs/review-artifacts/2026-06-22-pith-plain-english-app-flow.md
---

# Pith Confirmation Contract Rebuild Plan

## Purpose

Restore the product contract from `docs/review-artifacts/2026-06-22-pith-plain-english-app-flow.md`, especially steps 8-15.

The current direction is wrong when Swift interprets rich user language through phrase exceptions. Swift may authorize a narrow gate. The model owns meaning. The normalizer tidies model output. The policy validates safety. The engine stages exact rows and writes nothing until commit.

## What Went Wrong

The recent patch loop mixed two concerns:

- Authorization: bare approval or decline of an already pending destructive operation.
- Interpretation: deciding whether a rich utterance means confirm, replace, retract, drop a project, drop a task, move something to Someday, or do several things.

Only the first belongs in the engine fast path. The second belongs in the model path.

This created brittle code. Each new phrase test fixed one transcript shape and exposed another because the engine had started to infer intent from raw words.

## Target Contract

The rebuilt flow should follow these rules.

1. `handlePendingConfirmation` handles only bare authorization.
   It accepts one closed grammar after mechanical cleanup: lowercasing, trimming whitespace, collapsing spaces, and stripping terminal punctuation.

   Approvals: `yes`, `yep`, `yeah`, `yup`, `ok`, `okay`, `confirm`, `confirmed`, `approve`, `approved`, `do it`, `go ahead`.

   Declines: `no`, `nope`, `nah`, `cancel`, `decline`, `scratch that`.

   Bare means the normalized utterance is exactly in the documented authorization grammar. It must not use substring matching. It must not contain a target, conjunction, replacement instruction, destructive verb, focus ref, staged ref, or extra content.

   Examples that are not bare: `yes please`, `yes to the project`, `confirm the action`, `yesterday`, `do it tomorrow`, `scratch that and add a waiting-for`.

   Bare authorization is valid only when exactly one pending row exists. If multiple pending rows exist, the bare path should return `nil` and route the turn to the model so the model can emit explicit staged refs.

2. Rich turns always go to the model.
   Examples: `yes, but reschedule it`, `drop this project instead`, `do not keep this action`, `scratch that and add a waiting-for`, and any target-bearing repeat command. A turn that contains a bare token plus any extra word is rich.

3. The model expresses pending-confirmation intent through schema, not prose.
   Add exactly two model operations: `confirmPending` and `declinePending`. Do not use prose claims, boolean confirmation fields, overloaded `retract`, or an "equivalent" operation shape for pending-confirmation decisions.

   These operations target staged refs like `S12`, not focus-local refs like `P1` or `T1`.

4. The policy validates pending-confirmation operations.
   A confirm or decline operation is legal only when every target ref exists, is pending confirmation, belongs to the active review session, and is being handled outside the commit gate.

   The session ledger is the authority. Model-visible context helps the model choose refs, but validation must check `session.stagedOperations` or a ledger-derived pending snapshot, not trust fields echoed back by the model.

5. The engine applies pending-confirmation operations as ledger changes.
   Confirm changes pending rows to staged. Decline changes pending rows to retracted. Neither writes externally.

   These operations mutate existing staged rows. They do not create new visible staged rows.

6. Focus movement obeys pending state.
   The engine must not advance away from a focus while unresolved pending rows can still be interpreted through focus-local refs. If future behavior allows advance, pending rows must carry stable staged refs, source focus identity, target external IDs, row state, and enough display data to remain unambiguous.

7. The normalizer never decides intent from the utterance.
   It may resolve dates, IDs, tag paths, same-turn project wiring, and safe current-focus defaults. It must not inspect user text to infer project-vs-task meaning.

8. The deterministic policy mode cannot become the real review interpreter.
   Real hosted profiles should stay model-owned. Fixture or offline paths may use deterministic proposals, but they must emit the same typed operations the model would emit and pass through the same policy. If fixture mode maps an utterance to `confirmPending`, that exception belongs only in fixture code and must not be reachable from hosted review.

9. Pending-confirmation authorization and final commit authorization are separate gates.
   `confirmPending` and `declinePending` can only resolve pending staged rows during review. They must never request or imply final commit. Final commit approval can only run at the commit gate, and it must not resolve pending rows.

10. A model turn applies atomically.
    Pith must normalize and validate the full proposed operation batch before mutating the session ledger. If the original batch fails validation, the ledger stays unchanged while the repair attempt runs. If the repair attempt fails, Pith asks one clarification and stages or retracts nothing from that failed batch.

11. Schema proof must be provider-specific.
    Dynamic provider schemas should hide `confirmPending` and `declinePending` when no pending rows exist. Flat provider schemas must not be described as enforcing that constraint unless they really do. For flat schemas, prompt context plus policy validation carry the safety guarantee, and tests must say that plainly.

## Requirements

**Boundary and intent**

- R1. The pending-confirmation fast path accepts only exact bare authorization from the documented closed grammar, and only when the session has exactly one pending row.
- R2. Every richer pending-confirmation turn reaches the model before any staged row changes, including turns that contain a bare approval or decline token plus extra words.
- R3. The production path under `deterministicPolicyMode == .disabled` contains no reachable raw-utterance phrase interpreter beyond the exact bare authorization helper.

**Typed operations and safety**

- R4. The model can resolve pending confirmations only with `confirmPending` and `declinePending`, each targeting one staged ref.
- R5. Provider request builders expose pending-confirmation operations as narrowly as the provider can enforce: dynamic schemas hide them when no pending rows exist, while flat schemas rely on prompt context plus policy validation.
- R6. Policy validates pending refs against the session ledger, not model-visible context.
- R7. The normalizer treats pending-confirmation operations as mechanical ref cleanup only; it does not default targets, wire dates or tags, project staged refs, or inspect the utterance.
- R8. The engine applies pending-confirmation operations by mutating existing staged rows only, with no external writes and no new confirmation-decision rows.
- R12. Model-owned operation batches are atomic: no pending row is promoted, declined, retracted, or newly staged until the whole normalized batch passes policy.
- R13. Pending-confirmation operations and final commit authorization are disjoint; `confirmPending` and `declinePending` are illegal at the commit gate, and commit approval cannot resolve pending rows.

**State, fixture mode, and proof**

- R9. Pending rows carry stable staged refs, row state, target data, and source focus identity; focus stays pinned unless those fields make remaining pending rows unambiguous without current focus-local refs.
- R10. Fixture and offline paths may help tests, but they must emit typed operations through the same normalizer and policy and cannot count as production proof.
- R11. Verification must prove the current hosted or installed review path reaches the commit gate without OmniFocus or Obsidian writes before explicit approval.
- R14. Provider proof names the actual provider shape. Dynamic schema tests must inspect the generated enum for the current context; flat-schema tests must prove prompt/context exposure plus policy rejection, not claim schema exclusion.

## Key Technical Decisions

- KTD1. Keep bare authorization as a closed grammar, not a language parser. This preserves the hard gate from steps 8-15 of the source flow without rebuilding the failed phrase-matching front end.
- KTD2. Use staged refs as the confirmation address space. Focus-local refs can drift as review focus moves; staged refs are stable inside the session ledger.
- KTD3. Treat provider schemas as guidance and policy as enforcement. Some providers can narrow enums and refs; none of that replaces ledger validation.
- KTD4. Keep deterministic fixture behavior behind fixture boundaries. Fixture mappings are useful only when they produce the same typed operations as the model path and run through the same policy.
- KTD5. Make proof sequential and blocking. A hosted or installed run is meaningful only after focused tests, schema checks, replay evidence, and production reachability checks pass.
- KTD6. Validate full batches before ledger mutation. Mixed turns such as `declinePending(S12) + dropTask(T1)` are one transaction at the session-ledger level; a bad replacement cannot partially retract the old pending row.
- KTD7. Treat pending confirmation and final commit as two different authorization domains. Similar English words may appear at both gates, but the legal operations, stage checks, and proof gates must stay separate.

## High-Level Technical Design

```mermaid
flowchart TB
  A["User turn while confirmation is pending"] --> B{"Exact bare authorization?"}
  B -- "yes" --> C{"Exactly one pending staged row?"}
  C -- "yes" --> D["Mutate that row: staged or retracted"]
  C -- "no" --> E["Route to model"]
  B -- "no" --> E
  E --> F["Context includes pending staged refs and row state"]
  F --> G["Model emits typed operations"]
  G --> H["Normalizer performs mechanical cleanup"]
  H --> I["Policy validates against session ledger"]
  I -- "invalid" --> J["One repair attempt, then clarify with no risky staging"]
  I -- "valid batch" --> K["Engine mutates ledger or stages proposed rows atomically"]
  K --> L{"New destructive operation?"}
  L -- "yes" --> M["New pendingConfirmation row"]
  L -- "no" --> N["Visible staged row"]
  D --> O["Commit gate"]
  M --> O
  N --> O
  O --> P["External writes only after explicit commit approval"]
```

## Implementation Plan

Each unit maps back to the requirements above. A unit is not done because a transcript passes; it is done when its requirements have code, tests, and proof.

### U1. Stop the Patch Loop

**Requirements:** R1, R2, R3, R10.

Do not add new phrase exceptions to `ReviewEngine.swift`.

Before touching code again, inventory the current worktree and classify every confirmation-related change as one of:

- Keep: structural safety, validation, stable refs, commit-gate protection.
- Replace: phrase interpretation that should become model-owned schema output.
- Remove: tests or branches that encode raw-utterance intent in Swift.

Output: a short checklist attached to the implementation PR or review packet.

### U2. Prepare the Code for the New Contract

**Requirements:** R1, R2, R3, R7, R9, R10.

Make the code easier to move before adding new behavior. These are enabling changes, not another attempt to pass one transcript.

Adjustments:

- Use a two-phase migration. First add the typed schema, pending context, ledger validation, and tests while existing behavior still compiles. Then cut over the production pending-confirmation path and remove phrase-driven branches. Do not leave a release point where rich confirmation turns route to the model but the model cannot express `confirmPending` or `declinePending`.
- Shrink `ReviewEngine.handlePendingConfirmation` until it only routes bare approval or bare decline.
- Pull phrase-family helpers out of the confirmation path unless they support bare authorization only.
- In the production `.disabled` path, remove the reachability of helper calls such as `replacementInstructionConfirmedRefs`, `replacementInstructionTargetsDifferentKind`, `explicitConfirmationRefs`, `scopedConfirmationOperations`, `utteranceTargets*`, `referencesPriorPositiveConfirmation`, and `priorPositiveConfirmationTargetsDifferentKind`.
- Keep structural safety checks that do not infer user meaning, such as stale-ref protection, explicit target validation, and terminal-operation conflict guards.
- Remove or quarantine deterministic branches that parse destructive intent from raw user text.
- Keep `OperationNormalizer` focused on mechanical cleanup: refs, dates, tag paths, dedupe, operation order, and same-turn project wiring.
- Block stale staged-project reuse across inbox items before adding model-owned pending operations.
- Keep focus pinned while pending confirmations remain until stable staged-ref confirmation is implemented end to end.
- Make every production contract test instantiate `ReviewEngine` with `deterministicPolicyMode == .disabled`. Fixture-mode parity tests are separate; they cannot satisfy the production contract gate.
- Flip `ReviewEngine`'s constructor default to the product default, `deterministicPolicyMode == .disabled`, if that does not create unrelated churn. The default flip is useful, but it is not a substitute for explicit production-mode tests.
- Put the bare authorization grammar behind one small helper. That helper may only call context-free cleanup code and exact set membership. It must not call phrase-family helpers, target detectors, prior-positive detectors, replacement detectors, or scoped confirmation helpers.

The expected result is a smaller engine surface where the next steps can add typed model-owned operations without competing with old phrase logic.

Files likely touched:

- `PithCore/Engine/ReviewEngine.swift`
- `PithCore/Operations/OperationNormalizer.swift`
- `PithCore/Operations/OperationPolicy.swift`
- `PithCoreTests/ReviewEngineTests.swift`
- `PithCoreTests/OperationPolicyTests.swift`
- `PithCoreTests/OperationNormalizerTests.swift`

### U3. Define the Typed Confirmation Schema

**Requirements:** R4, R5, R14.

Add the typed way for the model to refer to pending staged rows.

Operations:

```text
confirmPending(targetRef: String)
declinePending(targetRef: String)
```

Rules:

- `targetRef` must use a staged ref.
- One operation resolves one pending row. This reuses the existing single-`targetRef` proposal machinery.
- `all` semantics, if needed, should be expanded by the model into one operation per concrete staged ref.
- When the provider schema can express it, `targetRef` should be restricted to pending staged refs only, not every known ref.
- When the provider schema can conditionally express operation availability, expose `confirmPending` and `declinePending` only when pending rows exist.
- When a provider path still uses a flat schema, do not overclaim schema enforcement. Put pending staged refs in the context and prompt, and rely on policy as the hard safety gate until that provider can receive a context-derived schema.
- If no pending rows exist, dynamic provider operation enums should exclude these operations. Flat provider paths should have tests proving that policy rejects them and that the prompt gives the model no pending refs to target.
- These operations do not create OmniFocus or Obsidian writes. They only change Pith's staged ledger.

Files likely touched:

- `PithCore/Operations/OperationKind.swift`
- `PithCore/Operations/OperationProposal.swift`
- `PithIntegrations/LLM/SubmitTurnJSONSchema.swift`
- `PithCore/Brain/SubmitTurnResult.swift`
- `PithIntegrations/LLM/OpenRouterCoachBrain.swift`
- `PithIntegrations/LLM/OpenAIResponsesBrain.swift`

### U4. Make Pending Confirmations First-Class Context

**Requirements:** R5, R6, R9.

Add a dedicated pending-confirmation section to the model context instead of forcing the model to infer from generic staged rows.

Each pending item should include:

- Staged ref.
- Row state.
- Operation kind.
- Target kind.
- Target display name.
- Target external ID when available.
- Source focus identity.
- Human-readable summary.

Pending rows should remain visible in this section until resolved, even if future flow rules allow the UI focus to move.

This likely requires extending `LLMStagedContext` or adding a parallel pending-confirmation context type. The policy must be able to distinguish `pendingConfirmation` from already `staged`, `retracted`, or applied rows.

The context is not the source of truth for safety. It is a model input. The engine or policy layer should build a ledger-derived pending snapshot and validate `confirmPending` or `declinePending` against that snapshot.

The model prompt should say: when the user gives a rich turn about a pending item, return typed pending-confirmation operations plus any replacement operations. Do not rely on assistant prose to authorize changes.

Files likely touched:

- `PithCore/Brain/TurnContextEnvelope.swift`
- `PithIntegrations/LLM/OpenRouterCoachBrain.swift`
- `PithIntegrations/LLM/OpenAIResponsesBrain.swift`

### U5. Narrow the Engine Fast Path

**Requirements:** R1, R2, R3.

Rewrite `handlePendingConfirmation` to do one job.

It should:

- Run only when `session.subStep == .confirming`.
- Accept only exact bare approval or exact bare decline from the documented grammar.
- Promote or retract the one exact pending staged ref only when exactly one pending row exists.
- Return `nil` when multiple pending rows exist.
- Return `nil` for every richer utterance so the normal model path handles it.
- Return `nil` for any utterance that needs target resolution, even if it contains an approval or decline token.

It should not:

- Decide project vs task target from user words.
- Interpret destructive verbs.
- Parse replacement intent.
- Handle target-bearing repeat commands.
- Inspect broad phrase families.
- Strip leading conversational fillers to find a later approval token.

Files likely touched:

- `PithCore/Engine/ReviewEngine.swift`

### U6. Move Rich Confirmation Handling Into Model-Owned Operations

**Requirements:** R4, R5, R6, R7, R8, R12, R13.

When the model returns `confirmPending` or `declinePending`, the engine applies those ledger updates through the same validation path as other operations.

For replacement turns, the model can return:

```text
declinePending(S12)
dropTask(T1)
```

or:

```text
declinePending(S12)
moveToSomeday(P1)
```

Because `dropTask` and `moveToSomeday` are destructive, those replacements become new `pendingConfirmation` rows. A single rich turn may decline an old pending row and propose a replacement. It must not also auto-confirm the new destructive replacement.

The policy decides whether those operations are valid. The engine must validate the whole normalized batch before it mutates `session.stagedOperations`. If the model mixes a valid pending decision with an invalid replacement, Pith sends one repair attempt with the original ledger unchanged. If repair fails, Pith asks one clarification and leaves the ledger unchanged by that failed model turn.

Engine semantics:

- `confirmPending` changes one existing row from `pendingConfirmation` to `staged`.
- `declinePending` changes one existing row from `pendingConfirmation` to `retracted`.
- Neither operation creates a new `StagedOperation`.
- Neither operation participates in projected staged-ref creation.
- Both should carry attribution that marks them as confirmation decisions, not external writes.
- Both should return `requiresConfirmation == false`.
- Both should pass through the normalizer unchanged except for canonical ref validation.
- Both are rejected at the commit gate. Commit approval remains its own bare authorization path.
- Neither can substitute for ordinary `retract`; ordinary `retract` remains local undo for already staged rows and must not resolve pending-confirmation rows.

Files likely touched:

- `PithCore/Operations/OperationPolicy.swift`
- `PithCore/Operations/OperationNormalizer.swift`
- `PithCore/Engine/ReviewEngine.swift`

### U7. Fix Stale Ref and Focus Rules Structurally

**Requirements:** R6, R8, R9.

Remove hidden dependence on focus-local refs for pending rows.

Required invariants:

- A pending row always has a session-stable staged ref.
- Pending confirmation operations target staged refs.
- The engine either keeps focus pinned while pending rows remain, or proves that remaining pending rows can be resolved without current focus-local refs.
- `StagedOperation` and model context carry source focus identity for staged project shells.
- The normalizer wires follow-up actions only to a same-turn created project unless a stable staged-project relationship exists for the same inbox item.
- `wireExistingStagedProjectRefs` may reuse a staged project only when that staged project's source focus identity matches the current focus.

This addresses the stale pending-ref and unrelated staged-project bugs found by autoreview without adding more phrase handling.

### U8. Replace Phrase Tests With Contract Tests

**Requirements:** R1, R2, R3, R4, R5, R6, R7, R8, R9, R10, R12, R13, R14.

Keep a few tests for the bare authorization grammar. Everything else should test structured behavior.

Test groups:

- Bare `yes` confirms one unambiguous pending row without a model call.
- Bare `no` retracts one unambiguous pending row without a model call.
- Bare `yes` with multiple pending rows routes to the model instead of confirming all.
- Substring cases such as `yesterday`, `yes, but ...`, `yes to the project`, and `confirm the action` route to the model instead of the bare fast path.
- Mixed utterances during confirmation call the model and do not auto-promote.
- `confirmPending(S1)` promotes only `S1`.
- `declinePending(S1)` retracts only `S1`.
- Replacement model output retracts old pending rows and creates a new pending replacement when the replacement is destructive.
- Invalid pending refs fail policy, trigger one repair, then clarify.
- Multiple pending rows require explicit staged refs.
- Focus does not advance with unresolved pending rows unless stable staged refs make that safe.
- Untargeted follow-up actions do not attach to earlier staged projects from another inbox item.
- `confirmPending` on an already staged or retracted ref fails policy.
- `confirmPending` on a non-existent ref fails policy.
- `confirmPending` on a ref from another session fails policy.
- `confirmPending` at the commit gate fails policy.
- `confirmPending` and `declinePending` cannot set `requestsCommit`, cannot call the commit path, and cannot run when `session.stage == .stageCommitGate`.
- Commit-gate bare approval cannot promote or decline pending rows. If unresolved pending rows exist, commit approval stays blocked or routes back to pending confirmation.
- `confirmPending` passes through the normalizer without target defaulting, date wiring, tag wiring, or staged-ref projection.
- A mixed batch with a valid `declinePending(S1)` and an invalid replacement leaves `S1` pending before repair.
- A failed repair after a mixed pending decision leaves the original pending row unchanged and stages no replacement.
- Production contract tests run with `deterministicPolicyMode == .disabled`.
- Fixture-mode tests prove that fixture output emits the same typed operations, but they do not count as production contract coverage.
- Rich-turn routing tests assert that the model path was called. They should fail if Swift resolves the turn before the model sees it.
- Rich-turn routing tests also snapshot the ledger before the fake model returns. They should fail if Swift mutates pending rows before model validation completes.
- Schema tests cover each provider shape by name: dynamic enum support where available, and flat-schema fallback where prompt/context plus policy validation carry the constraint.

The tests may use natural language as input only to prove routing: bare authorization fast path versus model path. They should not assert that Swift extracts intent from the words.

### U9. Run the Product-Level Proof

**Requirements:** R3, R10, R11.

Verification is sequential. Stop at the first failed layer and fix the structural contract. Do not add phrase exceptions to make a later proof pass.

1. Focused unit tests for confirmation contract and policy.
2. Provider-specific schema tests: conditional enum support where the provider supports it, and flat-schema fallback where prompt context plus policy carry the constraint.
3. Atomicity tests proving failed mixed batches leave pending rows and staged rows unchanged through original validation and failed repair.
4. Commit-gate separation tests proving pending-confirmation operations cannot request commit and commit approval cannot resolve pending rows.
5. Static reachability inspection proving the production `.disabled` pending-confirmation path calls only the exact bare authorization helper before model routing.
6. Existing golden replay tests.
7. Regenerated or inspected golden opsets for the new `confirmPending` and `declinePending` vocabulary.
8. A hosted dry run using the same runtime profile, provider, prompt version, schema version, timeout, and deterministic policy mode as the failed session.
9. An installed-app or replay proof that exercises a real pending-confirmation turn, reaches the commit gate, and records no OmniFocus or Obsidian writes before explicit commit approval.

The proof packet should include:

- Commands run.
- Passed and skipped tests.
- Runtime profile and deterministic policy mode.
- Provider-specific schema or prompt evidence.
- Ledger before/after evidence for failed mixed-batch validation.
- Session or audit artifact paths.
- The static reachability evidence for the production `.disabled` path.
- Any remaining known unrelated failures.

### U10. Only Then Resume the Review

**Requirements:** R11.

Do not claim the weekly review works because one transcript passes.

Acceptance requires:

- No rich utterance intent in Swift fast paths.
- A documented exact bare-authorization grammar, with no substring matching.
- Pending-confirmation behavior expressed through schema and policy.
- Pending-confirmation validation against a ledger-derived source of truth, not model-visible context alone.
- Provider schema limits documented and covered by policy tests, not hidden behind an overclaimed schema guarantee.
- Failed mixed pending-confirmation batches leave the session ledger unchanged through validation and repair.
- Pending-confirmation operations and final commit authorization stay separate in code, tests, and proof artifacts.
- No unresolved pending rows tied to stale focus-local refs.
- No stale staged-project wiring across inbox items.
- A grep or code-inspection gate proving raw-utterance phrase lists are not reachable from the production `.disabled` pending-confirmation path.
- A clean focused test suite.
- One real or hosted proof run that reaches commit gate without external writes before approval.

## Items to review

- [ ] Use explicit `confirmPending` and `declinePending` operations rather than richer engine parsing.
- [ ] Forbid alternative pending-confirmation operation shapes, prose confirmations, boolean flags, or overloaded retractions.
- [ ] Use one typed confirmation operation per staged ref, not an array field.
- [ ] Keep bare authorization local, exact-match only, and documented as a closed grammar.
- [ ] Route bare authorization with multiple pending rows to the model instead of confirming all.
- [ ] Validate pending refs against the session ledger, not model-visible context alone.
- [ ] Treat provider schema constraints as helpful but not sufficient; policy remains the hard gate.
- [ ] Sequence the migration so typed model operations exist before phrase-driven production paths are removed.
- [ ] Treat destructive replacements as new pending rows, not auto-confirmed staged rows.
- [ ] Validate a full mixed operation batch before mutating pending rows or staging replacements.
- [ ] Keep `confirmPending` and `declinePending` illegal at the commit gate and unable to request commit.
- [ ] Test commit approval as a separate authorization path that cannot resolve pending confirmations.
- [ ] Keep focus pinned while pending confirmations remain unless stable staged refs make advance safe.
- [ ] Add row state and source focus identity to pending-confirmation context.
- [ ] Treat the current phrase-exception code as debt to unwind, not as the base for another patch.
- [ ] Require production contract tests under `deterministicPolicyMode == .disabled`; fixture parity is separate.
- [ ] Require provider-specific schema proof rather than one blanket claim about all providers.
- [ ] Require a proof packet before resuming the actual weekly review.
