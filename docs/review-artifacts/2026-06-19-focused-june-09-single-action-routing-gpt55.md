# OpenRouter Provider Matrix

Generated: 2026-06-19T13:40:18Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `file:Fixtures/session-fixtures/june-09-redacted-single-action-routing.json`
- Fixture: `Fixtures/golden-opsets/june-09-single-action-routing.jsonl`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `openai/gpt-5.5` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.33 | - | 1/1 | 0/1 | 1 | 1 |

## Fixtures

| Fixture | Session | Turns | Held-out | Behaviors | Path |
| --- | --- | ---: | --- | --- | --- |
| `june-09-single-action-routing` | `file:Fixtures/session-fixtures/june-09-redacted-single-action-routing.json` | 3 | no | single-action-routing, project-shape-disambiguation | `Fixtures/golden-opsets/june-09-single-action-routing.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 1/3 | 1/3 | - | 1/3 | 0 | 1 | 1.00 | 1.00 | 0.50 | 1.00 | 10.0 | 1 | 1 | 21.0 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-single-action-routing` | no | FAIL | 1/3 | 1/3 | 1/3 | 0 | 1 | 1.00 | 1.00 | 0.50 | 1.00 | 21.0 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `arguments` | 2 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-single-action-routing` turn 2: boundary arguments; expected markTaskDone; actual markTaskDone; args 0.00; targets 1.00; flow advance->stay; gates argumentSlots,finalState,flow; final state subStep expected awaitingDecision actual confirming; focusIndex expected 1 actual 0
- `june-09-single-action-routing` turn 3: boundary arguments; expected processInboxItem; actual processInboxItem; args 0.50; targets 1.00; flow advance->advance; gates argumentSlots

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
