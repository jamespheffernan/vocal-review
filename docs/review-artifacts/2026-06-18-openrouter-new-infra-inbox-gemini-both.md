# OpenRouter Provider Matrix

Generated: 2026-06-18T11:44:20Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemini-2.5-flash`
- Session fixture: `inbox-project`
- Fixture: `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 1 | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 27.0 | 1.8 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 35.0 | 2.9 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
