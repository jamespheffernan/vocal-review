# OpenRouter Provider Matrix

Generated: 2026-06-19T13:39:57Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `file:Fixtures/session-fixtures/june-09-redacted-existing-project-routing.json`
- Fixture: `Fixtures/golden-opsets/june-09-existing-project-routing.jsonl`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `openai/gpt-5.5` | `strict-medium-reasoning` | FAIL | 0.00 | 0/1 | 0.50 | - | 1/1 | 1/1 | 0 | 1 |

## Fixtures

| Fixture | Session | Turns | Held-out | Behaviors | Path |
| --- | --- | ---: | --- | --- | --- |
| `june-09-existing-project-routing` | `file:Fixtures/session-fixtures/june-09-redacted-existing-project-routing.json` | 2 | no | existing-project-routing, clarify-before-routing | `Fixtures/golden-opsets/june-09-existing-project-routing.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | FAIL | 1/2 | 1/2 | - | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 12.5 | 0 | 1 | 4.5 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-09-existing-project-routing` | no | FAIL | 1/2 | 1/2 | 2/2 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 4.5 | n/a | clean |

## Failure Boundaries

| Boundary | Failed turns |
| --- | ---: |
| `spoken-content` | 1 |

## Failed Turns

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- `june-09-existing-project-routing` turn 1: boundary spoken-content; expected ; actual none; args 1.00; targets 1.00; flow clarify->clarify; gates voice; missing spoken what exactly needs booking

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
