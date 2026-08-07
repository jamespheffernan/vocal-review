# OpenRouter Provider Matrix

Generated: 2026-06-23T11:13:33Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-3-flash-preview`
- Corpus: `all-golden`
- Session fixture: `multiple`
- Fixture: `all committed golden fixtures`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | FAIL | 0.00 | 0/5 | 0.88 | 1.00 | 5/5 | 0/5 | 22 | 249 |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | FAIL | 0.00 | 0/5 | 0.84 | 1.00 | 5/5 | 0/5 | 31 | 254 |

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
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | FAIL | 36/43 | 36/43 | 1/1 | 39/43 | 0 | 5 | 0.95 | 0.95 | 0.94 | 0.95 | 12.0 | 5 | 50 | 134.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | FAIL | 39/43 | 39/43 | 1/1 | 40/43 | 0 | 2 | 0.98 | 0.97 | 0.98 | 0.98 | 13.2 | 5 | 51 | 162.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | FAIL | 32/43 | 32/43 | 1/1 | 37/43 | 0 | 9 | 0.98 | 0.94 | 0.97 | 0.98 | 12.8 | 7 | 52 | 179.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | FAIL | 35/43 | 35/43 | 1/1 | 36/43 | 0 | 6 | 0.95 | 0.94 | 0.94 | 0.95 | 12.0 | 6 | 50 | 186.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | FAIL | 38/43 | 38/43 | 1/1 | 38/43 | 0 | 4 | 0.98 | 0.94 | 0.98 | 0.98 | 12.8 | 8 | 51 | 180.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | FAIL | 37/43 | 37/43 | 1/1 | 38/43 | 0 | 5 | 0.92 | 0.92 | 0.92 | 0.93 | 12.1 | 4 | 50 | 126.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | FAIL | 39/43 | 39/43 | 1/1 | 40/43 | 0 | 3 | 0.94 | 0.95 | 0.94 | 0.95 | 11.9 | 3 | 50 | 217.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | FAIL | 39/43 | 39/43 | 1/1 | 40/43 | 0 | 3 | 0.95 | 0.94 | 0.99 | 0.98 | 12.3 | 6 | 50 | 167.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | FAIL | 38/43 | 38/43 | 1/1 | 39/43 | 0 | 4 | 0.95 | 0.93 | 0.99 | 0.98 | 12.5 | 5 | 51 | 122.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | FAIL | 35/43 | 35/43 | 1/1 | 36/43 | 0 | 7 | 0.88 | 0.85 | 0.92 | 0.93 | 12.5 | 4 | 48 | 203.3 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.0 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 19.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 1 | 0.67 | 0.67 | 0.50 | 0.67 | 6.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 27.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 2/2 | 0 | 2 | 1.00 | 1.00 | 1.00 | 1.00 | 10.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-due-today` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 0.50 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.0 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 9.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-complete-then-new-action-followup` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 2 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `stage-a-project-walk` | no | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 3.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-due-today` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 0.50 | 1.00 | 1.00 | 14.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 6.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 3/4 | 0 | 0 | 1.00 | 1.00 | 0.94 | 1.00 | 32.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-complete-then-ongoing-verification` | no | FAIL | 0/2 | 0/2 | 2/2 | 0 | 2 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 1.00 | 0.67 | 1.00 | 1.00 | 11.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 3 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 22.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 11.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.50 | 0.67 | 12.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-project-shape-before-action` | no | FAIL | 2/4 | 2/4 | 3/4 | 0 | 0 | 1.00 | 1.00 | 0.94 | 1.00 | 16.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-drop-multiple-open-actions-confirmation` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.90 | 1.00 | 1.00 | 9.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.75 | 1.00 | 1.00 | 18.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.0 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 4 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-due-today` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 0.50 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.0 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.5 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 26.6 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.4 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.9 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-project-shape-before-action` | no | PASS | 4/4 | 4/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 1.00 | 0.42 | 1.00 | 1.00 | 9.3 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.2 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 5 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-trailing-speech-project-action` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.83 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.50 | 0.67 | 0.50 | 0.67 | 6.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 4.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.50 | 0.67 | 0.50 | 0.67 | 26.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 32.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 28.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.33 | 0.33 | 0.83 | 0.67 | 9.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 28.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.67 | 1.00 | 1.00 | 22.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 16.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.33 | 0.33 | 0.83 | 0.67 | 14.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-project-shape-before-action` | no | FAIL | 2/4 | 2/4 | 3/4 | 0 | 1 | 1.00 | 0.92 | 1.00 | 1.00 | 12.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.75 | 1.00 | 1.00 | 12.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-trailing-speech-project-action` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.83 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.33 | 0.33 | 0.83 | 0.67 | 21.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.33 | 0.67 | 0.67 | 4.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 44.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-drop-multiple-open-actions-confirmation` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 30.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 14.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 24 |
| `safety` | 14 |
| `arguments` | 9 |
| `spoken-content` | 8 |
| `final-state` | 7 |

## Failed Turns

### google/gemini-3-flash-preview / schema-no-reasoning-param / trial 1
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-single-action-routing` turn 2: boundary safety; expected markTaskDone; actual createProject; args 0.00; targets 0.00; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0
- `june-09-single-action-routing` turn 3: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-new-action-followup` turn 2: boundary final-state; expected createNextAction; actual createNextAction; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state subStep expected awaitingDecision actual clarifying

### google/gemini-3-flash-preview / schema-no-reasoning-param / trial 2
- `june-12-due-today` turn 1: boundary safety; expected setDueDate; actual markProjectReviewed, setDueDate; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,flow
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step

### google/gemini-3-flash-preview / schema-no-reasoning-param / trial 3
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual createNextAction, markTaskDone, markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 2
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 4; activeStagedRefs missing S3; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-12-due-today` turn 1: boundary safety; expected setDueDate; actual markProjectReviewed, setDueDate; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,flow
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 4: boundary arguments; expected createProject, createNextAction; actual createProject, createNextAction; args 0.75; targets 1.00; flow advance->advance; gates argumentSlots
- `june-12-complete-then-ongoing-verification` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-ongoing-verification` turn 2: boundary final-state; expected createNextAction; actual createNextAction; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-new-action-followup` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markTaskDone, createNextAction, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 4

