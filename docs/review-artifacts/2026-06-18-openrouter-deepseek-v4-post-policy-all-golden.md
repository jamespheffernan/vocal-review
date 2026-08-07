# OpenRouter Provider Matrix

Generated: 2026-06-18T19:18:57Z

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
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | FAIL | 8/13 | 8/13 | 2 | 0.81 | 0.81 | 0.87 | 0.77 | 14.3 | 137.0 | n/a | missingContent |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | FAIL | 10/13 | 10/13 | 2 | 0.85 | 0.77 | 0.92 | 0.85 | 13.8 | 325.5 | n/a | invalidJSON, providerTimeout |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 1 | 0.67 | 0.67 | 1.00 | 0.67 | 24.4 | n/a | missingContent |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.9 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 39.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 9.4 | n/a | missingContent |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.1 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 0.50 | 6.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 0.50 | 0.33 | 0.50 | 11.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 1 | 0.67 | 0.67 | 1.00 | 0.67 | 90.5 | n/a | invalidJSON |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 0.00 | 1.00 | 1.00 | 29.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 33.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 46.6 | n/a | providerTimeout |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.9 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `provider` | 4 |
| `edit-plan` | 1 |
| `flow` | 1 |
| `safety` | 1 |
| `targets` | 1 |

## Failed Turns

### deepseek/deepseek-v4-flash / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error missingContent
- `gtd-next-action-quality` turn 1: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay
- `june-12-drop-open-actions` turn 1: boundary provider; expected dropTask, dropTask, dropTask, dropTask; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary targets; expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 0.50; flow advance->advance
- `june-18-complete-task-and-project-done` turn 1: boundary safety; expected markTaskDone, setProjectStatus; actual markTaskDone, markProjectReviewed; args 0.33; targets 0.50; flow stay->advance

### deepseek/deepseek-v4-pro / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `gtd-next-action-quality` turn 1: boundary edit-plan; expected ; actual updateProjectTitle; args 1.00; targets 1.00; flow clarify->stay
- `june-12-drop-open-actions` turn 1: boundary provider; expected dropTask, dropTask, dropTask, dropTask; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
