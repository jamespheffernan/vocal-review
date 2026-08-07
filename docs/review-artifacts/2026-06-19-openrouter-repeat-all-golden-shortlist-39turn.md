# OpenRouter Provider Matrix

Generated: 2026-06-19T09:47:03Z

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
| `june-12-complete-then-new-action-followup` | `file:Fixtures/session-fixtures/june-12-redacted-email-migration-project.json` | 2 | `Fixtures/golden-opsets/june-12-complete-then-new-action-followup.jsonl` |
| `june-12-rename-due-name-dictionary` | `file:Fixtures/session-fixtures/june-12-redacted-travel-action-project.json` | 1 | `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl` |
| `june-09-low-friction-pushback` | `file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json` | 2 | `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl` |
| `june-15-inbox-someday-direct` | `file:Fixtures/session-fixtures/june-15-daily-notes-inbox.json` | 1 | `Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl` |
| `june-18-complete-task-and-project-done` | `file:Fixtures/session-fixtures/june-18-test-hopper-project.json` | 1 | `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 26/39 | 26/39 | 32/39 | 0 | 6 | 0.94 | 0.92 | 0.90 | 0.94 | 15.5 | 179.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | FAIL | 26/39 | 26/39 | 31/39 | 0 | 6 | 0.92 | 0.87 | 0.89 | 0.92 | 15.2 | 191.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | FAIL | 23/39 | 23/39 | 29/38 | 1 | 8 | 0.91 | 0.87 | 0.88 | 0.91 | 15.5 | 184.6 | n/a | missingContent |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | FAIL | 26/39 | 26/39 | 30/39 | 0 | 9 | 0.86 | 0.82 | 0.85 | 0.86 | 15.5 | 127.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | FAIL | 23/39 | 23/39 | 31/39 | 0 | 11 | 0.88 | 0.87 | 0.88 | 0.88 | 14.9 | 132.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | FAIL | 26/39 | 26/39 | 32/39 | 0 | 7 | 0.88 | 0.88 | 0.87 | 0.88 | 14.7 | 125.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | FAIL | 26/39 | 26/39 | 32/38 | 1 | 8 | 0.90 | 0.87 | 0.88 | 0.90 | 14.1 | 247.8 | n/a | missingContent |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | FAIL | 25/39 | 25/39 | 30/39 | 0 | 10 | 0.90 | 0.87 | 0.85 | 0.90 | 14.7 | 265.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | FAIL | 27/39 | 27/39 | 32/39 | 0 | 8 | 0.90 | 0.85 | 0.89 | 0.90 | 14.7 | 247.6 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 16.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/4 | 0 | 4 | 0.88 | 0.75 | 0.88 | 0.88 | 34.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 16.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 17.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 5.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 12.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 16.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.75 | 0.25 | 0.75 | 0.75 | 46.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 11.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 24.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 10.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 10.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 1/2 | 1 | 3 | 0.33 | 0.33 | 0.67 | 0.33 | 19.3 | n/a | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 11.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.88 | 0.50 | 0.88 | 0.88 | 39.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 11.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 15.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 10.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 13.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 9.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.88 | 0.50 | 0.88 | 0.88 | 20.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 8.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.00 | 0.00 | 0.00 | 0.00 | 7.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 4.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 0.83 | 1.00 | 1.00 | 0.83 | 10.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 8.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/4 | 0 | 4 | 0.75 | 0.50 | 0.75 | 0.75 | 16.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 10.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 11.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 8.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 4.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.75 | 1.00 | 0.75 | 0.75 | 6.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 8.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 3/4 | 0 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 11.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 1.00 | 0.75 | 0.83 | 1.00 | 11.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 15.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 11.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 37.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 26.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 21.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/3 | 1 | 4 | 0.75 | 0.50 | 0.75 | 0.75 | 33.1 | n/a | missingContent |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 23.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 19.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.80 | 1.00 | 6.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 15.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 4.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 35.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 32.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/4 | 0 | 4 | 0.75 | 0.50 | 0.75 | 0.75 | 62.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 1.00 | 1.00 | 0.33 | 1.00 | 20.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 28.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.60 | 1.00 | 5.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 5.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 26.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 22.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.75 | 0.25 | 0.75 | 0.75 | 31.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 1/2 | 1/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-then-new-action-followup` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 14.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 1.00 | 0.60 | 1.00 | 18.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 11.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 34 |
| `spoken-content` | 30 |
| `arguments` | 21 |
| `final-state` | 20 |
| `safety` | 15 |
| `provider` | 2 |
| `flow` | 1 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-complete-then-new-action-followup` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### openai/gpt-5.5 / strict-medium-reasoning / trial 2
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-complete-then-new-action-followup` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### openai/gpt-5.5 / strict-medium-reasoning / trial 3
- `stage-a-project-walk` turn 1: boundary provider; expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `openai/gpt-5.5`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781861095-blEX9oePdGg4KHWUaXz0","object":"chat.completion","created":1781861095,"model":"openai/gpt-5.5-20260423","provider":"OpenAI","system_fingerprint":null,"service_tier":"default","choices":[{"index":0,"logprobs":null,"finish_reason":"length","native_finish_reason":"max_output_tokens","message":{"role":"assistant","content":null,"refusal":null,"reasoning_details":[{"type":"reasoning.encrypted","data":"gAAAAABqNQrzs9BA7PfFGu3g2_wbrlVSZbm42GteWjAsv4UVfG8AM46iz2ZBB4xczDddOYEpExj6zxmceB0i-xbsiApgF1NkUWrEkwzQredSk-V85wfonAyb6rYHVXQcTuEVmX5ub9Ddo9b22PlBR27PKKOYPS-1zhc7saidHV-2fjFs7-IxCXM0moGnEemR3uoMQQhOMCzDS09vdTzookHpSlcvGGaZAe7Y9HaHm1FIMwKlwLa8mCZbiPjyyL6NVqmShfLLyFePdDaglWu8Wp8fnsx8O_IFf36LR8mihFsEYBWiYVL_BpqT_POqi0Zk1lWokdkKrU2mrDEiKZNdWs-_GVg3-lsWnqdHJ8PVzbqw4Y4vNE70eX1JS4IUCXb2PYDjuHAiFeU4e1TOqQPNA2GQ7jxi3wKyYpMf9hLxlq4EEFEzcyFoTUju5uPsKxXEzQ0I50G-pyhvfHS9WvNdcgom_0sdT4WWAdDc9RpgTmcBgNh1bV6bdH7ReVsQtX2shBYo-GLDWCm3CVhSig2aEvOrqSn0SAw1oqyOqD84iLlZC4QRZh8eQ8IqoNrPVYwi3PWzbvPMFlAyIQxbMCDXLFQcC85AxG3aX4g6VZMGn2DcyXUiBhLsMNMWLCSY1d-mEbx3ymY0583Ppw7iLbSbkdv9aQjpe-5dKI8ei-3_KbXgu_tKde7Egedu9HdI1Qnk_6QpV_QaSfAF8AC0hvjFGAEjzLyg1J6Eb8EMXHI9OPcNRzlCU2F48zj1kvVz58vjJqEFx0CXY7`
- `stage-a-project-walk` turn 2: boundary edit-plan; expected retract; actual none; args 1.00; targets 0.00; flow stay->clarify; gates toolPlan,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 2; activeStagedRefs missing S3; activeStagedRefs missing S4; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 3
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-complete-then-new-action-followup` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 3
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-complete-then-new-action-followup` turn 1: boundary edit-plan; expected markTaskDone; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow,voice; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markProjectReviewed; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 2
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual createNextAction; args 1.00; targets 0.50; flow stay->stay; gates toolPlan,targetBinding,finalState; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 2; activeStagedRefs missing S1; activeStagedRefs missing S4; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-complete-then-new-action-followup` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markProjectReviewed; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 3
- `june-09-trailing-speech-project-action` turn 2: boundary edit-plan; expected createProject, createNextAction; actual createProject; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual updateTaskTitle; args 0.00; targets 0.00; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-09-project-shape-before-action` turn 2: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates flow
- `june-09-project-shape-before-action` turn 3: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 0; activeStagedRefs missing S1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary safety; expected createNextAction; actual markTaskDone, createNextAction; args 0.67; targets 1.00; flow stay->stay; gates toolPlan,argumentSlots,policy,finalState; final state stagedOperationCount expected 2 actual 3
- `june-12-complete-then-new-action-followup` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates finalState,voice; final state subStep expected awaitingDecision actual clarifying; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `deepseek/deepseek-v4-pro`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781861831-HcrJBXklBDDihSRgCwQA","object":"chat.completion","created":1781861831,"model":"deepseek/deepseek-v4-pro-20260423","provider":"Fireworks","system_fingerprint":null,"service_tier":null,"choices":[{"index":0,"logprobs":null,"finish_reason":"length","native_finish_reason":"length","message":{"role":"assistant","content":null,"refusal":null}}],"usage":{"prompt_tokens":1532,"completion_tokens":700,"total_tokens":2232,"cost":0.0050506632,"is_byok":false,"prompt_tokens_details":{"cached_tokens":0,"cache_write_tokens":0,"audio_tokens":0,"video_tokens":0},"cost_details":{"upstream_inference_cost":0.00510168,"upstream_inference_prompt_cost":0.00266568,"upstream_inference_completions_cost":0.002436},"completion_tokens_details":{"reasoning_tokens":802,"image_tokens":0,"audio_tokens":0}}}`
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-12-complete-then-new-action-followup` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.80; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 2
- `june-12-inbox-project-first-action-full-session` turn 1: boundary arguments; expected createProject, createNextAction; actual createProject, createNextAction; args 0.75; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary arguments; expected markTaskDone; actual markTaskDone; args 0.00; targets 1.00; flow stay->stay; gates argumentSlots,finalState,voice; final state subStep expected awaitingDecision actual confirming; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots,finalState; final state subStep expected awaitingDecision actual confirming
- `june-12-complete-then-new-action-followup` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual retract; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 2 actual 0; activeStagedRefs missing S1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.60; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-new-action-followup` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates finalState,voice; final state subStep expected awaitingDecision actual clarifying; missing spoken new action for today
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-rename-due-name-dictionary` turn 1: boundary arguments; expected updateTaskTitle, setDueDate; actual updateTaskTitle, setDueDate; args 0.60; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Cost is `n/a` because replay reports do not expose token usage.
