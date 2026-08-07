# OpenRouter Provider Matrix

Generated: 2026-06-13T19:42:46Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 17.1 | clean |
| `google/gemini-2.5-flash` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 7.0 | invalidJSON |
| `x-ai/grok-4.3` | `strict-medium-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 15.0 | 41.6 | clean |
| `x-ai/grok-4.3` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 53.4 | invalidJSON |
| `x-ai/grok-build-0.1` | `strict-medium-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 16.0 | 86.3 | clean |
| `x-ai/grok-build-0.1` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 6.0 | 92.6 | invalidJSON |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy remain neutral until replay exposes staged operation details, not only operation kinds.
