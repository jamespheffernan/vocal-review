# OpenRouter Provider Matrix

Generated: 2026-06-18T12:01:41Z

- Profile: `hosted-openrouter`
- Spoken model: `google/gemma-4-31b-it`
- Session fixture: `stage-a`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`

| Edit model | Policy | Trial | Exact | Semantic | Provider errors | Recall | Precision | Args | Targets | Avg words | Seconds | Error classes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 0.67 | 0.83 | 18.7 | 21.4 | clean |
| `google/gemma-4-31b-it` | `strict-medium-reasoning` | 1 | 0/3 | 1/3 | 1 | 0.50 | 0.67 | 0.67 | 0.50 | 12.3 | 106.1 | invalidJSON |
| `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 2/3 | 2/3 | 0 | 0.83 | 1.00 | 0.67 | 0.83 | 23.0 | 23.4 | clean |
| `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | 1/3 | 1/3 | 1 | 0.33 | 0.33 | 0.67 | 0.33 | 11.7 | 79.1 | providerTimeout |

## Failed Turns

### google/gemini-2.5-flash / strict-medium-reasoning / trial 1
- turn 1: expected createNextAction, markTaskDone; actual markTaskDone; args 0.00; targets 0.50; flow stay->stay

### google/gemma-4-31b-it / strict-medium-reasoning / trial 1
- turn 1: expected createNextAction, markTaskDone; actual markTaskDone; args 0.00; targets 0.50; flow stay->stay
- turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->stay; error invalidJSON
- turn 3: expected setProjectStatus, setDeferDate; actual setDeferDate, setProjectStatus; args 1.00; targets 1.00; flow stay->stay

### openai/gpt-5.5 / strict-medium-reasoning / trial 1
- turn 1: expected createNextAction, markTaskDone; actual markTaskDone; args 0.00; targets 0.50; flow stay->stay

### anthropic/claude-sonnet-4.6 / strict-medium-reasoning / trial 1
- turn 1: expected createNextAction, markTaskDone; actual none; args 0.00; targets 0.00; flow stay->stay; error providerTimeout
- turn 2: expected retract; actual none; args 1.00; targets 0.00; flow stay->clarify

## Notes

- Exact score preserves the legacy ordered operation-array check.
- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.
- Argument and target accuracy score staged operation details, not only operation kinds.
