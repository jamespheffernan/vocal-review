# OpenRouter Provider Matrix

Generated: 2026-06-13T19:54:22Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 13.7 | 15.5 | clean |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 2 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 13.7 | 7.5 | clean |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 3 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 13.7 | 10.1 | clean |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 4 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 13.7 | 8.4 | clean |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 5 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 13.7 | 13.4 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 12.0 | 10.4 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 2 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 16.0 | 17.1 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 3 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 23.7 | 14.8 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 4 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 12.7 | 11.2 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 5 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 18.3 | 21.0 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy remain neutral until replay exposes staged operation details, not only operation kinds.
