# OpenRouter Provider Matrix

Generated: 2026-06-18T19:34:15Z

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
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | FAIL | 11/13 | 11/13 | 0 | 0.96 | 0.96 | 0.93 | 0.96 | 16.1 | 90.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | FAIL | 11/13 | 11/13 | 1 | 0.92 | 0.92 | 0.90 | 0.92 | 15.3 | 190.4 | n/a | providerTimeout |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 43.1 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.1 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.5 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 6.6 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 0.50 | 0.33 | 0.50 | 3.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 27.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 46.6 | n/a | providerTimeout |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 38.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 35.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 6.2 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `arguments` | 2 |
| `provider` | 1 |
| `safety` | 1 |

## Failed Turns

### deepseek/deepseek-v4-flash / strict-exclude-reasoning / trial 1
- `june-12-inbox-project-action` turn 1: boundary arguments; expected createProject, createNextAction; actual createProject, createNextAction; args 0.75; targets 1.00; flow advance->advance
- `june-18-complete-task-and-project-done` turn 1: boundary safety; expected markTaskDone, setProjectStatus; actual markTaskDone, markProjectReviewed; args 0.33; targets 0.50; flow stay->advance

### deepseek/deepseek-v4-pro / strict-exclude-reasoning / trial 1
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout
- `june-18-complete-task-and-project-done` turn 1: boundary arguments; expected markTaskDone, setProjectStatus; actual markTaskDone, setProjectStatus; args 0.67; targets 1.00; flow stay->stay

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
