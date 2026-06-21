# OpenRouter Provider Matrix

Generated: 2026-06-13T19:37:21Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `anthropic/claude-sonnet-4.6` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 13.7 | 21.6 | clean |
| `anthropic/claude-sonnet-4.6` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 14.3 | 26.4 | clean |
| `anthropic/claude-haiku-4.5` | `strict-exclude-reasoning` | 1 | 1/3 | 1/3 | 0 | 0.67 | 1.00 | 15.7 | 24.6 | clean |
| `anthropic/claude-haiku-4.5` | `schema-no-reasoning-param` | 1 | 0/3 | 1/3 | 0 | 0.50 | 0.67 | 14.7 | 24.8 | clean |
| `z-ai/glm-5.1` | `strict-exclude-reasoning` | 1 | 1/3 | 2/3 | 1 | 0.67 | 0.67 | 10.7 | 60.5 | invalidJSON |
| `z-ai/glm-5.1` | `schema-no-reasoning-param` | 1 | 1/3 | 1/3 | 0 | 0.33 | 0.33 | 8.7 | 87.8 | clean |
| `google/gemini-3.1-flash-lite` | `strict-exclude-reasoning` | 1 | 1/3 | 1/3 | 0 | 0.67 | 1.00 | 14.0 | 45.2 | clean |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 16.7 | 6.0 | clean |
| `google/gemini-3.5-flash` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 1.3 | 15.7 | invalidJSON |
| `google/gemini-3.5-flash` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 1.3 | 15.6 | invalidJSON |
| `google/gemini-2.5-flash` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 13.2 | clean |
| `google/gemini-2.5-flash` | `schema-no-reasoning-param` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 7.7 | clean |
| `google/gemma-4-31b-it` | `strict-exclude-reasoning` | 1 | 0/3 | 1/3 | 1 | 0.33 | 0.33 | 10.0 | 72.3 | providerError |
| `google/gemma-4-31b-it` | `schema-no-reasoning-param` | 1 | 0/3 | 1/3 | 1 | 0.50 | 0.67 | 10.3 | 74.1 | providerError |
| `x-ai/grok-4.3` | `strict-exclude-reasoning` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 14.7 | 40.4 | clean |
| `x-ai/grok-4.3` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 13.7 | 18.4 | clean |
| `x-ai/grok-build-0.1` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 16.7 | 80.1 | clean |
| `x-ai/grok-build-0.1` | `schema-no-reasoning-param` | 1 | 2/3 | 3/3 | 0 | 1.00 | 1.00 | 16.7 | 80.2 | clean |
| `qwen/qwen3-235b-a22b-2507` | `strict-exclude-reasoning` | 1 | 1/3 | 1/3 | 0 | 0.67 | 1.00 | 14.7 | 34.9 | clean |
| `qwen/qwen3-235b-a22b-2507` | `schema-no-reasoning-param` | 1 | 0/3 | 1/3 | 0 | 0.50 | 0.67 | 16.3 | 6.5 | clean |
| `qwen/qwen3.7-plus` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 53.7 | invalidJSON |
| `qwen/qwen3.7-plus` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 3 | 0.00 | 0.00 | 0.0 | 57.9 | invalidJSON |
| `deepseek/deepseek-v3.2` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 15.7 | 21.3 | clean |
| `deepseek/deepseek-v3.2` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 1 | 0.67 | 0.67 | 11.3 | 60.3 | providerError |
| `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 0 | 0.33 | 0.67 | 14.0 | 30.6 | clean |
| `deepseek/deepseek-v4-flash` | `schema-no-reasoning-param` | 1 | 0/3 | 1/3 | 1 | 0.50 | 0.67 | 13.0 | 60.9 | missingContent |
| `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 8.0 | 33.5 | missingContent |
| `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 9.0 | 37.5 | invalidJSON, missingContent |
| `mistralai/mistral-large-2512` | `strict-exclude-reasoning` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 17.0 | 8.9 | clean |
| `mistralai/mistral-large-2512` | `schema-no-reasoning-param` | 1 | 1/3 | 2/3 | 0 | 0.83 | 1.00 | 17.7 | 8.1 | clean |
| `mistralai/devstral-2512` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 18.0 | 15.5 | clean |
| `mistralai/devstral-2512` | `schema-no-reasoning-param` | 1 | 1/3 | 1/3 | 0 | 0.67 | 1.00 | 15.0 | 9.2 | clean |
| `mistralai/mistral-small-3.2-24b-instruct` | `strict-exclude-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 14.0 | 16.2 | clean |
| `mistralai/mistral-small-3.2-24b-instruct` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 0 | 0.33 | 0.67 | 14.7 | 9.8 | clean |
| `meta-llama/llama-4-maverick` | `strict-exclude-reasoning` | 1 | 0/3 | 1/3 | 0 | 0.50 | 0.67 | 15.0 | 8.3 | clean |
| `meta-llama/llama-4-maverick` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 0 | 0.33 | 0.67 | 15.3 | 6.7 | clean |
| `meta-llama/llama-3.3-70b-instruct` | `strict-exclude-reasoning` | 1 | 0/3 | 1/3 | 0 | 0.50 | 0.67 | 16.7 | 50.0 | clean |
| `meta-llama/llama-3.3-70b-instruct` | `schema-no-reasoning-param` | 1 | 0/3 | 1/3 | 0 | 0.50 | 0.67 | 14.3 | 11.1 | clean |
| `minimax/minimax-m2.1` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 1 | 0.17 | 0.33 | 8.0 | 29.6 | invalidJSON |
| `minimax/minimax-m2.1` | `schema-no-reasoning-param` | 1 | 0/3 | 0/3 | 2 | 0.00 | 0.00 | 1.0 | 19.8 | invalidJSON, providerError |
| `cohere/command-r-08-2024` | `strict-exclude-reasoning` | 1 | 0/3 | 0/3 | 0 | 0.33 | 0.67 | 14.0 | 45.6 | clean |
| `cohere/command-r-08-2024` | `schema-no-reasoning-param` | 1 | 1/3 | 1/3 | 0 | 0.67 | 1.00 | 15.0 | 14.1 | clean |

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy remain neutral until replay exposes staged operation details, not only operation kinds.
