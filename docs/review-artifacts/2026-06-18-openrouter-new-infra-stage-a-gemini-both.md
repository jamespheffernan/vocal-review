# OpenRouter Provider Matrix

Generated: 2026-06-18T11:44:09Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 1 | 1/3 | 1/3 | 1 | 0.50 | 0.67 | 0.67 | 0.50 | 14.7 | 6.9 | invalidJSON |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 0.67 | 0.83 | 19.7 | 8.6 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
