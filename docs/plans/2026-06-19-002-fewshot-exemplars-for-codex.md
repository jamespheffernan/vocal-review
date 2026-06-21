---
title: "delta: few-shot exemplars from non-held-out goldens (edit lane)"
type: delta
date: 2026-06-19
implements: "2026-06-19-001 eval-trust plan — U5 / R14 (the few-shot lever)"
status: for Codex to implement
---

# Few-shot exemplars in the edit lane (U5 / R14)

## Why now
Verified current state: **few-shot is not implemented.** No exemplar selector, no held-out-safe selection, no corpus-driven examples anywhere (`grep` for `ExemplarSelector`/`fewShot`/`nonHeldOut`/`exemplar` → nothing). The only examples are **static, hand-written** prose: `OpenRouterCoachBrain.swift:516` (one inline example) and `OpenAIResponsesBrain.swift:199-210` (a small static `[EXAMPLES]` block). The 42 hand-audited goldens are still unused as few-shot — the biggest cheap quality lever.

It was blocked on the held-out split; that now exists (`corpus-manifest.json` `held_out` flags + enforcement test). So it's unblocked.

## Goal
Inject a small, deterministic set of `context → operations` worked examples — drawn **only from non-held-out goldens** — into the **edit lane** of the shipping brain (`OpenRouterCoachBrain`), so weaker/cheaper models emit better-structured operations. Prove zero held-out leakage with a test. Measure the quality delta with the hosted gate.

## Outcome (acceptance)
- The edit-lane prompt for `OpenRouterCoachBrain` contains K worked examples selected from non-held-out fixtures, deterministically.
- A unit test asserts the selected exemplars' source fixtures are **all `held_out == false`** in the manifest (R14 proof). The test fails if any held-out fixture is ever selected.
- An on/off switch (`exemplarCount`, default small; `0` disables) so the hosted gate can A/B few-shot on vs off.
- Hosted held-out semantic rate with exemplars **≥** without (measured via `run-hosted-quality-gate.py`, not assumed).

## Design decisions (recommended defaults — change only with reason)

1. **Static + deterministic, not retrieval.** Both plans settle on static first. Selection must be deterministic given the corpus (stable order), so the edit prompt is reproducible and cache-safe. Dynamic retrieval-by-similarity is a later option, not now.

2. **Source = non-held-out only.** Filter the manifest to `held_out == false` and (recommended) `fixture_offline_smoke == true`. Never pull from a `held_out` fixture. This is the whole point — held-out turns must stay unseen by the model so the held-out gate stays honest.

3. **Diversity over volume; bias to the hard turns.** Pick exemplars covering distinct `behavior_tags`, prioritizing where the gate-history collapses: correction / retraction ("scratch that"), multi-action staging, complete-then-add-followup, confirmation. Cap K small (suggest **4–6**) for token cost.

4. **Render in the edit-lane output shape, with one op vocabulary.** Each exemplar = compact focus/context summary + the user utterance → the **structured operations JSON** the edit model must emit (the `SubmitTurnJSONSchema` shape, `OperationKind` raw values like `createNextAction`/`markTaskDone`). Do **not** render them in the spoken prompt's `set_next_action` vocabulary — exemplars must reinforce the exact output contract the scorer checks (this also closes the op-vocabulary seam from the rung-1 notes). Build each exemplar's expected output from the golden's `expectedOperationAssertions`.

5. **Inject into the edit lane only.** Add a clearly delimited block (e.g. `[WORKED EXAMPLES]`) to the edit-lane prompt (`editPrompt` / `editInstructions`), before the live turn. Leave the spoken lane unchanged for now — few-shot here is about the structured edit decision.

6. **Configurable + disable-able.** `exemplarCount` (default small; `0` = off). This is mandatory: it's how you measure whether few-shot helps (run the hosted gate with it on and off).

7. **Token budget.** Keep each exemplar compact (focus summary + utterance + ops JSON, no full transcript). Note the prompt-size/cost trade-off in the report.

## Implementation sketch (Codex confirms exact paths/types)

- **New selector**, e.g. `CoachExemplarSelector` (likely `VocalReviewCore/Eval` or `VocalReviewIntegrations/LLM`):
  - Input: the corpus manifest + a curated allow-set or behavior-tag priority + `count`.
  - Reads manifest, filters `held_out == false`, loads turns via `GoldenTurnCase.loadJSONL`, returns a deterministic `[Exemplar]` (utterance + focus summary + rendered ops JSON).
  - Renders ops JSON from `expectedOperationAssertions` in the `SubmitTurnJSONSchema`/`OperationKind` shape.
- **Wire into** `OpenRouterCoachBrain` edit call (`editPrompt`/`editInstructions`, ~`:332`/`:500-520`). Replace the lone static example at `:516` with the selected block (or keep one curated anchor + the selected set).
- **Manifest access:** reuse the existing manifest decoder (`GoldenCorpusManifest`, currently used by `VocalReviewReplay`/tests). If it's not in a shared module the integrations layer can import, lift it into Core.
- **Config:** add `exemplarCount` to the brain configuration (env/profile), default small, `0` disables.

## Tests (the proof)
- `testExemplarsAreNeverHeldOut`: build the exemplar set; assert every source fixture id is `held_out == false` in the manifest; assert selecting a held-out id is rejected/empty.
- `testExemplarSelectionIsDeterministic`: same corpus → same exemplars, same order.
- `testExemplarOutputMatchesSchemaVocabulary`: rendered ops use `OperationKind` raw values and parse against `SubmitTurnJSONSchema`.
- `testExemplarCountZeroDisables`: `exemplarCount == 0` → no `[WORKED EXAMPLES]` block.

## Measurement (how we know it worked)
Run `run-hosted-quality-gate.py` twice — `exemplarCount=0` vs default — against the shipped model, compare `medianHeldOutSemanticRate` (and full-corpus semantic). Keep few-shot only if held-out rate is **≥** baseline. Offline can't show this; this is the real acceptance.

## Cache note (ties to the cache-key finding)
Exemplar text becomes part of the edit prompt. Selection is deterministic Swift in the binary, so it's only captured by the hosted cache key if the key hashes the **built replay binary** (the recommended fix in the cache-key review item). Until then, an exemplar change won't invalidate the file-allowlist cache — so land the binary-hash cache fix alongside this, or bust the cache manually when exemplars change.

## Open choices for you
1. **K** — 4, 5, or 6 exemplars? (suggest 5)
2. **Curation** — hand-pick the exemplar fixtures, or auto-select top-K by behavior-tag diversity from non-held-out? (suggest a small hand-picked anchor set first; it's the most controllable)
3. **Which brain** — `OpenRouterCoachBrain` only (shipping default), or also `OpenAIResponsesBrain`? (suggest shipping brain first, measure, then port)
