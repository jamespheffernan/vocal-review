# Plans index

Convention: files are dated, append-only, and never rewritten after their work lands — they are the decision record. This index says which documents still govern, which record finished work, and which were one-shot agent briefs. When a plan lands or is superseded, update its frontmatter `status:` and move its line here.

## Authoritative — read these first

| Doc | Governs |
|---|---|
| [2026-06-04 architecture plan](2026-06-04-feat-vocal-review-native-rebuild-architecture-plan.md) | System architecture: module boundaries, staged-write safety, commit gate |
| [2026-06-04 UX spec](2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md) | Product UX: canvas, rail, voice flow |
| [2026-06-06 coach behavior spec](2026-06-06-coach-behavior-spec.md) | Coach voice: brevity, immediacy, no superfluous confirmation |
| [2026-06-21 board readback direction](2026-06-21-board-readback-direction.md) | Canvas direction decision: keep canvas + rail, board concept dropped |

## Active

| Doc | State |
|---|---|
| [2026-07-02 repo review + improvement plan](2026-07-02-repo-review-and-improvement-plan.md) | In progress: commits landed, CI added, turn-loop hardening, Phase E prep |
| [2026-07-02 realtime Phase E dogfood checklist](2026-07-02-realtime-phase-e-dogfood-checklist.md) | Blocking gate for the realtime lane — needs a live mic run |
| [2026-06-23 gpt-realtime-2 test version plan](2026-06-23-gpt-realtime-2-pith-test-version-plan.md) | Phases A–D landed (043de79); Phase E open, Phase F not started |

## Parked — decided or specced, not started

| Doc | Why parked |
|---|---|
| [2026-06-21 model-owned intent resolution](2026-06-21-feat-model-owned-intent-resolution-plan.md) | Deterministic planning helpers stay on; model-owned planning not yet reliable (see RuntimeProfile comment) |
| [2026-06-22 native task system](2026-06-22-pith-native-task-system-plan.md) | Future track beyond Stage A MVP |
| [2026-06-17 turfterrace product pages](2026-06-17-001-feat-turfterrace-product-pages-plan.md) / [2026-06-19 launch plan](2026-06-19-pith-plume-fmdeepener-launch-plan.md) | Marketing/launch track, separate from engine work |

## Landed — historical record

- [2026-06-23 newer-Gemini bakeoff](2026-06-23-newer-gemini-model-bakeoff.md) — shipped `gemini-3.1-flash-lite` hosted default (f9eb30f)
- [2026-06-22 first-review findings](2026-06-22-first-review-findings-and-fixes.md) — all fixes landed (d16b0ec…f848336)
- [2026-06-22 confirmation-contract rebuild](2026-06-22-confirmation-contract-rebuild-plan.md) — landed (3188bf8)
- [2026-06-22 hosted model-quality/timeout concern](2026-06-22-hosted-model-quality-timeout-concern.md) — resolved; led to the bakeoff
- [2026-06-22 gpt-realtime-2 plan](2026-06-22-gpt-realtime-2-pith-plan.md) — superseded by the 06-23 test-version plan
- [2026-06-19 eval-harness trust](2026-06-19-001-refactor-eval-harness-trust-plan.md), [2026-06-18 replay harness gates](2026-06-18-002-refactor-replay-harness-gates-plan.md), [2026-06-18 operation planner](2026-06-18-001-refactor-intent-operation-planner-plan.md), [2026-06-13 provider-swappable runtime](2026-06-13-001-refactor-provider-swappable-backend-runtime-plan.md), [2026-06-13 provider evaluation](2026-06-13-003-improve-provider-evaluation-plan.md), [2026-06-13 OmniFocus write paths](2026-06-13-002-research-omnifocus-private-write-paths-plan.md), [2026-06-12 review-feedback rework](2026-06-12-001-fix-review-feedback-rework-plan.md), [2026-06-06 two-call brain](2026-06-06-001-feat-coach-two-call-brain-plan.md), [2026-06-08 inbox build notes](2026-06-08-inbox-processing-build-notes.md) — refactor/eval lineage, all landed

## Agent briefs and handoffs — one-shot, keep for provenance only

[2026-06-04 codex handoff](2026-06-04-codex-handoff.md) · [2026-06-06 coach kickoff](2026-06-06-codex-coach-kickoff.md) · [2026-06-06 UI brief](2026-06-06-codex-ui-implementation-brief.md) · [2026-06-18 subagent goal prompts](2026-06-18-003-vocal-review-harness-subagent-goal-prompts.md) · [2026-06-19 eval-trust delta for codex](2026-06-19-001-eval-trust-plan-delta-for-codex.md) · [2026-06-19 fewshot exemplars for codex](2026-06-19-002-fewshot-exemplars-for-codex.md) · [2026-06-21 UX backend hooks handoff](2026-06-21-ux-backend-hooks-handoff.md) · [2026-06-22 codex fresh-start kickoff](2026-06-22-codex-fresh-start-kickoff.md)
