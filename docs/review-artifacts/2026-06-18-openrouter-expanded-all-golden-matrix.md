# OpenRouter Provider Matrix

Generated: 2026-06-18T15:23:15Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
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
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | FAIL | 6/13 | 6/13 | 0 | 0.87 | 0.88 | 0.88 | 0.87 | 19.5 | 294.0 | n/a | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | FAIL | 1/13 | 1/13 | 9 | 0.31 | 0.31 | 0.38 | 0.31 | 5.8 | 548.4 | n/a | invalidJSON, missingContent, providerTimeout |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 6/13 | 6/13 | 0 | 0.87 | 0.88 | 0.88 | 0.87 | 20.5 | 167.6 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | FAIL | 3/13 | 3/13 | 3 | 0.67 | 0.69 | 0.77 | 0.67 | 18.7 | 239.9 | n/a | missingContent, providerTimeout |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 63.7 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 31.3 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.3 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 0.50 | 0.50 | 0.50 | 46.3 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 9.6 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 0 | 0.75 | 1.00 | 1.00 | 0.75 | 26.5 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.3 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.8 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 40.2 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.2 | n/a | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.33 | 0.00 | 151.1 | n/a | providerTimeout |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 47.9 | n/a | providerTimeout |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 46.6 | n/a | invalidJSON |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 49.6 | n/a | providerTimeout |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 47.4 | n/a | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 45.0 | n/a | invalidJSON |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 30.0 | n/a | missingContent |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.3 | n/a | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 32.1 | n/a | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 47.8 | n/a | providerTimeout |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 35.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 31.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 0.50 | 0.50 | 0.50 | 28.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 6.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 0 | 0.75 | 1.00 | 1.00 | 0.75 | 13.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.7 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 1 | 0.33 | 0.33 | 0.67 | 0.33 | 78.1 | n/a | providerTimeout |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.9 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.8 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.4 | n/a | missingContent |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 59.5 | n/a | providerTimeout |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 0 | 0.75 | 1.00 | 1.00 | 0.75 | 15.3 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.7 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.6 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.2 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.0 | n/a | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |

## Failed Turns

### google/gemini-2.5-flash / strict-medium-reasoning / trial 1
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=37
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual setProjectStatus, addWaitingFor; args 0.50; targets 0.50; flow stay->stay
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->clarify
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual dropTask, dropTask, dropTask; args 1.00; targets 0.75; flow stay->stay
- `june-12-someday-route` turn 1: expected moveToSomeday; actual moveToSomeday; args 1.00; targets 1.00; flow advance->stay
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=38

### google/gemma-4-31b-it / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `stage-a-project-walk` turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error providerTimeout
- `stage-a-project-walk` turn 3: expected setProjectStatus, setDeferDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout
- `gtd-next-action-quality` turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error invalidJSON
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->clarify
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=38
- `june-15-inbox-someday-direct` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=37
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual setProjectStatus, addWaitingFor; args 0.50; targets 0.50; flow stay->stay
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->clarify
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual dropTask, dropTask, dropTask; args 1.00; targets 0.75; flow stay->stay
- `june-12-someday-route` turn 1: expected moveToSomeday; actual moveToSomeday; args 1.00; targets 1.00; flow advance->stay
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=38

### anthropic/claude-sonnet-4.6 / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `stage-a-project-walk` turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->clarify
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=37
- `gtd-next-action-quality` turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual dropTask, dropTask, dropTask; args 1.00; targets 0.75; flow stay->stay
- `june-12-someday-route` turn 1: expected moveToSomeday; actual moveToSomeday; args 1.00; targets 1.00; flow advance->stay
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=40

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
