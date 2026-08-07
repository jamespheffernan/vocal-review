# Stage A Regression Sentinel

Generated: 2026-06-22T11:16:35Z

- Status: `FAIL`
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
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | `fail` | 0.00 | 0/1 | 0.00 | - | 1/1 | 0/1 | 1 | 2 |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | `fail` | 0.00 | 0/1 | 0.00 | - | 1/1 | 0/1 | 0 | 2 |

## Model Results

| Model | Policy | Trial | Status | Provider | Planner | Final state | Flow | Voice | Semantic | Errors | Planner | Seconds |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | ---: |
| `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | `fail` | `pass` | `fail` | `fail` | `fail` | `pass` | `fail` | 0 | 1/3 | 20.3 |
| `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | `fail` | `pass` | `fail` | `fail` | `fail` | `pass` | `fail` | 0 | 1/3 | 29.9 |

## Failed Turns

- `deepseek/deepseek-v3.2` turn 1: boundary `edit-plan`; provider `clean`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `deepseek/deepseek-v3.2` turn 2: boundary `edit-plan`; provider `clean`; utterance `No, scratch that`
- `deepseek/deepseek-v3.2` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`
- `deepseek/deepseek-v4-pro` turn 1: boundary `edit-plan`; provider `clean`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `deepseek/deepseek-v4-pro` turn 2: boundary `edit-plan`; provider `clean`; utterance `No, scratch that`
- `deepseek/deepseek-v4-pro` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`

## Failure Reasons

- deepseek/deepseek-v3.2 trial 1 failed planner, finalState, flow, semantic
- deepseek/deepseek-v4-pro trial 1 failed planner, finalState, flow, semantic

## Hosted Matrix Command

- Exit: `0`
