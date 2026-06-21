# OpenRouter Provider Matrix

Generated: 2026-06-18T18:54:34Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Corpus: `single-fixture`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

## Fixtures

| Fixture | Session | Turns | Path |
| --- | --- | ---: | --- |
| `stage-a-project-walk` | `stage-a` | 3 | `Fixtures/golden-opsets/stage-a-project-walk.jsonl` |

## Aggregate Metrics

| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.7 | 31.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.3 | 73.6 | n/a | clean |

## Per-Fixture Metrics

| Edit model | Policy | Trial | Fixture | Semantic status | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |
| --- | --- | ---: | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 31.8 | n/a | clean |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `stage-a-project-walk` | PASS | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 73.6 | n/a | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
- Cost is `n/a` because replay reports do not expose token usage.
