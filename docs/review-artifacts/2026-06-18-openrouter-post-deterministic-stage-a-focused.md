# OpenRouter Provider Matrix

Generated: 2026-06-18T12:49:09Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 25.0 | 54.9 | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | 1/3 | 1/3 | 2 | 0.33 | 0.33 | 0.67 | 0.33 | 6.3 | 123.3 | invalidJSON, providerTimeout |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 3/3 | 3/3 | 0 | 1.00 | 1.00 | 1.00 | 1.00 | 19.7 | 38.6 | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | 1/3 | 1/3 | 1 | 0.33 | 0.33 | 0.67 | 0.33 | 6.3 | 76.4 | providerTimeout |

## Failed Turns

### google/gemma-4-31b-it / strict-medium-reasoning / trial 1
- turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error providerTimeout
- turn 3: expected setProjectStatus, setDeferDate; actual none; args 0.00; targets 0.00; flow stay->stay; error invalidJSON

### anthropic/claude-sonnet-4.6 / strict-medium-reasoning / trial 1
- turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->clarify

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
