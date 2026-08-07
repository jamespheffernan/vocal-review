# OpenRouter Provider Matrix

Generated: 2026-06-13T20:03:26Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 13.7 | clean |
| `google/gemini-2.5-flash` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.0 | 6.7 | clean |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 19.7 | clean |
| `openai/gpt-5.2` | `schema-no-reasoning-param` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 16.3 | 51.3 | clean |
| `openai/gpt-5.2` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 16.7 | 26.1 | clean |
| `openai/gpt-5.2` | `strict-medium-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 17.3 | 14.3 | clean |
| `openai/gpt-5.5` | `schema-no-reasoning-param` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 16.0 | 30.8 | clean |
| `openai/gpt-5.5` | `strict-exclude-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 16.0 | 33.5 | clean |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 18.0 | 20.4 | clean |
| `openai/gpt-5.4-mini` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 17.3 | 26.5 | clean |
| `openai/gpt-5.4-mini` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 20.7 | 7.2 | clean |
| `openai/gpt-5.4-mini` | `strict-medium-reasoning` | 1 | 1/3 | 1/3 | 1 | 0.33 | 0.33 | 9.0 | 23.7 | missingContent |
| `anthropic/claude-sonnet-4.6` | `schema-no-reasoning-param` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 16.0 | 18.4 | clean |
| `anthropic/claude-sonnet-4.6` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 17.0 | 17.0 | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 4.0 | 104.6 | providerTimeout |
| `x-ai/grok-4.3` | `schema-no-reasoning-param` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 15.7 | 20.6 | clean |
| `x-ai/grok-4.3` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 14.7 | 26.8 | clean |
| `x-ai/grok-4.3` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 17.3 | 30.1 | clean |
| `mistralai/mistral-large-2512` | `schema-no-reasoning-param` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.0 | 13.7 | clean |
| `mistralai/mistral-large-2512` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 18.7 | 11.2 | clean |
| `mistralai/mistral-large-2512` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 0.83 | 14.3 | 11.4 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy remain neutral until replay exposes staged operation details, not only operation kinds.
