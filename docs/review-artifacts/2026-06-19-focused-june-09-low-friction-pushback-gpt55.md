# OpenRouter Provider Matrix

Generated: 2026-06-19T13:41:53Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json`
- Fixture: `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `openai/gpt-5.5` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.00 | - | 1/1 | 0/1 | 0 | 0 |

## Fixtures

| Fixture | Session | Turns | Held-out | Behaviors | Path |
| --- | --- | ---: | --- | --- | --- |
| `june-09-low-friction-pushback` | `file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json` | 2 | no | low-friction-pushback, next-action-quality | `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 0/2 | 0/2 | - | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 16.5 | 0 | 0 | 16.1 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-low-friction-pushback` | no | FAIL | 0/2 | 0/2 | 1/2 | 0 | 2 | 0.50 | 0.50 | 0.50 | 0.50 | 16.1 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `edit-plan` | 1 |
| `final-state` | 1 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-low-friction-pushback` turn 1: boundary final-state; expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; gates finalState,flow,voice; final state subStep expected clarifying actual awaitingDecision; missing spoken search contacts
- `june-09-low-friction-pushback` turn 2: boundary edit-plan; expected updateTaskTitle; actual none; args 0.00; targets 0.00; flow stay->stay; gates toolPlan,argumentSlots,targetBinding,finalState; final state stagedOperationCount expected 1 actual 0; activeStagedRefs missing S1

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
