# OpenRouter Provider Matrix

Generated: 2026-06-19T14:18:53Z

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
| `openai/gpt-5.5` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.88 | 1.00 | 0/1 | 0/1 | 4 | 51 |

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
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 38/43 | 38/43 | 1/1 | 38/41 | 2 | 5 | 0.93 | 0.92 | 0.92 | 0.93 | 13.7 | 4 | 51 | 250.6 | n/a | missingContent |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `transcript-ground-truth-regressions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 6.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `gtd-next-action-quality` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-due-today` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-open-actions` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-someday-route` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-mark-reviewed` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 3.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-action` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-inbox-project-first-action-full-session` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.1 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-direct-inbox-someday-task-target` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.3 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-trailing-speech-project-action` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 10.7 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-someday-drop-correction` | no | PASS | 3/3 | 3/3 | 3/3 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.2 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/2 | 1 | 2 | 0.67 | 0.67 | 0.50 | 0.67 | 34.5 | n/a | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-project-shape-before-action` | no | FAIL | 3/4 | 3/4 | 3/3 | 1 | 1 | 0.75 | 0.75 | 0.75 | 0.75 | 71.5 | n/a | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-drop-confirmation-then-advance` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-defer-date-retraction` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-correction-after-wrong-routing` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-drop-multiple-open-actions-confirmation` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-waiting-subtype` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-ongoing-verification` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 7.6 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-complete-then-new-action-followup` | no | FAIL | 0/2 | 0/2 | 0/2 | 0 | 2 | 0.50 | 0.25 | 0.50 | 0.50 | 25.9 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 9.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | PASS | 2/2 | 2/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-15-inbox-someday-direct` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.4 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-18-complete-task-and-project-done` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | n/a | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-19-held-out-due-next-friday` | yes | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 11.1 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `provider` | 2 |
| `arguments` | 1 |
| `edit-plan` | 1 |
| `safety` | 1 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-single-action-routing` turn 2: boundary provider; expected markTaskDone; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `openai/gpt-5.5`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781878589-cW3felgJAHW8B0x8NiCl","object":"chat.completion","created":1781878589,"model":"openai/gpt-5.5-20260423","provider":"OpenAI","system_fingerprint":null,"service_tier":"default","choices":[{"index":0,"logprobs":null,"finish_reason":"length","native_finish_reason":"max_output_tokens","message":{"role":"assistant","content":null,"refusal":null,"reasoning_details":[{"type":"reasoning.encrypted","data":"gAAAAABqNU9KLoVoR3MAWkguea8Se9w58Oqlo5Hd-FsdkGMU1AbPkQsLIXxSEZ8fWWBLkN-hdfMbQ-votkzbeQBj3XwxMtbS238Bf0Ee6GbGp0ToQ_QPXmrqzHhoD3qST6mUkq7_kwgTJIcgrYgj1NI8JJi6cmZCy6WVF5bxpkoz-Q0Xx4MyttuB_xsXskd9fgajC7nkoWbhMkuRbFY23cOhK27zSg3oK433B8FIXYDIERVMUmaSmv5kx-jY7UPc0lBi-GH_JL50ad5LYQRRR3ChlVRUp5jDn-LeUkWhJGMnF8ElB5859xOj30oNumauvYKJ2gm45VXJzJ6_e3c5uqhx0Bq8UF9phLr2aU55chO0x9iqKIp-hjI1Cy_LnmI6kEaqQ6jFW5PE0k6OuarQr3NdVhpOPzd4HssSklGPEJML1hq8Wu82X1NAHUUPr9e5G04a75m3-YIRDyV83FBA13hYVt0gl-TjNpbpMkYQMFD223qXjXl6J9uqZr89pNCUxQTnhnV5D1np1Sp-MVayA7aSw3SNlQiz-jsgzShitYiRdxnlW0iTDWLPA13LF_jclq_Il0KfQ1ESKm_VoPHV2COQHX7GGL7CojK3Lt8ksJHjZmuferPg7w-pINkX3U_zXkFPlAMfO8UxC7T3J5P0AYkuUb6qK101YQT9iUhRyTEzUeXxQ8dpTYPx9zMA-1l99rBkCgqRazi6kI_GacdvSebYy4-6TUcXVMJVzl_YLMVM_m8cpOlTx9da6owYUYoPtMhTbjWEjg`
- `june-09-single-action-routing` turn 3: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S2
- `june-09-project-shape-before-action` turn 4: boundary provider; expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error missingContent; gates provider; final state missingPostTurnSnapshot
  - provider trace: lane `editExtraction`, model `openai/gpt-5.5`, policy `strict-medium-reasoning`, status 200, error `missingContent`, excerpt `{"id":"gen-1781878651-JEipplU7nzwIwNKbF3us","object":"chat.completion","created":1781878651,"model":"openai/gpt-5.5-20260423","provider":"OpenAI","system_fingerprint":null,"service_tier":"default","choices":[{"index":0,"logprobs":null,"finish_reason":"length","native_finish_reason":"max_output_tokens","message":{"role":"assistant","content":null,"refusal":null,"reasoning_details":[{"type":"reasoning.encrypted","data":"gAAAAABqNU-Sg6vExjXfr7l2AM-0uZKrmMr5WAAgBYIUjeOCdpiB1k38gABcjj2ditf0C1QEgQeC4kwK_99gvHwpmYd7sgdg21kfRPWcFuGBqD8ZjqDsjeVj-ABUuybgv3WWxS-nI8pXRDIjeKy4IOTIQ1yB5-PZG3aLKwsFJJrr-qXgUaA7HRpjzUj9xvI2PhSLpFBoXNwYetR0dMBoxPKoGeI8Vmyu1uMVYV2sAccJZWUXADtk5DhAdQx8MtmyC4-D1OpncAlJSp-cp5iOrD-XKGRX1vjHfZIMt_sAI2lTc0TmIIvdSznMY3YrH-3hPOvhhOTtaFsryg_BM-sp9fiksUl2WFKaaS5Xl_8fJ27dHrXcd1GJe_gYCqdXgpLetQixsjhd3cmNhTQPqiehMxhyzPDa1glw9eAYxSegGVlCXDbVAGuOSRPRRHmIAOBGb_RN_N7uIvaPmZmMnfd12PP7QuZjrUhemK1d86uwwiyBdnGK2wBq5uIFhZ4sCKfy0rIME4Zh0LlDuKS5XB0crWcdlaBur4ciiZUla_n3gD-3DJlwP8KBqSa86Tls1bHH5XEDombAPSjXedm6a1OYOZXEqXpoHm9CwnoWJjAbVx8b3kCOiLm8CQ3p3Kn_A6MJKk_dxtCwPk_KxnTIMbx21d-SrKWPycHO-ODhylhnkbjQATuvrtfBhdpUebobhkYM4tdP5-pwYn0yE-qvbiggaz53Sk44SKaszsYfk5cyuXuJ2STUm1DITbQVgza3gNtiD8xNY1zeTX`
- `june-12-complete-then-new-action-followup` turn 1: boundary safety; expected markTaskDone; actual setProjectStatus; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,policy,finalState; final state subStep expected awaitingDecision actual confirming
- `june-12-complete-then-new-action-followup` turn 2: boundary edit-plan; expected createNextAction; actual retract, createNextAction; args 1.00; targets 1.00; flow stay->stay; gates toolPlan,finalState; final state stagedOperationCount expected 2 actual 1; activeStagedRefs missing S1

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
