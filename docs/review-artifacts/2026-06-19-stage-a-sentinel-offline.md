# Stage A Regression Sentinel

Generated: 2026-06-19T10:47:22Z

- Status: `PASS`
- Mode: `offline`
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

