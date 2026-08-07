# OpenRouter Provider Matrix

Generated: 2026-06-23T11:28:20Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-3.1-flash-lite`
- Corpus: `all-golden`
- Session fixture: `multiple`
- Fixture: `all committed golden fixtures`
- Deterministic policy mode: `enabled`
- Hosted gate: median semantic >= 0.80, provider-clean trials >= 0.80, held-out within 0.05 (perfect-trial pass@k reported for diagnostics)

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | PASS | 0.00 | 0/5 | 0.88 | 1.00 | 5/5 | 0/5 | 23 | 258 |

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
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | FAIL | 37/43 | 37/43 | 1/1 | 38/43 | 0 | 4 | 0.93 | 0.91 | 0.97 | 0.95 | 12.7 | 5 | 52 | 55.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | FAIL | 38/43 | 38/43 | 1/1 | 39/43 | 0 | 3 | 0.93 | 0.92 | 0.97 | 0.95 | 12.8 | 5 | 51 | 52.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | FAIL | 38/43 | 38/43 | 1/1 | 40/43 | 0 | 4 | 0.94 | 0.94 | 0.95 | 0.95 | 12.2 | 5 | 51 | 52.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | FAIL | 38/43 | 38/43 | 1/1 | 39/43 | 0 | 4 | 0.91 | 0.91 | 0.94 | 0.93 | 12.4 | 3 | 52 | 49.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | FAIL | 35/43 | 35/43 | 1/1 | 39/43 | 0 | 6 | 0.94 | 0.93 | 0.95 | 0.95 | 12.2 | 5 | 52 | 68.6 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-action` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 0.67 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-inbox-project-first-action-full-session` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 1 | 1.00 | 0.67 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.33 | 0.33 | 0.83 | 0.67 | 4.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 3.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-inbox-project-action` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 0 | 1.00 | 0.67 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.33 | 0.33 | 0.83 | 0.67 | 3.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 5.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 2 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.50 | 0.50 | 0.67 | 0.67 | 5.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-drop-multiple-open-actions-confirmation` | no | FAIL | 1/2 | 1/2 | 2/2 | 0 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 2.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 4.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 3 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.3 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.33 | 0.33 | 0.83 | 0.67 | 3.4 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.00 | 0.00 | 0.00 | 0.00 | 4.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 4 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `stage-a-project-walk` | no | FAIL | 0/3 | 0/3 | 2/3 | 0 | 3 | 1.00 | 0.89 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.50 | 0.50 | 0.67 | 0.67 | 5.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.8 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-single-action-routing` | no | FAIL | 2/3 | 2/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.6 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.5 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.9 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-complete-then-new-action-followup` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 0.50 | 0.50 | 0.50 | 0.50 | 4.0 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 1.7 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 5 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.2 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 14 |
| `safety` | 6 |
| `spoken-content` | 6 |
| `final-state` | 3 |

## Failed Turns

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 1
- `june-12-inbox-project-action` turn 1: boundary edit-plan; expected createProject, createNextAction; actual createProject, createNextAction, dropTask; args 1.00; targets 1.00; flow advance->advance; gates toolPlan
- `june-12-inbox-project-first-action-full-session` turn 1: boundary edit-plan; expected createProject, createNextAction; actual createProject, createNextAction, dropTask; args 1.00; targets 1.00; flow advance->advance; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual confirmPending; args 0.50; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 1.00; targets 1.00; flow stay->checkpointResponse; gates toolPlan,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markTaskDone, setProjectStatus; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState; final state subStep expected awaitingDecision actual confirming; stagedOperationCount expected 2 actual 3

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 2
- `june-12-inbox-project-action` turn 1: boundary edit-plan; expected createProject, createNextAction; actual createProject, createNextAction, dropTask; args 1.00; targets 1.00; flow advance->advance; gates toolPlan
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual confirmPending; args 0.50; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 1.00; targets 1.00; flow stay->checkpointResponse; gates toolPlan,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markTaskDone, markProjectReviewed; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 2 actual 3

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 3
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual confirmPending, moveToSomeday; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 1 actual 2; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-drop-multiple-open-actions-confirmation` turn 2: boundary final-state; expected confirmPending, confirmPending, confirmPending, confirmPending; actual confirmPending, confirmPending, confirmPending, confirmPending; args 1.00; targets 1.00; flow stay->wrap; gates finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual markTaskDone, applyTags; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState; final state stagedOperationCount expected 2 actual 3

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 4
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual confirmPending; args 0.50; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 1.00; targets 1.00; flow stay->checkpointResponse; gates toolPlan,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-12-complete-then-new-action-followup` turn 1: boundary safety; expected markTaskDone; actual setProjectStatus; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state subStep expected awaitingDecision actual confirming
- `june-12-complete-then-new-action-followup` turn 2: boundary safety; expected createNextAction; actual confirmPending, markProjectReviewed; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing

### google/gemini-3.1-flash-lite / schema-no-reasoning-param / trial 5
- `stage-a-project-walk` turn 1: boundary edit-plan; expected createNextAction, markTaskDone; actual createNextAction, markTaskDone, markTaskDone; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 3
- `stage-a-project-walk` turn 2: boundary final-state; expected retract; actual retract; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 1 actual 2
- `stage-a-project-walk` turn 3: boundary final-state; expected setProjectStatus, setDeferDate; actual setProjectStatus, setDeferDate; args 1.00; targets 1.00; flow stay->stay; gates finalState; final state stagedOperationCount expected 3 actual 4; activeStagedRefs missing S3; absentActiveStagedRefs still active S2; pendingConfirmationRefs missing S3
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual confirmPending, moveToSomeday; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 1 actual 2; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-single-action-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what does done look like
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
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
