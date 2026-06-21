# OpenRouter Provider Matrix

Generated: 2026-06-13T19:03:09Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | `strict-exclude-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 15.0 | 32.1 | clean |
| `openai/gpt-5.5` | `strict-low-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 17.3 | 46.8 | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 38.5 | clean |
| `openai/gpt-5.5` | `schema-no-reasoning-param` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 16.0 | 40.4 | clean |
| `openai/gpt-5.5` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 46.1 | invalidJSON, missingContent |
| `openai/gpt-5.4-mini` | `strict-exclude-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.67 | 0.67 | 15.7 | 29.4 | clean |
| `openai/gpt-5.4-mini` | `strict-low-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 16.0 | 13.4 | clean |
| `openai/gpt-5.4-mini` | `strict-medium-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 32.4 | clean |
| `openai/gpt-5.4-mini` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 18.0 | 8.2 | clean |
| `openai/gpt-5.4-mini` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 6.3 | invalidJSON |
| `openai/gpt-5.4-nano` | `strict-exclude-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 15.3 | 7.9 | clean |
| `openai/gpt-5.4-nano` | `strict-low-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 0.83 | 16.3 | 17.3 | clean |
| `openai/gpt-5.4-nano` | `strict-medium-reasoning` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 1.3 | 16.8 | invalidJSON, missingContent |
| `openai/gpt-5.4-nano` | `schema-no-reasoning-param` | 1 | 1/3 | 1/3 | 0 | 0.67 | 1.00 | 13.3 | 22.9 | clean |
| `openai/gpt-5.4-nano` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 5.9 | invalidJSON |
| `openai/gpt-5.2` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 15.7 | 11.8 | clean |
| `openai/gpt-5.2` | `strict-low-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 15.7 | 11.5 | clean |
| `openai/gpt-5.2` | `strict-medium-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 15.7 | 16.4 | clean |
| `openai/gpt-5.2` | `schema-no-reasoning-param` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 15.0 | 20.8 | clean |
| `openai/gpt-5.2` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 45.9 | invalidJSON |
| `openai/gpt-5.1` | `strict-exclude-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 17.0 | 28.3 | clean |
| `openai/gpt-5.1` | `strict-low-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 19.7 | 12.8 | clean |
| `openai/gpt-5.1` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 15.7 | 14.8 | clean |
| `openai/gpt-5.1` | `schema-no-reasoning-param` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.3 | 12.3 | clean |
| `openai/gpt-5.1` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 14.7 | invalidJSON |
| `openai/gpt-4.1-nano` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 0 | 0.33 | 0.67 | 14.3 | 21.0 | clean |
| `openai/gpt-4.1-nano` | `strict-low-reasoning` | 1 | 0/3 | 0/3 | 0 | 0.17 | 0.33 | 8.0 | 12.7 | clean |
| `openai/gpt-4.1-nano` | `strict-medium-reasoning` | 1 | 1/3 | 1/3 | 0 | 0.50 | 0.67 | 13.3 | 5.7 | clean |
| `openai/gpt-4.1-nano` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 0 | 0.00 | 0.00 | 12.0 | 9.0 | clean |
| `openai/gpt-4.1-nano` | `json-mode-fallback` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 39.9 | invalidJSON |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy remain neutral until replay exposes staged operation details, not only operation kinds.
