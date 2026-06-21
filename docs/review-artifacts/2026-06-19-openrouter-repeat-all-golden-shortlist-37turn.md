# OpenRouter Provider Matrix

Generated: 2026-06-19T09:09:28Z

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
| `june-12-inbox-project-first-action-full-session` | `inbox-project` | 1 | `Fixtures/golden-opsets/june-12-inbox-project-first-action-full-session.jsonl` |
| `june-12-direct-inbox-someday-task-target` | `inbox-project` | 1 | `Fixtures/golden-opsets/june-12-direct-inbox-someday-task-target.jsonl` |
| `june-09-trailing-speech-project-action` | `inbox-project` | 2 | `Fixtures/golden-opsets/june-09-trailing-speech-project-action.jsonl` |
| `june-09-someday-drop-correction` | `inbox-project` | 3 | `Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl` |
| `june-09-existing-project-routing` | `file:Fixtures/session-fixtures/june-09-redacted-existing-project-routing.json` | 2 | `Fixtures/golden-opsets/june-09-existing-project-routing.jsonl` |
| `june-09-project-shape-before-action` | `file:Fixtures/session-fixtures/june-09-redacted-project-shape-inbox.json` | 4 | `Fixtures/golden-opsets/june-09-project-shape-before-action.jsonl` |
| `june-09-drop-confirmation-then-advance` | `file:Fixtures/session-fixtures/june-09-redacted-pending-drop-inbox.json` | 1 | `Fixtures/golden-opsets/june-09-drop-confirmation-then-advance.jsonl` |
| `june-09-defer-date-retraction` | `file:Fixtures/session-fixtures/june-09-redacted-deferred-project.json` | 1 | `Fixtures/golden-opsets/june-09-defer-date-retraction.jsonl` |
| `june-09-correction-after-wrong-routing` | `file:Fixtures/session-fixtures/june-09-redacted-wrong-routing.json` | 1 | `Fixtures/golden-opsets/june-09-correction-after-wrong-routing.jsonl` |
| `june-12-drop-multiple-open-actions-confirmation` | `file:Fixtures/session-fixtures/june-12-redacted-open-actions-project.json` | 2 | `Fixtures/golden-opsets/june-12-drop-multiple-open-actions-confirmation.jsonl` |
| `june-12-complete-waiting-subtype` | `file:Fixtures/session-fixtures/june-12-waiting-reply-project.json` | 1 | `Fixtures/golden-opsets/june-12-complete-waiting-subtype.jsonl` |
| `june-12-complete-then-ongoing-verification` | `file:Fixtures/session-fixtures/june-12-redacted-followup-project.json` | 2 | `Fixtures/golden-opsets/june-12-complete-then-ongoing-verification.jsonl` |
| `june-12-rename-due-name-dictionary` | `file:Fixtures/session-fixtures/june-12-redacted-travel-action-project.json` | 1 | `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl` |
| `june-09-low-friction-pushback` | `file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json` | 2 | `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl` |
| `june-15-inbox-someday-direct` | `file:Fixtures/session-fixtures/june-15-daily-notes-inbox.json` | 1 | `Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl` |
| `june-18-complete-task-and-project-done` | `file:Fixtures/session-fixtures/june-18-test-hopper-project.json` | 1 | `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 26/37 | 26/37 | 30/37 | 0 | 5 | 0.95 | 0.89 | 0.91 | 0.95 | 13.9 | 136.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | FAIL | 24/37 | 24/37 | 30/37 | 0 | 7 | 0.96 | 0.94 | 0.93 | 0.96 | 15.7 | 142.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | FAIL | 27/37 | 27/37 | 31/37 | 0 | 4 | 0.96 | 0.95 | 0.92 | 0.96 | 15.2 | 174.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | FAIL | 27/37 | 27/37 | 32/37 | 0 | 3 | 0.92 | 0.92 | 0.90 | 0.92 | 15.2 | 141.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | FAIL | 26/37 | 26/37 | 30/37 | 0 | 7 | 0.92 | 0.86 | 0.90 | 0.92 | 14.9 | 132.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | FAIL | 26/37 | 26/37 | 30/37 | 0 | 7 | 0.92 | 0.86 | 0.90 | 0.92 | 15.2 | 147.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | FAIL | 27/37 | 27/37 | 32/37 | 0 | 5 | 0.95 | 0.92 | 0.93 | 0.95 | 15.1 | 300.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | FAIL | 26/37 | 26/37 | 31/37 | 0 | 6 | 0.89 | 0.89 | 0.88 | 0.89 | 13.6 | 284.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | FAIL | 25/37 | 25/37 | 30/36 | 1 | 4 | 0.89 | 0.89 | 0.87 | 0.89 | 14.8 | 262.9 | n/a | invalidJSON |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 15.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.75 | 0.25 | 0.75 | 0.75 | 36.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 7.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 10.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 10.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 2/4 | 0 | 3 | 0.88 | 0.75 | 0.88 | 0.88 | 38.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 8.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 9.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 5.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 23.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 15.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 2/4 | 0 | 3 | 0.88 | 0.75 | 0.88 | 0.88 | 42.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 10.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 5.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 9.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 3/4 | 0 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 16.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 12.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 25.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 5.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 14.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.75 | 0.25 | 0.75 | 0.75 | 24.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 12.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 6.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 3.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 9.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.75 | 0.25 | 0.75 | 0.75 | 21.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 15.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 7.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 6.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 34.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 29.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 1.00 | 0.50 | 1.00 | 1.00 | 18.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 3/4 | 0 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 54.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 1.00 | 1.00 | 0.83 | 1.00 | 18.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 8.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 27.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 19.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 3/4 | 0 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 66.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.50 | 0.33 | 0.50 | 27.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 12.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 30.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-due-today` | FAIL | 0/1 | 0/1 | 0/0 | 1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 21.4 | n/a | invalidJSON |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 33.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 16.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 29.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 12.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 3/4 | 0 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 41.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 14.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 18.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 15.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `spoken-content` | 28 |
| `edit-plan` | 24 |
| `arguments` | 22 |
| `final-state` | 12 |
| `safety` | 10 |
| `flow` | 2 |
| `provider` | 1 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### openai/gpt-5.5 / strict-medium-reasoning / trial 2
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual updateTaskTitle, createNextAction, markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 2
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 4; activeStagedRefs missing S3; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 2: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow; final state stagedOperationCount expected 0 actual 1
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### openai/gpt-5.5 / strict-medium-reasoning / trial 3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 2: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 0; activeStagedRefs missing S1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 2
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary safety; expected ; actual processInboxItem; args 1.00; targets 1.00; flow clarify->advance; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; focusIndex expected 0 actual 1; stagedOperationCount expected 0 actual 1; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary final-state; expected processInboxItem; actual processInboxItem; args 1.00; targets 1.00; flow advance->advance; gates finalState; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 1 actual 2
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 0; activeStagedRefs missing S1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots,finalState; final state subStep expected awaitingDecision actual clarifying
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 2
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates flow,voice; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 0; activeStagedRefs missing S1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary edit-plan; expected markTaskDone; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow,voice; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots,finalState; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 3
- `june-12-due-today` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON; gates provider
  - provider trace: lane `editExtraction`, model `deepseek/deepseek-v4-pro`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{\n  "clarifyingQuestion": "",\n  "operations": [\n    {\n      "confidence": 1,\n      "date": "2026-06-19",\n      "destinationRef": "",\n      "needsConfirmation": false,\n      "op": "setDueDate",\n      "status": "",\n      "tags": [],\n      "targetRef": "T1",\n      "text": "Verify installed app gets the first coach reply"\n    ,\n      "title": ""\n    }\n  ]`
- `june-12-inbox-project-action` turn 1: boundary arguments; expected createProject, createNextAction; actual createProject, createNextAction; args 0.75; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 2: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates flow,voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual updateTaskTitle; args 0.00; targets 0.00; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary safety; expected updateTaskTitle; actual markProjectReviewed; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Cost is `n/a` because replay reports do not expose token usage.
