# OpenRouter Provider Matrix

Generated: 2026-06-18T21:12:58Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

## Fixtures

| Fixture | Session | Turns | Path |
| --- | --- | ---: | --- |
| `stage-a-project-walk` | `stage-a` | 3 | `Fixtures/golden-opsets/stage-a-project-walk.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 13.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.7 | 12.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.7 | 10.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 4 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 9.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 5 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 9.8 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 5.8 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 2 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 4.3 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 3 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 4.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 4 | FAIL | 2/3 | 2/3 | 2/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 0.83 | 16.7 | 8.1 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 5 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 3.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 3.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 16.7 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 18.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 4 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 3.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 5 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 5.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 8.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 10.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 16.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 4 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 7.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 5 | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | 14.3 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 4 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 5 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.8 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.3 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 4 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 2/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 0.83 | 8.1 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 5 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 4 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 5 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 4 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 5 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.3 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `final-state` | 2 |
| `edit-plan` | 1 |
| `targets` | 1 |

## Failed Turns

### qwen/qwen3-coder / strict-medium-reasoning / trial 4
- `stage-a-project-walk` turn 1: boundary targets; expected createNextAction, markTaskDone; actual createNextAction, markTaskDone; args 1.00; targets 0.50; flow stay->stay; gates targetBinding

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 2
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual addNote, createNextAction, markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 2
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 4; activeStagedRefs missing S3; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Cost is `n/a` because replay reports do not expose token usage.
