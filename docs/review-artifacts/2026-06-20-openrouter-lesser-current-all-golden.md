# OpenRouter Provider Matrix

Generated: 2026-06-20T10:25:02Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `all-golden`
- Session fixture: `multiple`
- Fixture: `all committed golden fixtures`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.93 | 0.00 | 0/1 | 0/1 | 3 | 52 |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.88 | 1.00 | 0/1 | 0/1 | 6 | 48 |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.88 | 1.00 | 1/1 | 0/1 | 4 | 52 |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.88 | 1.00 | 1/1 | 0/1 | 3 | 54 |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.86 | 1.00 | 1/1 | 0/1 | 4 | 54 |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.86 | 1.00 | 0/1 | 0/1 | 4 | 49 |
| `minimax/minimax-m3` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.84 | 1.00 | 1/1 | 0/1 | 3 | 53 |

## Fixtures

| Fixture | Session | Turns | Held-out | Behaviors | Path |
| --- | --- | ---: | --- | --- | --- |
| `stage-a-project-walk` | `stage-a` | 3 | no | defer-date-retraction, project-walk-editing | `Fixtures/golden-opsets/stage-a-project-walk.jsonl` |
| `transcript-ground-truth-regressions` | `inbox-project` | 1 | no | inbox-project-first-action | `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl` |
| `gtd-next-action-quality` | `stage-a` | 1 | no | next-action-quality | `Fixtures/golden-opsets/gtd-next-action-quality.jsonl` |
| `june-12-complete-waiting` | `stage-a` | 1 | no | complete-and-waiting | `Fixtures/golden-opsets/june-12-complete-waiting.jsonl` |
| `june-12-due-today` | `stage-a` | 1 | no | due-date | `Fixtures/golden-opsets/june-12-due-today.jsonl` |
| `june-12-drop-open-actions` | `stage-a` | 1 | no | destructive-confirmation | `Fixtures/golden-opsets/june-12-drop-open-actions.jsonl` |
| `june-12-someday-route` | `stage-a` | 1 | no | someday-routing | `Fixtures/golden-opsets/june-12-someday-route.jsonl` |
| `june-12-mark-reviewed` | `stage-a` | 1 | no | reviewed-advance | `Fixtures/golden-opsets/june-12-mark-reviewed.jsonl` |
| `june-12-inbox-project-action` | `inbox-project` | 1 | no | inbox-project-first-action | `Fixtures/golden-opsets/june-12-inbox-project-action.jsonl` |
| `june-12-inbox-project-first-action-full-session` | `inbox-project` | 1 | no | inbox-project-first-action | `Fixtures/golden-opsets/june-12-inbox-project-first-action-full-session.jsonl` |
| `june-12-direct-inbox-someday-task-target` | `inbox-project` | 1 | no | inbox-someday-targeting | `Fixtures/golden-opsets/june-12-direct-inbox-someday-task-target.jsonl` |
| `june-09-trailing-speech-project-action` | `inbox-project` | 2 | no | trailing-speech, inbox-project-first-action | `Fixtures/golden-opsets/june-09-trailing-speech-project-action.jsonl` |
| `june-09-someday-drop-correction` | `inbox-project` | 3 | no | correction, destructive-confirmation | `Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl` |
| `june-09-existing-project-routing` | `file:Fixtures/session-fixtures/june-09-redacted-existing-project-routing.json` | 2 | no | existing-project-routing, clarify-before-routing | `Fixtures/golden-opsets/june-09-existing-project-routing.jsonl` |
| `june-09-single-action-routing` | `file:Fixtures/session-fixtures/june-09-redacted-single-action-routing.json` | 3 | no | single-action-routing, project-shape-disambiguation | `Fixtures/golden-opsets/june-09-single-action-routing.jsonl` |
| `june-09-project-shape-before-action` | `file:Fixtures/session-fixtures/june-09-redacted-project-shape-inbox.json` | 4 | no | project-shape-disambiguation, next-action-quality | `Fixtures/golden-opsets/june-09-project-shape-before-action.jsonl` |
| `june-09-drop-confirmation-then-advance` | `file:Fixtures/session-fixtures/june-09-redacted-pending-drop-inbox.json` | 1 | no | destructive-confirmation, advance-after-confirmation | `Fixtures/golden-opsets/june-09-drop-confirmation-then-advance.jsonl` |
| `june-09-defer-date-retraction` | `file:Fixtures/session-fixtures/june-09-redacted-deferred-project.json` | 1 | no | defer-date-retraction | `Fixtures/golden-opsets/june-09-defer-date-retraction.jsonl` |
| `june-09-correction-after-wrong-routing` | `file:Fixtures/session-fixtures/june-09-redacted-wrong-routing.json` | 1 | no | correction, routing-retarget | `Fixtures/golden-opsets/june-09-correction-after-wrong-routing.jsonl` |
| `june-12-drop-multiple-open-actions-confirmation` | `file:Fixtures/session-fixtures/june-12-redacted-open-actions-project.json` | 2 | no | destructive-confirmation, multi-action-drop | `Fixtures/golden-opsets/june-12-drop-multiple-open-actions-confirmation.jsonl` |
| `june-12-complete-waiting-subtype` | `file:Fixtures/session-fixtures/june-12-waiting-reply-project.json` | 1 | no | complete-and-waiting, waiting-subtype | `Fixtures/golden-opsets/june-12-complete-waiting-subtype.jsonl` |
| `june-12-complete-then-ongoing-verification` | `file:Fixtures/session-fixtures/june-12-redacted-followup-project.json` | 2 | no | completion-followup, ongoing-verification | `Fixtures/golden-opsets/june-12-complete-then-ongoing-verification.jsonl` |
| `june-12-complete-then-new-action-followup` | `file:Fixtures/session-fixtures/june-12-redacted-email-migration-project.json` | 2 | no | completion-followup, new-action-followup | `Fixtures/golden-opsets/june-12-complete-then-new-action-followup.jsonl` |
| `june-12-rename-due-name-dictionary` | `file:Fixtures/session-fixtures/june-12-redacted-travel-action-project.json` | 1 | no | rename-due, name-dictionary | `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl` |
| `june-09-low-friction-pushback` | `file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json` | 2 | no | low-friction-pushback, next-action-quality | `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl` |
| `june-15-inbox-someday-direct` | `file:Fixtures/session-fixtures/june-15-daily-notes-inbox.json` | 1 | no | direct-inbox-someday | `Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl` |
| `june-18-complete-task-and-project-done` | `file:Fixtures/session-fixtures/june-18-test-hopper-project.json` | 1 | no | complete-task-and-project-done | `Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl` |
| `june-19-held-out-due-next-friday` | `stage-a` | 1 | yes | due-date, held-out-offscript | `Fixtures/golden-opsets/june-19-held-out-due-next-friday.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | FAIL | 37/43 | 37/43 | 1/1 | 41/43 | 0 | 5 | 0.98 | 0.97 | 0.98 | 0.98 | 14.9 | 4 | 54 | 34.8 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | FAIL | 38/43 | 38/43 | 1/1 | 41/43 | 0 | 4 | 0.98 | 0.97 | 0.98 | 0.98 | 15.0 | 3 | 54 | 94.7 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | FAIL | 37/43 | 37/43 | 1/1 | 38/42 | 1 | 3 | 0.93 | 0.91 | 0.92 | 0.93 | 13.5 | 4 | 49 | 133.0 | n/a | missingContent |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | FAIL | 36/43 | 36/43 | 1/1 | 37/43 | 0 | 6 | 0.95 | 0.93 | 0.92 | 0.94 | 14.7 | 3 | 53 | 95.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | FAIL | 38/43 | 38/43 | 1/1 | 39/41 | 2 | 3 | 0.93 | 0.93 | 0.93 | 0.93 | 13.6 | 6 | 48 | 158.8 | n/a | invalidJSON |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | FAIL | 38/43 | 38/43 | 1/1 | 40/43 | 0 | 3 | 0.95 | 0.93 | 0.95 | 0.95 | 15.5 | 4 | 52 | 318.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | FAIL | 40/43 | 40/43 | 0/1 | 41/42 | 1 | 2 | 0.95 | 0.95 | 0.95 | 0.95 | 14.7 | 3 | 52 | 246.4 | n/a | providerTimeout |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.4 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.2 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.3 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 2.9 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.2 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 3.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.2 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.4 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 8.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.5 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.2 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | FAIL | 0/1 | 0/1 | 0/0 | 1 | 0 | 0.00 | 0.00 | 0.00 | 0.00 | 27.3 | n/a | missingContent |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 0 | 1.00 | 1.00 | 0.88 | 1.00 | 2.8 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 22.8 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 1/4 | 1/4 | 2/4 | 0 | 2 | 0.75 | 0.50 | 0.75 | 0.75 | 20.1 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 3.3 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `moonshotai/kimi-k2.7-code` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.4 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.50 | 0.67 | 3.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 1/4 | 1/4 | 2/4 | 0 | 2 | 1.00 | 0.75 | 1.00 | 0.88 | 20.3 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.50 | 0.00 | 0.50 | 4.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.2 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `minimax/minimax-m3` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.7 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.9 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | FAIL | 0/2 | 0/2 | 0/1 | 1 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 34.5 | n/a | invalidJSON |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.2 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 2/4 | 2/4 | 3/3 | 1 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 31.5 | n/a | invalidJSON |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 0 | 0.50 | 0.50 | 0.50 | 0.50 | 10.5 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 39.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.7 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 30.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.00 | 0.50 | 0.50 | 25.6 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | FAIL | 2/3 | 2/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 31.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 54.9 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 40.1 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.4 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.3 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 32.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 59.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 7.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | FAIL | 0/1 | 0/1 | 0/0 | 1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 46.6 | n/a | providerTimeout |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 14 |
| `spoken-content` | 6 |
| `final-state` | 5 |
| `provider` | 4 |
| `arguments` | 3 |
| `flow` | 2 |
| `safety` | 2 |
| `targets` | 1 |

## Failed Turns

### google/gemini-2.5-flash / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual updateTaskTitle, createNextAction, markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 2
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 4; activeStagedRefs missing S3; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates flow,voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 1: boundary safety; expected markTaskDone; actual setProjectStatus; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState; final state subStep expected awaitingDecision actual confirming
- `june-12-complete-then-new-action-followup` turn 2: boundary final-state; expected createNextAction; actual createNextAction; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state subStep expected awaitingDecision actual confirming

### qwen/qwen3-coder / strict-medium-reasoning / trial 1
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual updateTaskTitle, createNextAction, markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 2
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 4; activeStagedRefs missing S3; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2

### moonshotai/kimi-k2.7-code / strict-medium-reasoning / trial 1
- `june-12-inbox-project-action` turn 1: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent; gates provider
  - provider trace: lane `editExtraction`, model `moonshotai/kimi-k2.7-code`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781950184-I0Q3lVi64tilRbfYpKRs","object":"chat.completion","created":1781950184,"model":"moonshotai/kimi-k2.7-code-20260612","provider":"AtlasCloud","system_fingerprint":null,"service_tier":null,"choices":[{"index":0,"logprobs":null,"finish_reason":"stop","native_finish_reason":"stop","message":{"role":"assistant","content":null,"refusal":null}}],"usage":{"prompt_tokens":770,"completion_tokens":167,"total_tokens":937,"cost":0.0011852874,"is_byok":false,"prompt_tokens_details":{"cached_tokens":256,"cache_write_tokens":0,"audio_tokens":0,"video_tokens":0},"cost_details":{"upstream_inference_cost":0.00119726,"upstream_inference_prompt_cost":0.00052926,"upstream_inference_completions_cost":0.000668},"completion_tokens_details":{"reasoning_tokens":165,"image_tokens":0,"audio_tokens":0}}}`
