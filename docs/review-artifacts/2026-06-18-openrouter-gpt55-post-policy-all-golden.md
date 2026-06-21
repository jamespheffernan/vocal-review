# OpenRouter Provider Matrix

Generated: 2026-06-18T19:10:52Z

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
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | PASS | 13/13 | 13/13 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.5 | 117.8 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.6 | n/a | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
