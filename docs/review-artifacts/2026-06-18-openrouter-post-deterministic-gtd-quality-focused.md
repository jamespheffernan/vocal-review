# OpenRouter Provider Matrix

Generated: 2026-06-18T12:58:31Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/gtd-next-action-quality.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 0/1 | 0/1 | 0 | 1.00 | 0.00 | 1.00 | 1.00 | 21.0 | 12.7 | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | 0/1 | 0/1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | 17.3 | missingContent |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 18.0 | 14.4 | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | 0/1 | 0/1 | 1 | 1.00 | 1.00 | 1.00 | 1.00 | 0.0 | 53.2 | providerTimeout |

## Failed Turns

### google/gemini-2.5-flash / strict-medium-reasoning / trial 1
- turn 1: expected ; actual createNextAction; args 1.00; targets 1.00; flow clarify->stay

### google/gemma-4-31b-it / strict-medium-reasoning / trial 1
- turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error missingContent

### anthropic/claude-sonnet-4.6 / strict-medium-reasoning / trial 1
- turn 1: expected ; actual none; args 1.00; targets 1.00; flow clarify->stay; error providerTimeout

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
