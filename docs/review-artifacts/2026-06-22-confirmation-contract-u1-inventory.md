---
title: Confirmation Contract U1 Inventory
type: implementation-inventory
date: 2026-06-22
source_plan: docs/plans/2026-06-22-confirmation-contract-rebuild-plan.md
---

# Confirmation Contract U1 Inventory

## Keep

- Keep the `targetKind` discriminator on staged rows and model context. It blocks task/project ref drift without parsing the user utterance.
- Keep `confirmPending` and `declinePending` as typed operations. The current WIP already threads them through operation kind, proposal decoding, prompt text, normalizer pass-through, policy checks, and engine ledger mutation.
- Keep ledger-derived validation for pending refs in `OperationPolicy`. The model-visible context helps the model choose a ref, but policy must reject unknown, staged, retracted, cross-session, or commit-gate refs.
- Keep `OperationNormalizer` as mechanical cleanup only: refs, dates, tag paths, dedupe, operation order, and same-turn project wiring.
- Keep focus pinning while unresolved pending rows exist.
- Keep terminal-operation conflict guards, stale-ref checks, explicit target validation, and commit-gate separation.

## Replace

- Replace rich confirmation interpretation in `ReviewEngine.swift` with model-owned `confirmPending` / `declinePending` output.
- Replace deterministic pending-confirmation replacement branches that emit ordinary `retract` for pending rows. Fixture behavior may exist only behind fixture boundaries and must emit the same typed pending operations as the model path.
- Replace phrase-driven confirmation tests with contract tests that prove routing, typed operations, policy validation, atomicity, and provider-specific schema behavior.
- Replace any proof script behavior that runs hosted model checks before U10. The inner-loop gate must build `PithReplay` and run the offline Stage A sentinel only.

## Remove

- Remove the obsolete confirmation phrase families in `ReviewEngine.swift`, including `replacementInstructionConfirmedRefs`, `scopedConfirmationOperations`, `utteranceTargets*`, `referencesPriorPositiveConfirmation`, `priorPositiveConfirmationTargetsDifferentKind`, `explicitConfirmationRefs`, and their support helpers.
- Remove production reachability for raw-utterance target inference during pending confirmation. The only local pending-confirmation parser may be the exact bare authorization helper.
- Remove tests that expect Swift to infer project-vs-task intent from rich confirmation wording. Those tests should either route to the fake model or assert typed model output behavior.
