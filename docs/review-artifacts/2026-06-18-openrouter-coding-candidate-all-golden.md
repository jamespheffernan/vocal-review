# OpenRouter Provider Matrix

Generated: 2026-06-18T15:57:53Z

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
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 7/13 | 7/13 | 0 | 0.88 | 0.85 | 0.88 | 0.81 | 21.2 | 196.9 | n/a | clean |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | FAIL | 4/13 | 4/13 | 7 | 0.46 | 0.46 | 0.46 | 0.46 | 8.5 | 227.7 | n/a | invalidJSON, missingContent |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | FAIL | 2/13 | 2/13 | 8 | 0.31 | 0.23 | 0.38 | 0.31 | 6.5 | 593.2 | n/a | providerTimeout |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | FAIL | 4/13 | 4/13 | 0 | 0.92 | 0.85 | 0.92 | 0.85 | 23.8 | 134.7 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | FAIL | 3/13 | 3/13 | 2 | 0.52 | 0.54 | 0.59 | 0.52 | 11.8 | 128.8 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | FAIL | 0/13 | 0/13 | 13 | 0.08 | 0.08 | 0.15 | 0.08 | 0.0 | 451.1 | n/a | invalidJSON, missingContent, providerError, providerTimeout |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 61.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 0.00 | 1.00 | 1.00 | 16.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 0 | 0.50 | 1.00 | 0.50 | 0.50 | 14.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 8.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 0.00 | 11.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 22.1 | n/a | clean |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 1 | 0.67 | 0.67 | 0.67 | 0.67 | 84.6 | n/a | missingContent |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 14.3 | n/a | missingContent |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 25.3 | n/a | missingContent |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 13.9 | n/a | missingContent |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 16.8 | n/a | clean |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.0 | n/a | clean |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 14.3 | n/a | missingContent |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.3 | n/a | clean |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 12.6 | n/a | missingContent |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `openai/gpt-5-mini` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 9.7 | n/a | invalidJSON |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 0.33 | 0.00 | 152.2 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 49.0 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 0.00 | 1.00 | 1.00 | 33.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 47.9 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 49.0 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 47.7 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 57.6 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 33.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 50.1 | n/a | providerTimeout |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 46.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 26.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 30.5 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.1 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 0.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 3.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 0.00 | 12.3 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.3 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 0 | 0.33 | 0.33 | 0.67 | 0.33 | 28.2 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 43.7 | n/a | invalidJSON |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 5.6 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 0 | 0.75 | 1.00 | 1.00 | 0.75 | 4.9 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 11.3 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.6 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 13.1 | n/a | invalidJSON |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 2.5 | n/a | clean |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.33 | 0.00 | 87.6 | n/a | invalidJSON, providerError |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 35.5 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | FAIL | 0/1 | 0/1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 27.0 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 51.6 | n/a | providerTimeout |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 31.5 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 42.3 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 27.0 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 36.1 | n/a | invalidJSON |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 25.6 | n/a | missingContent |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 49.4 | n/a | missingContent |
| `z-ai/glm-4.6` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 37.6 | n/a | invalidJSON |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `gtd-next-action-quality` turn 1: expected ; actual updateProjectTitle; args 1.00; targets 1.00; flow clarify->stay
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual addWaitingFor; args 0.50; targets 0.50; flow stay->stay
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->clarify
- `june-12-someday-route` turn 1: expected moveToSomeday; actual moveToSomeday; args 1.00; targets 0.00; flow advance->stay
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay; voice budget fail words=31
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=40

### openai/gpt-5-mini / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 3: expected setProjectStatus, setDeferDate; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `gtd-next-action-quality` turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error missingContent
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->clarify
- `june-12-someday-route` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-18-complete-task-and-project-done` turn 1: expected markTaskDone, setProjectStatus; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `stage-a-project-walk` turn 2: expected retract; actual dropTask; args 1.00; targets 0.00; flow stay->stay
- `stage-a-project-walk` turn 3: expected setProjectStatus, setDeferDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout
- `gtd-next-action-quality` turn 1: expected ; actual addNote; args 1.00; targets 1.00; flow clarify->stay
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `june-12-someday-route` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout

### qwen/qwen3-coder / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: expected createNextAction, markTaskDone; actual createNextAction, markTaskDone; args 1.00; targets 1.00; flow stay->stay; voice budget fail words=33
- `stage-a-project-walk` turn 2: expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; voice budget fail words=33
- `stage-a-project-walk` turn 3: expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; voice budget fail words=31
- `gtd-next-action-quality` turn 1: expected ; actual updateProjectTitle; args 1.00; targets 1.00; flow clarify->stay
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual markProjectReviewed; args 0.00; targets 0.00; flow stay->stay
- `june-12-due-today` turn 1: expected setDueDate; actual setDueDate; args 1.00; targets 0.00; flow stay->stay
- `june-12-someday-route` turn 1: expected moveToSomeday; actual moveToSomeday; args 1.00; targets 1.00; flow advance->stay
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 1.00; flow advance->advance; voice budget fail words=39

### qwen/qwen3-235b-a22b-2507 / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->clarify
- `stage-a-project-walk` turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->clarify
- `gtd-next-action-quality` turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->clarify
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual dropTask, dropTask, dropTask; args 1.00; targets 0.75; flow stay->stay
- `june-12-someday-route` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->clarify
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual markProjectReviewed; args 1.00; targets 1.00; flow advance->stay
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-18-complete-task-and-project-done` turn 1: expected markTaskDone, setProjectStatus; actual markTaskDone, setProjectStatus; args 0.67; targets 1.00; flow stay->stay

### z-ai/glm-4.6 / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 3: expected setProjectStatus, setDeferDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerError
- `transcript-ground-truth-regressions` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `gtd-next-action-quality` turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error invalidJSON
- `june-12-complete-waiting` turn 1: expected markTaskDone, addWaitingFor; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- `june-12-due-today` turn 1: expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-drop-open-actions` turn 1: expected dropTask, dropTask, dropTask, dropTask; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-15-inbox-someday-direct` turn 1: expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-18-complete-task-and-project-done` turn 1: expected markTaskDone, setProjectStatus; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
