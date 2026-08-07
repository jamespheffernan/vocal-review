# Stage A Regression Sentinel

Generated: 2026-06-18T21:25:40Z

- Status: `PASS`
- Mode: `hosted`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`
- Session fixture: `stage-a`
- Snapshot coverage: `3/3`

## Preflight

- Status: `pass`
- Offline replay exit: `0`

## Thresholds

| Gate | Threshold |
| --- | --- |
| Provider | `providerErrors == 0` |
| Planner | provider-passing turns only; tool plan, arguments, targets, recall, and precision all equal `1.0` |
| Final state | every Stage A turn has `expectedSnapshot`; `finalStateFailures == 0` |
| Flow | no flow-gate failed turns |
| Voice | no spoken-content failures, no unsafe write claims, budget passes, average words <= `30` |

## Model Results

| Model | Policy | Trial | Status | Provider | Planner | Final state | Flow | Voice | Semantic | Errors | Planner | Seconds |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | ---: |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 4.1 |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 20.1 |

## Hosted Matrix Command

- Exit: `0`
