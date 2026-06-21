# Vocal Review Harness System Map

Generated: 2026-06-18

## Executive Summary

The app should feel conversational. The system should not require command memorization. The narrowing should happen after speech enters the system.

The current harness shows the wrong ownership split. One model path still owns intent, slots, product policy, target choice, flow routing, response style, and provider-format compliance. That makes easy review commands fail as if they were hard reasoning tasks.

The fix is not a command parser. The fix is a conversational front door with deterministic product semantics behind it.

## System Flow

```mermaid
flowchart LR
  A["Natural speech"] --> B["Transcript or replay utterance"]
  B --> C["Provider adapter"]
  C --> D["Fuzzy intent and slots"]
  D --> E["Policy resolver"]
  E --> F["Target resolver"]
  F --> G["State apply"]
  G --> H["Flow router"]
  H --> I["Spoken response"]

  C -. "provider pass" .-> M1["Provider metric"]
  D -. "operation recall, precision, args" .-> M2["Edit-plan metrics"]
  F -. "target accuracy" .-> M3["Target metric"]
  H -. "advance, stay, clarify" .-> M4["Flow metric"]
  I -. "word budget, banned phrases" .-> M5["Voice metric"]
```

## Boundary Ownership

| Stage | Owner | Job | Current metric | Current read |
| --- | --- | --- | --- | --- |
| Natural speech | User plus ASR | Keep input conversational; no command memorization. | Not scored in replay | Missing live ASR variance in this corpus. |
| Provider adapter | Deterministic code | Return parseable content within timeout. | Provider pass rate | Main contenders pass; Gemma, DeepSeek, and GLM fail here. |
| Intent and slots | Model | Infer fuzzy intent, object names, dates, and references. | Operation recall and argument accuracy | Qwen Coder and Codex are strong here. |
| Policy resolver | Deterministic code | Apply product rules such as `move on` means reviewed, Someday advances, and `due today` resolves to today. | Currently mixed into semantic pass | This is the biggest harness gap. |
| Target resolver | Code with model-provided intent | Bind edits to the active task or project safely. | Target accuracy | Mostly good; destructive multi-drop needs exact target checks. |
| State apply | Deterministic code | Commit staged operations and update review state. | Not isolated yet | Needs final-state assertions, not only op-list assertions. |
| Flow router | Deterministic code | Advance, stay, or clarify based on product state. | Currently mixed into semantic pass | Many edit-perfect failures live here. |
| Spoken response | Template or constrained model | Sound natural while staying short and avoiding unsafe write claims. | Voice budget and banned phrases | A correct edit plan can fail because the reply is too long. |

## Current Contender Metrics

| Model | Role tested | Semantic | Provider errors | Op recall | Op precision | Args | Targets | Seconds |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `dev-codex` | whole profile | 8/13 | 0 | 0.92 | 0.92 | 0.90 | 0.92 | 126.2 |
| `openai/gpt-5.5` | hosted edit, Gemini spoken | 7/13 | 0 | 0.88 | 0.85 | 0.88 | 0.81 | 196.9 |
| `google/gemini-2.5-flash` | hosted whole-profile comparison | 6/13 | 0 | 0.87 | 0.88 | 0.88 | 0.87 | 294.0 |
| `qwen/qwen3-coder` | hosted edit, Gemini spoken | 4/13 | 0 | 0.92 | 0.85 | 0.92 | 0.85 | 134.7 |

## Failure Split

| Model | Passed full turn | Right edit plan, failed later | Other failed turns |
| --- | ---: | ---: | ---: |
| `openai/gpt-5.5` | 7 | 2 | 4 |
| `qwen/qwen3-coder` | 4 | 6 | 3 |

This is the main picture. GPT-5.5 is better as a whole-turn hosted profile today. Qwen Coder is more interesting as a planner than its semantic score suggests, because six turns had the right edit plan but failed later.

## What Needs Better Scoring

```mermaid
flowchart TB
  S["Current semantic pass"] --> P["Provider"]
  S --> E["Edit plan"]
  S --> R["Policy resolver"]
  S --> T["Target resolver"]
  S --> F["Flow router"]
  S --> V["Voice response"]

  P --> P1["Timeout, missing content, invalid JSON"]
  E --> E1["Wrong operation or missing slot"]
  R --> R1["Product rule not applied"]
  T --> T1["Wrong task or project"]
  F --> F1["Wrong advance or stay decision"]
  V --> V1["Too long or unsafe claim"]
```

The current semantic score compresses too much. The next harness step should split it into separate gates:

1. Provider gate
2. Intent and slot gate
3. Policy-normalization gate
4. Target-resolution gate
5. Final-state gate
6. Flow gate
7. Voice gate

## Practical Read

The user can still say natural things:

- "move on"
- "yeah, that's done"
- "park this for later"
- "make this due today"
- "we're waiting on Sarah"
- "this is a project, first step is..."

The app should narrow those into stable intent frames, then let deterministic code resolve product semantics. The model should not decide whether `move on` marks a project reviewed. The model should infer that the user is done with the item; code should apply the product rule.

## Source Artifacts

- `docs/review-artifacts/2026-06-18-openrouter-coding-candidate-all-golden.json`
- `docs/review-artifacts/2026-06-18-openrouter-coding-candidate-all-golden.md`
- `docs/review-artifacts/2026-06-18-openrouter-expanded-all-golden-matrix.md`
- `docs/review-artifacts/2026-06-18-dev-codex-all-golden.txt`
- `docs/review-artifacts/2026-06-18-coding-model-harness-analysis.md`
