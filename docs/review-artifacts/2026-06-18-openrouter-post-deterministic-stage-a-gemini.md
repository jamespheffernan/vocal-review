# OpenRouter Provider Matrix

Generated: 2026-06-18T12:39:24Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 15.7 | 18.5 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
