# OpenRouter Provider Matrix

Generated: 2026-06-19T08:31:35Z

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
| `june-09-low-friction-pushback` | `file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json` | 2 | `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl` |
| `june-15-inbox-someday-direct` | `file:Fixtures/session-fixtures/june-15-daily-notes-inbox.json` | 1 | `Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl` |
| `june-18-complete-task-and-project-done` | `file:Fixtures/session-fixtures/june-18-test-hopper-project.json` | 1 | `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 27/36 | 27/36 | 30/36 | 0 | 4 | 0.94 | 0.89 | 0.91 | 0.94 | 14.5 | 162.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | FAIL | 26/36 | 26/36 | 30/35 | 1 | 6 | 0.93 | 0.89 | 0.91 | 0.93 | 15.1 | 185.8 | n/a | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | FAIL | 26/36 | 26/36 | 30/36 | 0 | 5 | 0.96 | 0.92 | 0.92 | 0.96 | 15.0 | 188.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | FAIL | 26/36 | 26/36 | 31/36 | 0 | 6 | 0.96 | 0.94 | 0.94 | 0.96 | 15.4 | 131.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | FAIL | 26/36 | 26/36 | 30/36 | 0 | 6 | 0.96 | 0.92 | 0.94 | 0.96 | 16.1 | 134.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | FAIL | 26/36 | 26/36 | 31/36 | 0 | 6 | 0.92 | 0.89 | 0.90 | 0.92 | 15.5 | 126.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | FAIL | 25/36 | 25/36 | 29/35 | 1 | 7 | 0.86 | 0.81 | 0.86 | 0.86 | 14.1 | 238.8 | n/a | providerTimeout |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | FAIL | 26/36 | 26/36 | 30/36 | 0 | 8 | 0.90 | 0.86 | 0.90 | 0.90 | 15.1 | 291.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | FAIL | 28/36 | 28/36 | 33/36 | 0 | 4 | 0.92 | 0.92 | 0.92 | 0.92 | 14.9 | 338.1 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 13.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 1/4 | 0 | 3 | 0.75 | 0.25 | 0.75 | 0.75 | 37.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 9.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 5.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 23.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/1 | 1 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 17.0 | n/a | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.88 | 0.50 | 0.81 | 0.88 | 38.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 9.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 9.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 12.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.88 | 0.50 | 0.81 | 0.88 | 36.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.67 | 1.00 | 17.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 8.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 19.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/4 | 0 | 4 | 0.88 | 0.75 | 0.88 | 0.88 | 14.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 10.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 7.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 15.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.88 | 0.50 | 0.88 | 0.88 | 27.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.83 | 1.00 | 10.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 5.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.6 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.75 | 1.00 | 11.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/4 | 0 | 4 | 0.75 | 0.50 | 0.75 | 0.75 | 29.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 0.50 | 0.50 | 0.50 | 0.50 | 11.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 11.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | FAIL | 0/1 | 0/1 | 0/0 | 1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 47.4 | n/a | providerTimeout |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 14.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 1/4 | 0 | 4 | 0.75 | 0.25 | 0.75 | 0.75 | 52.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 0.50 | 0.50 | 0.50 | 0.50 | 37.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 21.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 37.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 27.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 23.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 20.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.00 | 0.50 | 0.50 | 27.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | FAIL | 0/4 | 0/4 | 2/4 | 0 | 4 | 0.88 | 0.75 | 0.88 | 0.88 | 80.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 0 | 0.50 | 0.50 | 0.50 | 0.50 | 9.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 18.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 30.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-due-today` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 39.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 13.2 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | FAIL | 1/4 | 1/4 | 3/4 | 0 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 86.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | FAIL | 1/2 | 1/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 50.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 11.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 20.3 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 24 |
| `spoken-content` | 22 |
| `final-state` | 16 |
| `safety` | 14 |
| `arguments` | 10 |
| `provider` | 2 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 2: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step; banned spoken staged
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### openai/gpt-5.5 / strict-medium-reasoning / trial 2
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary provider; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `openai/gpt-5.5`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781856375-x9Vp4R2mdDvfEWdG2Tae","object":"chat.completion","created":1781856375,"model":"openai/gpt-5.5-20260423","provider":"OpenAI","system_fingerprint":null,"service_tier":"default","choices":[{"index":0,"logprobs":null,"finish_reason":"length","native_finish_reason":"max_output_tokens","message":{"role":"assistant","content":null,"refusal":null,"reasoning_details":[{"type":"reasoning.encrypted","data":"gAAAAABqNPiBqF9QQ0ORpA89-0c8nR3h-I26xGq-t8T55Me2B4a1bTYf1HjGt_vqcu4VtRuZZ8DTdpsZevWEsdqgVnk1YkxV3PAVQiOx1MxYo6GV1l_vGOzrDLrtnw3OLjSPGVLAgVEBKYFXGURSemOWQ5Xh1WlQXwgaduPFuYOyMMELraiIPQUBVO4WrskJY-RfNH3X4g7WuPdvXFLmQsEzGhL4ogGiDL_Ep_ce8P9efU4AWeYEzco9PDuakihukM8MQOFCuzLOKfdaCd0KPicUZLtjaj_yI1kU4y6IMyoyiqGGl5dHvkvkYhEm8BekfXeKF_V4qCBjUJElszUU0SyujtkuBkl7nUcBqg3LNoIXFAnl6MPMkTplOTVOQPguH2eTM1O3hvzfmgwKHeLQ-3RbNfv5GP44QWFSpWsuo8AjMyJONlAH1WNBzSjNZvXJCzvkqCCfm7s_NBtALRt3ORckEnieVc7vLHc20HxXqy--INYc6ZJV4u-Dk3FiZUOyWQS-NVnKwi9gmJQ01zdjD1fv5h-0Wns6cv-M5AJZZPjr7FOX0wA3CppQ2AISp1_HSP1evq7P1z0jxxz4q2tqaZG9PhdPPS70jiydetJfBvEx0lnLYL4R2-mtnYmBKlKHSNeoTaYUUpEuXPWzvIqvPdXZwkiSrbb6djWZiqDwrGMTZAQ4-kyc_1B8b6mzRbHgSWnGHxJaJSNgOYDany1yUY3XU00m1TjUYCr1wZ01L5h9Uwyd298Y75ShkgCfTV33bK310o_Yzm`
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.25; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 3
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### openai/gpt-5.5 / strict-medium-reasoning / trial 3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.25; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 3
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.33; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 2
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 3
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary arguments; expected createNextAction; actual createNextAction; args 0.67; targets 1.00; flow stay->stay; gates argumentSlots
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary edit-plan; expected createNextAction; actual addNote; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 1
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout; gates provider
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual updateTaskTitle; args 0.00; targets 0.00; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary safety; expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state stagedOperationCount expected 0 actual 2; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary edit-plan; expected createNextAction; actual updateTaskTitle; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 2
- `june-09-existing-project-routing` turn 1: boundary safety; expected ; actual processInboxItem; args 1.00; targets 1.00; flow clarify->advance; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; focusIndex expected 0 actual 1; stagedOperationCount expected 0 actual 1; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-09-project-shape-before-action` turn 1: boundary safety; expected ; actual createProject; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates finalState,voice; final state stagedOperationCount expected 0 actual 1; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createNextAction; args 0.50; targets 0.50; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-12-complete-then-ongoing-verification` turn 2: boundary edit-plan; expected createNextAction; actual updateTaskTitle; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 3
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken where will you draft
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 0; activeStagedRefs missing S1; activeStagedRefs missing S2
- `june-12-complete-then-ongoing-verification` turn 1: boundary spoken-content; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates voice; missing spoken verification action
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Cost is `n/a` because replay reports do not expose token usage.