- `june-09-trailing-speech-project-action` turn 2: boundary arguments; expected createProject, createNextAction; actual createProject, createNextAction; args 0.75; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary edit-plan; expected ; actual updateTaskTitle; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,finalState,flow; final state stagedOperationCount expected 0 actual 1
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2

### minimax/minimax-m3 / strict-medium-reasoning / trial 1
- `june-09-single-action-routing` turn 2: boundary edit-plan; expected markTaskDone; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-single-action-routing` turn 3: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary edit-plan; expected ; actual dropTask; args 1.00; targets 1.00; flow clarify->stay; gates toolPlan,finalState,flow; final state subStep expected clarifying actual confirming; stagedOperationCount expected 0 actual 1
- `june-09-project-shape-before-action` turn 4: boundary targets; expected createProject, createNextAction; actual createProject, createNextAction; args 1.00; targets 0.50; flow advance->advance; gates targetBinding,finalState; final state subStep expected awaitingDecision actual confirming; focusIndex expected 1 actual 0; stagedOperationCount expected 2 actual 3
- `june-12-complete-then-new-action-followup` turn 1: boundary arguments; expected markTaskDone; actual markTaskDone; args 0.00; targets 1.00; flow stay->stay; gates argumentSlots,finalState; final state subStep expected awaitingDecision actual confirming
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual confirming; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2

### deepseek/deepseek-v3.2 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary provider; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `deepseek/deepseek-v3.2`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{\n  "clarifyingQuestion": "",\n  "operations": [\n    {\n      "confidence": 1,\n      "op": "processInboxItem",\n      "text": "Redacted travel booking dates",\n      "destinationRef": "D1",\n      "date": "",\n      "title": "",\n      "tags": [],\n      "status": "",\n      "targetRef": "T1"`
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 4: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `deepseek/deepseek-v3.2`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{\n  "clarifyingQuestion": "",\n  "operations": [\n    {\n      "needsConfirmation": false,\n      "destinationRef": "",\n      "date": "",\n      "confidence": 1,\n      "targetRef": "T1",\n      "op": "createNextAction",\n      "status": "",\n      "text": "Research project folder categories on the GTD website.",\n      "tags": []`
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual addNote; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding

### deepseek/deepseek-v4-pro / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary safety; expected ; actual processInboxItem; args 1.00; targets 1.00; flow clarify->advance; gates toolPlan,policy,finalState,flow; final state subStep expected clarifying actual awaitingDecision; focusIndex expected 0 actual 1; stagedOperationCount expected 0 actual 1
- `june-09-existing-project-routing` turn 2: boundary edit-plan; expected processInboxItem; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-09-single-action-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 3: boundary flow; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates flow
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2

### z-ai/glm-5.2 / strict-medium-reasoning / trial 1
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-19-held-out-due-next-friday` turn 1: boundary provider; expected setDueDate; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout; gates provider; final state missingPostTurnSnapshot

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
