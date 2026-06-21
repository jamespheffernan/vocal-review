# OpenRouter Repeat-Trial Variance Summary

Generated: 2026-06-18

## Source Runs

| Run | Config | Report | Corpus | Trials |
| --- | --- | --- | --- | ---: |
| Stage A current contenders | `docs/coach/eval-local/openrouter-repeat-stage-a-current-contenders-matrix.json` | `docs/review-artifacts/2026-06-18-openrouter-repeat-stage-a-current-contenders.md` | `stage-a-project-walk` | 5 |
| All-golden shortlist | `docs/coach/eval-local/openrouter-repeat-all-golden-shortlist-matrix.json` | `docs/review-artifacts/2026-06-18-openrouter-repeat-all-golden-shortlist.md` | 13 committed golden turns | 3 |
| Expanded all-golden shortlist, pre-guard | `docs/coach/eval-local/openrouter-repeat-all-golden-shortlist-matrix.json` | `docs/review-artifacts/2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.md` | 26 committed golden turns | 3 |
| Defer-date post-guard proof | `docs/coach/eval-local/openrouter-repeat-all-golden-shortlist-matrix.json` | `docs/review-artifacts/2026-06-18-openrouter-defer-retraction-post-guard.md` | 1 focused fixture | 3 |
| Expanded all-golden shortlist, post-guard | `docs/coach/eval-local/openrouter-repeat-all-golden-shortlist-matrix.json` | `docs/review-artifacts/2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.md` | 26 committed golden turns | 3 |
| Latest-contender compatibility | `docs/coach/eval-local/openrouter-latest-contenders-compat-repeat-matrix.json` | `docs/review-artifacts/2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.md` | `stage-a-project-walk` | 1 |

The replay catalog returned 341 OpenRouter models before hosted runs. The latest-contender sweep used IDs present in that catalog.

## Main Read

The expanded 26-turn matrix made the harness problem clearer. GPT-5.5 passed all 78 hosted turns across 3 trials. Before the guard, DeepSeek V3.2 missed the same defer-date retraction in all 3 trials with no provider errors, which means it found a missing deterministic rule. After the guard, DeepSeek V3.2 also passed all 78 hosted turns. DeepSeek V4 Pro still failed for a mix of timeout and planner reasons.

After the named-field retraction guard landed, the focused defer-date proof passed for GPT-5.5, DeepSeek V3.2, and DeepSeek V4 Pro across 9 hosted rows. The full 26-turn post-guard rerun then moved V3.2 from repeated `25/26` failures to repeated `26/26` passes. That is the right kind of harness improvement: the model no longer decides whether `Scratch the defer date.` means `retract` or `confirm defer`.

## Expanded Matrix

Pre-guard:

| Model | Trial result | Provider errors | Planner | Final state | Read |
| --- | --- | ---: | --- | ---: | --- |
| `openai/gpt-5.5` | `26/26`, `26/26`, `26/26` | 0 | `26/26` each | 0 | Stable baseline. |
| `deepseek/deepseek-v3.2` | `25/26`, `25/26`, `25/26` | 0 | `25/26` each | 1 each | Consistent miss on named defer-date retraction before the guard. |
| `deepseek/deepseek-v4-pro` | `24/26`, `25/26`, `23/26` | 3 total | `24/24`, `25/26`, `23/25` | 0, 1, 2 | Provider format, timeout, and planner misses remain. |

Post-guard:

| Model | Trial result | Provider errors | Planner | Final state | Read |
| --- | --- | ---: | --- | ---: | --- |
| `openai/gpt-5.5` | `26/26`, `26/26`, `26/26` | 0 | `26/26` each | 0 | Stable baseline. |
| `deepseek/deepseek-v3.2` | `26/26`, `26/26`, `26/26` | 0 | `26/26` each | 0 | Now clean on the expanded corpus. |
| `deepseek/deepseek-v4-pro` | `24/26`, `25/26`, `26/26` | 2 total | `24/25`, `25/25`, `26/26` | 0, 1, 0 | Still variable; trial 1 had one timeout and one provider-clean planner miss. |

The failing pre-guard V3.2 row was `june-09-defer-date-retraction`: expected `retract`, got no operation, flow moved to clarify, and the staged buffer kept the defer-date operation. The post-guard proof and full rerun changed that row to `1/1` for all 3 models and all 3 trials.

## Provider Compatibility

Current contenders had no provider errors in Stage A. The expanded all-golden post-guard run had provider errors for V4 Pro only:

