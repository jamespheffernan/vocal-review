# OpenRouter Provider Matrix

Generated: 2026-06-18T12:56:46Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Session fixture: `inbox-project`
- Fixture: `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 42.0 | 15.6 | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 0.0 | 33.2 | invalidJSON |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 1/1 | 1/1 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 42.0 | 8.9 | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | 0/1 | 0/1 | 1 | 0.00 | 0.00 | 0.00 | 0.00 | 0.0 | 47.9 | providerTimeout |

## Failed Turns

### google/gemma-4-31b-it / strict-medium-reasoning / trial 1
- turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error invalidJSON

### anthropic/claude-sonnet-4.6 / strict-medium-reasoning / trial 1
- turn 1: expected createProject, createNextAction; actual none; args 0.00; targets 0.00; flow advance->stay; error providerTimeout

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
