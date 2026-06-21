# OpenRouter Provider Matrix

Generated: 2026-06-19T13:41:37Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `file:Fixtures/session-fixtures/june-12-redacted-travel-action-project.json`
- Fixture: `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl`
- Deterministic policy mode: `enabled`
- Hosted gate threshold: pass@k >= 0.80

## Hosted Gate Verdict

| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `openai/gpt-5.5` | `strict-medium-reasoning` | PASS | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 2 |

## Fixtures

| Fixture | Session | Turns | Held-out | Behaviors | Path |
| --- | --- | ---: | --- | --- | --- |
| `june-12-rename-due-name-dictionary` | `file:Fixtures/session-fixtures/june-12-redacted-travel-action-project.json` | 1 | no | rename-due, name-dictionary | `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | PASS | 1/1 | 1/1 | - | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 13.0 | 0 | 2 | 5.9 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | `june-12-rename-due-name-dictionary` | no | PASS | 1/1 | 1/1 | 1/1 | 0 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 5.9 | n/a | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Planner score excludes provider-call failures from its denominator.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.
- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.
- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.
- Cost is `n/a` because replay reports do not expose token usage.
