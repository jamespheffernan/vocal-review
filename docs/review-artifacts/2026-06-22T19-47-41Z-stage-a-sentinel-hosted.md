# Stage A Regression Sentinel

Generated: 2026-06-22T19:47:41Z

- Status: `PASS`
- Mode: `hosted`
- Fixture: `Fixtures/golden-opsets/stage-a-project-walk.jsonl`
- Session fixture: `stage-a`
- Snapshot coverage: `3/3`

## Preflight

- Status: `pass`
- Role: `orchestration-smoke`
- Offline replay exit: `0`

## Thresholds

| Gate | Threshold |
| --- | --- |
| Provider | `providerErrors == 0` |
| Planner | provider-passing turns only; tool plan, arguments, targets, recall, and precision all equal `1.0` |
| Final state | every Stage A turn has `expectedSnapshot`; `finalStateFailures == 0` |
| Flow | no flow-gate failed turns |
| Voice | no spoken-content failures, no unsafe write claims, budget passes, average words <= `30` |

## Hosted Gate Verdict

| Model | Policy | Status | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | `pass` | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |

## Model Results

| Model | Policy | Trial | Status | Provider | Planner | Final state | Flow | Voice | Semantic | Errors | Planner | Seconds |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | ---: |
| `z-ai/glm-5.2` | `strict-medium-reasoning` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 11.0 |

## Hosted Matrix Command

- Exit: `0`
