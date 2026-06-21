# OpenRouter Provider Matrix

Generated: 2026-06-18T18:46:50Z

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
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | FAIL | 8/13 | 8/13 | 1 | 0.81 | 0.81 | 0.87 | 0.77 | 16.2 | 126.6 | n/a | missingContent |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | FAIL | 10/13 | 10/13 | 0 | 0.94 | 1.00 | 0.95 | 0.94 | 17.5 | 185.0 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 0 | 0.67 | 0.67 | 1.00 | 0.67 | 22.8 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.3 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 17.4 | n/a | missingContent |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.2 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 31.9 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 0.50 | 9.3 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 0.50 | 0.33 | 0.50 | 8.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 34.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 0 | 0.75 | 1.00 | 1.00 | 0.75 | 27.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 23.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 1.00 | 0.33 | 0.50 | 14.9 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 3 |
| `flow` | 2 |
| `provider` | 1 |
| `safety` | 1 |
| `targets` | 1 |

## Failed Turns

### deepseek/deepseek-v4-flash / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 2: boundary edit-plan; expected retract; actual dropTask; args 1.00; targets 0.00; flow stay->stay
- `gtd-next-action-quality` turn 1: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay
- `june-12-complete-waiting` turn 1: boundary provider; expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary targets; expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 0.50; flow advance->advance
- `june-18-complete-task-and-project-done` turn 1: boundary safety; expected markTaskDone, setProjectStatus; actual markTaskDone, markProjectReviewed; args 0.33; targets 0.50; flow stay->advance

### deepseek/deepseek-v4-pro / strict-exclude-reasoning / trial 1
- `gtd-next-action-quality` turn 1: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay
- `june-12-drop-open-actions` turn 1: boundary edit-plan; expected dropTask, dropTask, dropTask, dropTask; actual dropTask, dropTask, dropTask; args 1.00; targets 0.75; flow stay->stay
- `june-18-complete-task-and-project-done` turn 1: boundary edit-plan; expected markTaskDone, setProjectStatus; actual markTaskDone; args 0.33; targets 0.50; flow stay->stay

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
