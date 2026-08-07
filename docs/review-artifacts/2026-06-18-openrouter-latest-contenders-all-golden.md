# OpenRouter Provider Matrix

Generated: 2026-06-18T20:10:49Z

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
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 126.4 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 140.0 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | FAIL | 10/13 | 10/13 | 3 | 0.77 | 0.77 | 0.77 | 0.77 | 11.1 | 111.3 | n/a | missingContent |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | FAIL | 12/13 | 12/13 | 0 | 1.00 | 0.97 | 1.00 | 1.00 | 17.1 | 44.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | FAIL | 11/13 | 11/13 | 2 | 0.85 | 0.85 | 0.85 | 0.85 | 13.7 | 40.7 | n/a | invalidJSON |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | FAIL | 7/13 | 7/13 | 5 | 0.54 | 0.54 | 0.62 | 0.54 | 8.4 | 40.7 | n/a | invalidJSON, missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 38.1 | n/a | missingContent |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | FAIL | 5/13 | 5/13 | 7 | 0.38 | 0.38 | 0.46 | 0.38 | 6.5 | 102.1 | n/a | invalidJSON, missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 78.4 | n/a | missingContent |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | FAIL | 7/13 | 7/13 | 5 | 0.54 | 0.54 | 0.62 | 0.54 | 10.3 | 97.1 | n/a | invalidJSON |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 22.9 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 16.4 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 17.5 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 26.8 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 9.3 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 17.8 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 15.6 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 28.9 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 28.7 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 11.5 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 20.6 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 9.9 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 18.1 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 22.4 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.9 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 15.8 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.1 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.6 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.6 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 35.4 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.9 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 2/3 | 2/3 | 0 | 1.00 | 0.89 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.4 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.6 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.5 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.3 | n/a | clean |
| `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 6.6 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.4 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 1 | 0.33 | 0.33 | 0.67 | 0.33 | 10.5 | n/a | missingContent |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 6.3 | n/a | missingContent |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.4 | n/a | missingContent |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.2 | n/a | missingContent |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.8 | n/a | invalidJSON |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `stepfun/step-3.7-flash` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 7.6 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.6 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 6.4 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 4.1 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.9 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 4.2 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 4.3 | n/a | missingContent |
| `cohere/north-mini-code:free` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 24.7 | n/a | missingContent |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 9.3 | n/a | clean |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 20.0 | n/a | invalidJSON |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 10.2 | n/a | missingContent |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 10.0 | n/a | missingContent |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 10.9 | n/a | invalidJSON |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 16.9 | n/a | invalidJSON |
| `nex-agi/nex-n2-pro:free` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 17.6 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.3 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.3 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.2 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.3 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.0 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.7 | n/a | missingContent |
| `tencent/hy3-preview` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 1 | 0.33 | 0.33 | 0.67 | 0.33 | 23.7 | n/a | invalidJSON |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.1 | n/a | clean |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 26.6 | n/a | invalidJSON |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 3.2 | n/a | invalidJSON |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.3 | n/a | clean |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 9.4 | n/a | invalidJSON |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 3.7 | n/a | invalidJSON |
| `nvidia/nemotron-3-ultra-550b-a55b` | `strict-exclude-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `provider` | 54 |
| `edit-plan` | 4 |

## Failed Turns

### qwen/qwen3.7-plus / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### qwen/qwen3.7-max / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### moonshotai/kimi-k2.7-code / strict-exclude-reasoning / trial 1
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent

### minimax/minimax-m3 / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual updateTaskTitle, createNextAction, markTaskDone; args 1.00; targets 1.00; flow stay->stay

### z-ai/glm-5.2 / strict-exclude-reasoning / trial 1
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### stepfun/step-3.7-flash / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `stage-a-project-walk` turn 2: boundary edit-plan; expected retract; actual none; args 1.00; targets 0.00; flow stay->clarify
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### cohere/north-mini-code:free / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error missingContent
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent

### nex-agi/nex-n2-pro:free / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error missingContent
- `transcript-ground-truth-regressions` turn 1: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### tencent/hy3-preview / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error missingContent
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent

### nvidia/nemotron-3-ultra-550b-a55b / strict-exclude-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary edit-plan; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
