# OpenRouter Provider Matrix

Generated: 2026-06-18T20:27:21Z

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
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 159.2 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 140.3 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 138.5 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 138.3 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | FAIL | 10/13 | 10/13 | 3 | 0.77 | 0.77 | 0.77 | 0.77 | 12.5 | 129.0 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 74.5 | n/a | invalidJSON, missingContent |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | FAIL | 11/13 | 11/13 | 2 | 0.85 | 0.85 | 0.85 | 0.85 | 13.8 | 52.4 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | FAIL | 5/13 | 5/13 | 8 | 0.38 | 0.38 | 0.46 | 0.38 | 5.0 | 103.5 | n/a | invalidJSON |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 51.5 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.6 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 11.0 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 25.7 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 7.4 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 37.4 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 6.7 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 30.7 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.5 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 21.5 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 27.9 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 14.5 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 17.1 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 9.2 | n/a | invalidJSON |
| `qwen/qwen3.7-plus` | `json-mode-fallback` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 46.8 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 21.3 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 15.1 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 16.3 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 11.1 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.6 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.4 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 30.7 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 25.9 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 10.5 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 27.5 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 14.3 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 19.3 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 10.0 | n/a | invalidJSON |
| `qwen/qwen3.7-max` | `json-mode-fallback` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.4 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.3 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.2 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 27.8 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 32.1 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 28.9 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 6.3 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 13.7 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 21.1 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 11.7 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 6.6 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 6.8 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 8.1 | n/a | invalidJSON |
| `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 5.3 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 4.4 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 28.6 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `stage-a-project-walk` | FAIL | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 12.1 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `transcript-ground-truth-regressions` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 7.2 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 27.1 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-12-someday-route` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 30.8 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-12-mark-reviewed` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 2.6 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 22.0 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-15-inbox-someday-direct` | FAIL | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 1.6 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `json-mode-fallback` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `provider` | 53 |

## Failed Turns

### qwen/qwen3.7-plus / schema-no-reasoning-param / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### qwen/qwen3.7-plus / json-mode-fallback / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### qwen/qwen3.7-max / schema-no-reasoning-param / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### qwen/qwen3.7-max / json-mode-fallback / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### moonshotai/kimi-k2.7-code / schema-no-reasoning-param / trial 1
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent

### moonshotai/kimi-k2.7-code / json-mode-fallback / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### z-ai/glm-5.2 / schema-no-reasoning-param / trial 1
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON

### z-ai/glm-5.2 / json-mode-fallback / trial 1
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `stage-a-project-walk` turn 2: boundary provider; expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- `transcript-ground-truth-regressions` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON
- `june-12-someday-route` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-mark-reviewed` turn 1: boundary provider; expected markProjectReviewed; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON
- `june-15-inbox-someday-direct` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