| Model | Provider read |
| --- | --- |
| `openai/gpt-5.5` | No provider errors across the post-guard expanded matrix. |
| `deepseek/deepseek-v3.2` | No provider errors across the post-guard expanded matrix. |
| `deepseek/deepseek-v4-pro` | Two `providerTimeout` failures across 78 turns. |

Latest contenders still split by request policy:

| Model | Best policy result | Provider error classes |
| --- | --- | --- |
| `minimax/minimax-m3` | Pass under `schema-no-reasoning-param` | `invalidJSON`, `missingContent` under fallback |
| `z-ai/glm-5.2` | Pass under `schema-no-reasoning-param` | `invalidJSON` under fallback |
| `moonshotai/kimi-k2.7-code` | Pass under `schema-no-reasoning-param` | `invalidJSON`, `missingContent` under fallback |
| `qwen/qwen3.7-plus` | Fail under both policies | `invalidJSON` |
| `qwen/qwen3.7-max` | Fail under both policies | `invalidJSON` |
| `stepfun/step-3.7-flash` | Fail under both policies | `missingContent` |
| `cohere/north-mini-code:free` | Fail under both policies | `missingContent` |
| `nvidia/nemotron-3-ultra-550b-a55b` | Fail under both policies | `invalidJSON`, `missingContent` |

## Planner Quality

| Model | Stage A planner | 13-turn all-golden planner | 26-turn all-golden planner | Read |
| --- | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | 15/15 | 39/39 | 78/78 | Keep as the oracle baseline. |
| `deepseek/deepseek-v3.2` | 14/15 | 39/39 | 78/78 post-guard | Viable candidate again. |
| `deepseek/deepseek-v4-pro` | 15/15 | 39/39 | 75/76 provider-eligible post-guard | Still unstable enough to keep behind caps. |
| `qwen/qwen3-coder` | 14/15 | Not run | Not run | Fast, but needs the 26-turn corpus before any promotion. |

Every planner-eligible latest-contender compatibility turn passed. That does not make the failing providers usable; it only means parseable Stage A turns did not prove a planner problem.

## Final-State Failures

The 13-turn all-golden run was clean for final state. The 26-turn expansion added harder state assertions and exposed a harness miss that is now fixed:

| Source | Final-state read |
| --- | --- |
| DeepSeek V3.2 defer-date miss | One final-state failure per trial because the defer-date operation stayed staged. Fixed by the named-field retraction guard. |
| DeepSeek V3.2 post-guard | Zero final-state failures across 3 full 26-turn trials. |
| DeepSeek V4 Pro post-guard trial 2 | One final-state failure caused by provider timeout on `june-09-trailing-speech-project-action`. |

Provider-failed rows can still shadow downstream state counts. The report layer excludes provider-shadowed rows from planner quality, but downstream gates should also carry explicit eligibility flags.

## Latency

Expanded all-golden shortlist, post-guard:

| Model | Trial seconds | Read |
| --- | --- | --- |
| `openai/gpt-5.5` | 69.8, 101.8, 69.5 | Stable and clean. |
| `deepseek/deepseek-v3.2` | 51.9, 51.2, 59.8 | Fastest clean candidate. |
| `deepseek/deepseek-v4-pro` | 174.8, 137.7, 189.5 | Too slow and too unstable for default use. |

The post-guard defer-date proof reports 0.0 seconds per row because the turn short-circuits before the edit model.

## Recommendations

| Target | Action | Reason |
| --- | --- | --- |
| `openai/gpt-5.5` | Keep as oracle | It passed all 26-turn trials with zero provider errors. |
| `deepseek/deepseek-v3.2` | Promote to viable candidate | It now passes 3/3 full 26-turn trials after the deterministic guard. |
| `deepseek/deepseek-v4-pro` | Keep under investigation | It still has provider errors, timeouts, and planner misses. |
| `qwen/qwen3-coder` | Rerun on 26-turn corpus | It was fast on Stage A but has not earned promotion on the expanded suite. |
| `minimax/minimax-m3`, `z-ai/glm-5.2`, `moonshotai/kimi-k2.7-code` | Rerun with schema policy on 26-turn corpus | They passed Stage A compatibility but have not faced the harder fixtures. |
| Provider-shadowed downstream gates | Fix artifact schema | Mark provider-failed turns as not eligible for planner, final-state, flow, and voice interpretation. |
| Replay credential path | Bound Keychain lookup | Swift `SecItemCopyMatching` can hang during matrix startup; shell `security` reads work as a temporary explicit env injection. |
