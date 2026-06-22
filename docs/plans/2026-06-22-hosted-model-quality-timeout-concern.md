---
title: Hosted model-quality + provider-timeout concern
type: tracked-concern
date: 2026-06-22
status: investigating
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

_(filled in by the investigation below)_

## Recommendation

_(filled in)_
