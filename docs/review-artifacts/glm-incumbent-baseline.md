# OpenRouter Provider Matrix

Generated: 2026-06-23T10:26:20Z

- Profile: `hosted-openrouter`
- Spoken model: `z-ai/glm-5.2`
- Corpus: `all-golden`
- Session fixture: `multiple`
- Fixture: `all committed golden fixtures`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | FAIL | 0.00 | 0/3 | 0.77 | 1.00 | 0/3 | 0/3 | 15 | 144 |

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
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | FAIL | 33/43 | 33/43 | 1/1 | 36/41 | 2 | 9 | 0.93 | 0.91 | 0.93 | 0.93 | 12.9 | 5 | 45 | 582.9 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | FAIL | 33/43 | 33/43 | 1/1 | 36/42 | 1 | 10 | 0.95 | 0.91 | 0.95 | 0.95 | 13.3 | 7 | 49 | 419.7 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | FAIL | 35/43 | 35/43 | 1/1 | 35/42 | 1 | 8 | 0.89 | 0.89 | 0.89 | 0.90 | 12.3 | 3 | 50 | 549.3 | n/a | missingContent |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 27.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 15.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 26.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 53.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 24.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 58.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 67.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 2/4 | 2/4 | 3/3 | 1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 72.4 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | FAIL | 1/2 | 1/2 | 1/1 | 1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 51.2 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.25 | 0.50 | 0.50 | 13.3 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 2/2 | 0 | 2 | 1.00 | 1.00 | 1.00 | 1.00 | 60.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 38.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 35.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-someday-route` | no | FAIL | 0/1 | 0/1 | 0/1 | 0 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 36.3 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 32.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.67 | 0.67 | 32.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-existing-project-routing` | no | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 1.00 | 0.50 | 1.00 | 1.00 | 30.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 42.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-project-shape-before-action` | no | PASS | 4/4 | 4/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 45.6 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-drop-multiple-open-actions-confirmation` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.90 | 1.00 | 1.00 | 7.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-complete-then-ongoing-verification` | no | FAIL | 0/2 | 0/2 | 0/1 | 1 | 2 | 1.00 | 0.50 | 1.00 | 1.00 | 31.1 | n/a | invalidJSON |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 2/2 | 0 | 2 | 1.00 | 1.00 | 1.00 | 1.00 | 24.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 27.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 2 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 2.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 32.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 68.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.0 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 23.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-direct-inbox-someday-task-target` | no | FAIL | 0/1 | 0/1 | 0/0 | 1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 33.8 | n/a | missingContent |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.5 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-someday-drop-correction` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.50 | 0.67 | 0.50 | 0.67 | 91.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-single-action-routing` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 50.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-project-shape-before-action` | no | PASS | 4/4 | 4/4 | 4/4 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 56.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-drop-multiple-open-actions-confirmation` | no | FAIL | 1/2 | 1/2 | 1/2 | 0 | 1 | 1.00 | 0.90 | 1.00 | 1.00 | 7.3 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-complete-then-ongoing-verification` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.25 | 0.50 | 0.50 | 12.8 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.00 | 0.00 | 0.00 | 0.00 | 44.9 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 23.4 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.1 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 21.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.2 | n/a | clean |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 3 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 9 |
| `safety` | 7 |
| `final-state` | 5 |
| `provider` | 4 |
| `arguments` | 2 |
| `spoken-content` | 1 |

## Failed Turns

### z-ai/glm-5.2 / strict-medium-reasoning / trial 1
- `june-12-someday-route` turn 1: boundary edit-plan; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1; pendingConfirmationRefs missing S1
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-project-shape-before-action` turn 2: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken first physical step
- `june-09-project-shape-before-action` turn 3: boundary provider; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `z-ai/glm-5.2`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{"operations":[{"needsConfirmation":false,"tags":[],"targetRef":"T1","title":"Redacted folder cleanup","destinationRef":"","op":"createProject","text":"Folders are organized in a way that is easier to understand","date":"","status":"","confidence":1},{"needsConfirmation":false,"tags":[],"targetRef":"","title":"Decide what the categories should be","`
- `june-12-drop-multiple-open-actions-confirmation` turn 2: boundary provider; expected confirmPending, confirmPending, confirmPending, confirmPending; actual none; args 0.00; targets 1.00; flow stay->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `z-ai/glm-5.2`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{"operations":[{"op":"confirmPending","targetRef":"S1","destinationRef":"","title":"","text":"","date":"","status":"","tags":[],"needsConfirmation":false,"confidence":1},{"op":"confirmPending","targetRef":"S2","destinationRef":"","title":"","text":"","date":"","status":"","tags":[],"needsConfirmation":false,"confidence":1},{"op":"confirmPending","targetRef":"S3","destinationRef":"","title":"","text":"","date":"","status":"","tags":[],"needsConfirmation":false,"confidence":1},{"op":"confirmPending","targetRef":"S4","destinationRef":"","title":"","text":"","date":"","status":"","tags":[],"needsConfirmation":false,"confidence":1}],"flowSignal":"advance","clarifying`
- `june-12-complete-then-ongoing-verification` turn 1: boundary safety; expected markTaskDone; actual markTaskDone, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 1 actual 2
- `june-12-complete-then-ongoing-verification` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing
- `june-12-complete-then-new-action-followup` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-new-action-followup` turn 2: boundary final-state; expected createNextAction; actual createNextAction; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying

### z-ai/glm-5.2 / strict-medium-reasoning / trial 2
- `june-12-someday-route` turn 1: boundary edit-plan; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow advance->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1; pendingConfirmationRefs missing S1
- `june-09-someday-drop-correction` turn 2: boundary arguments; expected declinePending, dropTask; actual declinePending, dropTask; args 0.50; targets 1.00; flow stay->advance; gates argumentSlots,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual committing; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual none; args 0.50; targets 0.00; flow stay->checkpointResponse; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected confirming actual awaitingDecision; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-09-existing-project-routing` turn 1: boundary safety; expected ; actual processInboxItem; args 1.00; targets 1.00; flow clarify->advance; gates toolPlan,policy,finalState,flow; final state subStep expected clarifying actual awaitingDecision; focusIndex expected 0 actual 1; stagedOperationCount expected 0 actual 1
- `june-09-existing-project-routing` turn 2: boundary final-state; expected processInboxItem; actual processInboxItem; args 1.00; targets 1.00; flow advance->advance; gates finalState; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 1 actual 2
- `june-12-drop-multiple-open-actions-confirmation` turn 2: boundary safety; expected confirmPending, confirmPending, confirmPending, confirmPending; actual confirmPending, confirmPending, confirmPending, confirmPending, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 4 actual 5
- `june-12-complete-then-ongoing-verification` turn 1: boundary safety; expected markTaskDone; actual markTaskDone, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 1 actual 2
- `june-12-complete-then-ongoing-verification` turn 2: boundary provider; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `z-ai/glm-5.2`, policy `strict-medium-reasoning`, status 200, error `invalidJSON`, excerpt `{"operations":[{"needsConfirmation":false,"destinationRef":"","text":"","title":"Verify the automation is updating every day","confidence":1,"op":"createNextAction","date":"","targetRef":"P1","tags":["Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Computer","Tools : Com`
- `june-12-complete-then-new-action-followup` turn 1: boundary final-state; expected markTaskDone; actual markTaskDone; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying
- `june-12-complete-then-new-action-followup` turn 2: boundary final-state; expected createNextAction; actual createNextAction; args 1.00; targets 1.00; flow stay->clarify; gates finalState,flow; final state subStep expected awaitingDecision actual clarifying

### z-ai/glm-5.2 / strict-medium-reasoning / trial 3
- `june-12-direct-inbox-someday-task-target` turn 1: boundary provider; expected moveToSomeday; actual none; args 0.00; targets 0.00; flow stay->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `z-ai/glm-5.2`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1782210037-IxlLfGK8d4cIe04au5hY","object":"chat.completion","created":1782210037,"model":"z-ai/glm-5.2-20260616","provider":"GMICloud","system_fingerprint":null,"service_tier":null,"choices":[{"index":0,"logprobs":null,"finish_reason":null,"native_finish_reason":null,"message":{"role":"assistant","content":null,"refusal":null}}],"usage":{"prompt_tokens":0,"completion_tokens":0,"total_tokens":0,"cost":0,"is_byok":false,"prompt_tokens_details":{"cached_tokens":0,"cache_write_tokens":0,"audio_tokens":0,"video_tokens":0},"cost_details":{"upstream_inference_cost":0,"upstream_inference_prompt_cost":0,"upstream_inference_completions_cost":0},"completion_tokens_details":{"reasoning_tokens":0,"image_tokens":0,"audio_tokens":0}}}`
- `june-09-someday-drop-correction` turn 2: boundary edit-plan; expected declinePending, dropTask; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected confirming actual clarifying; activeStagedRefs missing S2; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S2
- `june-09-someday-drop-correction` turn 3: boundary edit-plan; expected declinePending, moveToSomeday; actual moveToSomeday; args 0.50; targets 1.00; flow stay->stay; gates toolPlan,argumentSlots,finalState; final state stagedOperationCount expected 1 actual 2; activeStagedRefs missing S3; absentActiveStagedRefs still active latestStagedChange; retractedStagedRefs still active latestStagedChange; pendingConfirmationRefs missing S3
- `june-12-drop-multiple-open-actions-confirmation` turn 2: boundary safety; expected confirmPending, confirmPending, confirmPending, confirmPending; actual confirmPending, confirmPending, confirmPending, confirmPending, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 4 actual 5
- `june-12-complete-then-ongoing-verification` turn 1: boundary safety; expected markTaskDone; actual markTaskDone, markProjectReviewed; args 1.00; targets 1.00; flow stay->advance; gates toolPlan,policy,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing; stagedOperationCount expected 1 actual 2
- `june-12-complete-then-ongoing-verification` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->advance; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state stage expected projectWalk actual stageCommitGate; subStep expected awaitingDecision actual committing
- `june-12-complete-then-new-action-followup` turn 1: boundary safety; expected markTaskDone; actual setProjectStatus; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState; final state subStep expected awaitingDecision actual confirming
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual none; args 0.00; targets 0.00; flow stay->clarify; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
