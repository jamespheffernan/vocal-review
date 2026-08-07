# OpenRouter Provider Matrix

Generated: 2026-06-19T13:58:02Z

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
| `openai/gpt-5.5` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.93 | 1.00 | 0/1 | 0/1 | 3 | 51 |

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
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 40/43 | 40/43 | 1/1 | 40/42 | 1 | 3 | 0.95 | 0.95 | 0.94 | 0.95 | 14.2 | 3 | 51 | 176.5 | n/a | missingContent |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 17.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 8.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 2 | 0.67 | 0.67 | 0.50 | 0.67 | 13.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 3/3 | 1 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 35.5 | n/a | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.5 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.8 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.5 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `arguments` | 1 |
| `edit-plan` | 1 |
| `provider` | 1 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-single-action-routing` turn 2: boundary edit-plan; expected markTaskDone; actual none; args 0.00; targets 0.00; flow advance->stay; gates toolPlan,argumentSlots,targetBinding,finalState,flow; final state subStep expected awaitingDecision actual clarifying; focusIndex expected 1 actual 0; stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1
- `june-09-single-action-routing` turn 3: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-09-project-shape-before-action` turn 4: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `openai/gpt-5.5`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781877428-WeahlvVElgamrxm5VcLj","object":"chat.completion","created":1781877428,"model":"openai/gpt-5.5-20260423","provider":"OpenAI","system_fingerprint":null,"service_tier":"default","choices":[{"index":0,"logprobs":null,"finish_reason":"length","native_finish_reason":"max_output_tokens","message":{"role":"assistant","content":null,"refusal":null,"reasoning_details":[{"type":"reasoning.encrypted","data":"gAAAAABqNUrBqZUWdqjO8ePVyn4lRfz1QPjkW9qNxSpFmgsRXJnc5cxMta22pbz6DJj1KZDAKgcGmYh4cnoZwlq9r5HANQRqST1mi92NTkj0pC7qyc6Rqqd7Ij4RZQvfjmb3ggUCDbkygQj9Je4TpXGhAx0ywOlCRfZe_THwOVfm1Sx92vKR92xtYZzzYgzcm16cFUvWMLd1AirwtED_gQDIPPH8VWq2Z13P8p6q_V4ypfLTJSx5rvQOIgLk9aVwwCPzfNkQsMa4yw65d8GgBDCkJ3Acc7MZU1MaSDuuOq4iSK3mlSq0IwWJAjVYZxz3C8diRFBPYoex7xcnhvAJesQuoB6dPaf7XZpLG8njVu0MGrctCg4bDTl0Zo84tvMGY8TtlheKaZjQJCv97__GdotF_GVohkqKNtkAThsY7qnm_a6dxucVGZmUSMjJtWsxBAcVoC3a1bqSoJNyNisXt5G_J_iC2490s08Qn26uZpH9XI6zLJ-81SUKKtcAEN5zvJqF8vGX-cLlNQWo4XfoCP4WXboE8p7lbX-TOYQIs79kTP86zfm-jXYdzBF0Ka7mWPZJBF8TkBXylHjbRqHXQuRj1_Ul8clNZC5yXqfbqmxrjcmsCpf4nEa-acbcq0r-Pd9AV3lKymbSr66efJbbs1-fqz17en9h_cUb-3aX_t-2lWvi5hRpyZiBGNXjGMUB27M6E4evk0syZEfxsOvPWAZ_1adNfwRNK-0pQx6T7plvhmmPEFZVCfKTELi8PbeE29bUG3neoy`

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
