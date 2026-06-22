# Stage A Regression Sentinel

Generated: 2026-06-22T17:16:12Z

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
| `google/gemma-4-31b-it` | `strict-exclude-reasoning` | `fail` | 0.00 | 0/1 | 0.00 | - | 0/1 | 0/1 | 0 | 4 |

## Model Results

| Model | Policy | Trial | Status | Provider | Planner | Final state | Flow | Voice | Semantic | Errors | Planner | Seconds |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | ---: |
| `google/gemma-4-31b-it` | `strict-exclude-reasoning` | 1 | `fail` | `fail` | `notEligible` | `fail` | `pass` | `pass` | `fail` | 1 | 1/2 | 92.8 |

## Failed Turns

- `google/gemma-4-31b-it` turn 1: boundary `edit-plan`; provider `clean`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `google/gemma-4-31b-it` turn 2: boundary `provider`; provider `providerTimeout`; utterance `No, scratch that`
- `google/gemma-4-31b-it` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`

## Failure Reasons

- google/gemma-4-31b-it trial 1 failed provider, finalState, semantic

## Hosted Matrix Command

- Exit: `0`