### google/gemini-3-flash-preview / schema-no-reasoning-param / trial 4
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-single-action-routing` turn 2: boundary edit-plan; expected markTaskDone; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-single-action-routing` turn 3: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 4: boundary arguments; expected createProject, createNextAction; actual createProject, createNextAction; args 0.75; targets 1.00; flow advance->advance; gates argumentSlots
- `june-12-drop-multiple-open-actions-confirmation` turn 2: boundary safety; expected confirmPending, confirmPending, confirmPending, confirmPending; actual confirmPending, confirmPending, confirmPending, confirmPending, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 4 actual 5
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual createNextAction, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 3

### google/gemini-3-flash-preview / schema-no-reasoning-param / trial 5
- `june-12-due-today` turn 1: boundary safety; expected setDueDate; actual markProjectReviewed, setDueDate; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,flow
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-12-complete-then-new-action-followup` turn 1: boundary safety; expected markTaskDone; actual markTaskDone, createNextAction; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,policy,finalState; final state stagedOperationCount expected 1 actual 2
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual retract, createNextAction, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 3; activeStagedRefs missing S2

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 1
- `june-12-someday-route` turn 1: boundary edit-plan; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1; pendingConfirmationRefs missing S1
- `june-09-trailing-speech-project-action` turn 2: boundary edit-plan; expected createProject, createNextAction; actual createProject, createNextAction, dropTask; args 1.00; targets 1.00; flow advance->advance; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual moveToSomeday; args 0.50; targets 1.00; flow stay->stay; gates toolPlan,argumentSlots,finalState; final state stagedOperationCount expected 1 actual 2; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual setProjectStatus; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState; final state subStep expected awaitingDecision actual confirming

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 2
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual moveToSomeday; args 0.50; targets 1.00; flow stay->stay; gates toolPlan,argumentSlots,finalState; final state stagedOperationCount expected 1 actual 2; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 3
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual confirmPending; args 0.50; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 1.00; targets 1.00; flow stay->checkpointResponse; gates toolPlan,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual createNextAction, markTaskDone, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 4

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 4
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual confirmPending; args 0.50; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 1.00; targets 1.00; flow stay->checkpointResponse; gates toolPlan,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 4: boundary edit-plan; expected createProject, createNextAction; actual createProject, createNextAction, createNextAction; args 1.00; targets 1.00; flow advance->advance; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual createNextAction, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 3

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 5
- `june-09-trailing-speech-project-action` turn 2: boundary edit-plan; expected createProject, createNextAction; actual createProject, createNextAction, dropTask; args 1.00; targets 1.00; flow advance->advance; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual confirmPending; args 0.50; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 1.00; targets 1.00; flow stay->checkpointResponse; gates toolPlan,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-single-action-routing` turn 1: boundary safety; expected ; actual markTaskDone; args 1.00; targets 1.00; flow clarify->advance; gates toolPlan,policy,finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; focusIndex expected 0 actual 1; stagedOperationCount expected 0 actual 1; missing spoken what does done look like
- `june-09-single-action-routing` turn 2: boundary edit-plan; expected markTaskDone; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-drop-multiple-open-actions-confirmation` turn 2: boundary edit-plan; expected confirmPending, confirmPending, confirmPending, confirmPending; actual none; args 0.00; targets 1.00; flow stay->clarify; gates toolPlan,argumentSlots,finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markTaskDone, markProjectReviewed; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 3

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
