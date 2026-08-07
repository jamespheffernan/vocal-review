# OpenRouter Provider Matrix

Generated: 2026-06-18T11:43:04Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 0.67 | 0.83 | 21.7 | 19.9 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 0.67 | 0.83 | 24.7 | 29.8 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
