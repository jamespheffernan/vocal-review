# OpenRouter Provider Matrix

Generated: 2026-06-18T19:06:37Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `all-golden`
- Session fixture: `multiple`
- Fixture: `all committed golden fixtures`

## Fixtures

| Fixture | Session | Turns | Path |
| --- | --- | ---: | --- |
| `stage-a-project-walk` | `stage-a` | 3 | `Fixtures/golden-opsets/stage-a-project-walk.jsonl` |
| `transcript-ground-truth-regressions` | `inbox-project` | 1 | `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl` |
| `gtd-next-action-quality` | `stage-a` | 1 | `Fixtures/golden-opsets/gtd-next-action-quality.jsonl` |
| `june-12-complete-waiting` | `stage-a` | 1 | `Fixtures/golden-opsets/june-12-complete-waiting.jsonl` |
| `june-12-due-today` | `stage-a` | 1 | `Fixtures/golden-opsets/june-12-due-today.jsonl` |
| `june-12-drop-open-actions` | `stage-a` | 1 | `Fixtures/golden-opsets/june-12-drop-open-actions.jsonl` |
| `june-12-someday-route` | `stage-a` | 1 | `Fixtures/golden-opsets/june-12-someday-route.jsonl` |
| `june-12-mark-reviewed` | `stage-a` | 1 | `Fixtures/golden-opsets/june-12-mark-reviewed.jsonl` |
| `june-12-inbox-project-action` | `inbox-project` | 1 | `Fixtures/golden-opsets/june-12-inbox-project-action.jsonl` |
| `june-15-inbox-someday-direct` | `file:Fixtures/session-fixtures/june-15-daily-notes-inbox.json` | 1 | `Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl` |
| `june-18-complete-task-and-project-done` | `file:Fixtures/session-fixtures/june-18-test-hopper-project.json` | 1 | `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 11/13 | 11/13 | 0 | 0.98 | 0.97 | 1.00 | 0.98 | 16.7 | 109.8 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 30.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 0.67 | 1.00 | 1.00 | 16.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 0 | 0.75 | 1.00 | 1.00 | 0.75 | 10.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 2 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-12-complete-waiting` turn 1: boundary edit-plan; expected markTaskDone, addWaitingFor; actual markTaskDone, setProjectStatus, addWaitingFor; args 1.00; targets 1.00; flow stay->stay
- `june-12-drop-open-actions` turn 1: boundary edit-plan; expected dropTask, dropTask, dropTask, dropTask; actual dropTask, dropTask, dropTask; args 1.00; targets 0.75; flow stay->stay

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
