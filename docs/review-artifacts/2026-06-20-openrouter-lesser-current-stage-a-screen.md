# OpenRouter Provider Matrix

Generated: 2026-06-20T10:06:08Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `minimax/minimax-m3` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 2 | 3 |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 2 | 3 |
| `qwen/qwen3.7-plus` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.00 | - | 0/1 | 0/1 | 0 | 2 |

## Fixtures

| Fixture | Session | Turns | Held-out | Behaviors | Path |
| --- | --- | ---: | --- | --- | --- |
| `stage-a-project-walk` | `stage-a` | 3 | no | defer-date-retraction, project-walk-editing | `Fixtures/golden-opsets/stage-a-project-walk.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 0 | 5 | 2.1 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 0 | 5 | 4.1 | n/a | clean |
| `qwen/qwen3.7-plus` | `strict-medium-reasoning` | 1 | FAIL | 0/3 | 0/3 | - | 1/1 | 2 | 3 | 0.33 | 0.33 | 0.67 | 0.33 | 5.3 | 0 | 2 | 54.4 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 0 | 5 | 6.7 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.0 | 2 | 3 | 16.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 0 | 5 | 8.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 0 | 5 | 3.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | - | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.7 | 2 | 3 | 29.3 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `qwen/qwen3.7-plus` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | FAIL | 0/3 | 0/3 | 1/1 | 2 | 3 | 0.33 | 0.33 | 0.67 | 0.33 | 54.4 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 29.3 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `provider` | 2 |
| `final-state` | 1 |

## Failed Turns

### qwen/qwen3.7-plus / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `qwen/qwen3.7-plus`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{\n  "edits": [\n    {\n      "operation": "markTaskDone",\n      "targetRef": "T1"\n    }\n  ]\n}`
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `qwen/qwen3.7-plus`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{\n  "edits": [\n    {\n      "operation": "retract",\n      "targetRef": "",\n      "destinationRef": "",\n      "title": "",\n      "status": "",\n      "deferDate": "",\n      "dueDate": "",\n      "tags": [],\n      "note": ""\n    }\n  ]\n}`
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 2; activeStagedRefs missing S3; activeStagedRefs missing S4; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
