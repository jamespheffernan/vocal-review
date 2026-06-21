# Vocal Review Coding-Model Harness Analysis

Generated: 2026-06-18

## Human Read

Coding models are worth testing here, but not because they already win as a whole Vocal Review profile.

The current measured winner is still the Codex App Server profile. On the 13-turn expanded golden corpus, the fresh saved run scored 8/13 semantic, with no provider errors, 0.92 recall, 0.92 precision, 0.90 argument accuracy, and 0.92 target accuracy.

The best hosted general-model result after stabilizing the spoken side was GPT-5.5 at 7/13 semantic, with no provider errors. That is close, but still below Codex App Server.

The interesting coding-model result is Qwen Coder. It only scored 4/13 semantic, but its edit-planning metrics were strong: 0.92 recall, 0.85 precision, 0.92 argument accuracy, 0.85 target accuracy, and no provider errors. Six of its semantic failures had the right edit plan and failed because of voice-budget or flow-policy gates.

That says the architecture, not just the model, is the problem. We are asking one model path to parse speech, choose typed writes, manage review flow, speak concisely, obey product policy, and satisfy provider-specific JSON behavior. Codex App Server handles that better than the hosted models, but the better long-term shape is to reduce what any model must own.

Recommendation: keep Codex App Server as the quality bar, keep GPT-5.5 as the best hosted whole-profile candidate, and keep Qwen Coder as a serious edit-planner candidate only after we move flow and voice policy into deterministic code.

## Evidence

| Candidate | Role tested | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Read |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `dev-codex` | whole profile | 8/13 | 0 | 0.92 | 0.92 | 0.90 | 0.92 | 126.2 | Current quality bar |
| `openai/gpt-5.5` | hosted edit, Gemini spoken | 7/13 | 0 | 0.88 | 0.85 | 0.88 | 0.81 | 196.9 | Best hosted whole-profile result in this run |
| `qwen/qwen3-coder` | hosted edit, Gemini spoken | 4/13 | 0 | 0.92 | 0.85 | 0.92 | 0.85 | 134.7 | Strong planner signal, weak full-turn score |
| `openai/gpt-5-mini` | hosted edit, Gemini spoken | 4/13 | 7 | 0.46 | 0.46 | 0.46 | 0.46 | 227.7 | Provider-shape errors dominate |
| `qwen/qwen3-235b-a22b-2507` | hosted edit, Gemini spoken | 3/13 | 2 | 0.52 | 0.54 | 0.59 | 0.52 | 128.8 | Worse than Qwen Coder |
| `deepseek/deepseek-v3.2` | hosted edit, Gemini spoken | 2/13 | 8 | 0.31 | 0.23 | 0.38 | 0.31 | 593.2 | Too slow and timeout-heavy |
| `z-ai/glm-4.6` | hosted edit, Gemini spoken | 0/13 | 13 | 0.08 | 0.08 | 0.15 | 0.08 | 451.1 | Adapter/runtime rejection |

Earlier focused hosted matrix, with Gemma as the spoken model, scored Gemini Flash and GPT-5.5 at 6/13, Gemma at 1/13, and Claude Sonnet at 3/13. The coding matrix used Gemini Flash as the fixed spoken model because Gemma polluted the comparison with provider failures.

## What This Means

Qwen Coder supports the hunch that coding models may be better at the typed mutation-planning part. It does not support swapping the full app profile to a coding model today.

The strongest signal is this split:

| Candidate | Semantic | Edit-perfect semantic failures | Voice-budget failures | Flow-like failures | Provider errors |
| --- | ---: | ---: | ---: | ---: | ---: |
| `openai/gpt-5.5` | 7/13 | 2 | 2 | 0 | 0 |
| `qwen/qwen3-coder` | 4/13 | 6 | 4 | 2 | 0 |

Qwen Coder often chooses the right writes, then loses because the full turn still depends on model-owned speech length and model-owned flow decisions. That is the part we should remove from the model path.

## Refactor Direction

1. Split the score and the runtime into four surfaces: provider pass, edit-plan pass, flow-policy pass, and voice-policy pass.
2. Move review flow into deterministic code. Examples: `markProjectReviewed` advances, `moveToSomeday` advances, inbox project/action creation advances, and direct submit decisions should not ask the model to choose queue movement.
3. Move common policy transforms into deterministic code. Examples: "due today", "complete and waiting on", "move on means reviewed", and multi-drop expansion over active open actions.
4. Make the spoken response either templated or post-validated with a hard clamp. A correct edit plan should not fail because a separate spoken response used 33 words.
5. Add provider-call attribution. The matrix must say whether the spoken call or edit call caused `missingContent`, `invalidJSON`, or timeout.
6. Re-run a three-trial shortlist after those changes: `dev-codex`, `openai/gpt-5.5`, `google/gemini-2.5-flash`, and `qwen/qwen3-coder`.

## Agent Details

Primary artifacts:

- `docs/review-artifacts/2026-06-18-dev-codex-all-golden.txt`
- `docs/review-artifacts/2026-06-18-openrouter-coding-candidate-all-golden.md`
- `docs/review-artifacts/2026-06-18-openrouter-coding-candidate-all-golden.json`
- `docs/review-artifacts/2026-06-18-openrouter-expanded-all-golden-matrix.md`
- `docs/review-artifacts/2026-06-18-openrouter-expanded-all-golden-matrix.json`

Commands run:

```bash
VocalReviewReplay matrix \
  --models-file docs/coach/eval-local/openrouter-coding-candidate-matrix.json \
  --all-golden \
  --trials 1 \
  --allow-semantic-failures \
  --output docs/review-artifacts/2026-06-18-openrouter-coding-candidate-all-golden.json \
  --markdown docs/review-artifacts/2026-06-18-openrouter-coding-candidate-all-golden.md
```

```bash
VOCAL_REVIEW_ENABLE_DEV_PROFILES=1 VocalReviewReplay all-golden --profile dev-codex --verbose
```

Verification:

- Focused replay/backend tests passed earlier in this session.
- Offline fixture replay passed 13/13 earlier in this session.
- Full `xcodebuild test -quiet -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS,arch=arm64'` did not complete. It hung for 279 seconds waiting for the Xcode target runner after launching `VocalReview.app`, then I interrupted it. No leftover `xcodebuild` or `VocalReview.app` process remained afterward.
