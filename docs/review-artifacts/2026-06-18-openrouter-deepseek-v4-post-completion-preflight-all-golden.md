# OpenRouter Provider Matrix

Generated: 2026-06-18T19:47:17Z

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
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | FAIL | 12/13 | 12/13 | 0 | 1.00 | 1.00 | 1.00 | 0.96 | 16.8 | 67.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | FAIL | 10/13 | 10/13 | 2 | 0.85 | 0.85 | 0.85 | 0.81 | 14.2 | 255.0 | n/a | providerTimeout |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 0.50 | 5.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.2 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.9 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 20.0 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 1 | 0.67 | 0.67 | 0.67 | 0.67 | 64.0 | n/a | providerTimeout |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 0.50 | 33.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 47.1 | n/a | providerTimeout |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 32.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 36.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `provider` | 2 |
| `targets` | 2 |

## Failed Turns

### deepseek/deepseek-v4-flash / strict-exclude-reasoning / trial 1
- `transcript-ground-truth-regressions` turn 1: boundary targets; expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 0.50; flow advance->advance

### deepseek/deepseek-v4-pro / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 3: boundary provider; expected setProjectStatus, setDeferDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `transcript-ground-truth-regressions` turn 1: boundary targets; expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 0.50; flow advance->advance
- `june-12-complete-waiting` turn 1: boundary provider; expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
