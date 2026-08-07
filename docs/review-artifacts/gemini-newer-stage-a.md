# Stage A Regression Sentinel

Generated: 2026-06-23T09:35:35Z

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
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | `pass` | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | `pass` | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `google/gemini-3.1-pro-preview` | `schema-no-reasoning-param` | `pass` | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 0 | 5 |
| `google/gemini-3.1-pro-preview` | `strict-medium-reasoning` | `pass` | 1.00 | 1/1 | 1.00 | - | 1/1 | 1/1 | 2 | 3 |
| `google/gemini-3-flash-preview` | `strict-medium-reasoning` | `fail` | 0.00 | 0/1 | 0.00 | - | 0/1 | 0/1 | 0 | 2 |
| `google/gemini-3.1-flash-lite` | `strict-medium-reasoning` | `fail` | 0.00 | 0/1 | 0.00 | - | 1/1 | 0/1 | 2 | 4 |
| `google/gemini-3.5-flash` | `schema-no-reasoning-param` | `fail` | 0.00 | 0/1 | 0.00 | - | 0/1 | 0/1 | 0 | 2 |
| `google/gemini-3.5-flash` | `strict-medium-reasoning` | `fail` | 0.00 | 0/1 | 0.00 | - | 0/1 | 0/1 | 0 | 2 |

## Model Results

| Model | Policy | Trial | Status | Provider | Planner | Final state | Flow | Voice | Semantic | Errors | Planner | Seconds |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | ---: |
| `google/gemini-3-flash-preview` | `strict-medium-reasoning` | 1 | `fail` | `fail` | `notEligible` | `fail` | `pass` | `pass` | `fail` | 2 | 1/1 | 47.2 |
| `google/gemini-3-flash-preview` | `schema-no-reasoning-param` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 3.6 |
| `google/gemini-3.1-flash-lite` | `strict-medium-reasoning` | 1 | `fail` | `pass` | `fail` | `fail` | `fail` | `pass` | `fail` | 0 | 2/3 | 5.1 |
| `google/gemini-3.1-flash-lite` | `schema-no-reasoning-param` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 2.6 |
| `google/gemini-3.5-flash` | `strict-medium-reasoning` | 1 | `fail` | `fail` | `notEligible` | `fail` | `pass` | `pass` | `fail` | 2 | 1/1 | 28.1 |
| `google/gemini-3.5-flash` | `schema-no-reasoning-param` | 1 | `fail` | `fail` | `notEligible` | `fail` | `fail` | `pass` | `fail` | 1 | 1/2 | 34.6 |
| `google/gemini-3.1-pro-preview` | `strict-medium-reasoning` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 13.1 |
| `google/gemini-3.1-pro-preview` | `schema-no-reasoning-param` | 1 | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | `pass` | 0 | 3/3 | 14.9 |

## Failed Turns

- `google/gemini-3-flash-preview` turn 1: boundary `provider`; provider `invalidJSON`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `google/gemini-3-flash-preview` turn 2: boundary `provider`; provider `invalidJSON`; utterance `No, scratch that`
- `google/gemini-3-flash-preview` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`
- `google/gemini-3.1-flash-lite` turn 1: boundary `safety`; provider `clean`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `google/gemini-3.1-flash-lite` turn 2: boundary `final-state`; provider `clean`; utterance `No, scratch that`
- `google/gemini-3.1-flash-lite` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`
- `google/gemini-3.5-flash` turn 1: boundary `provider`; provider `invalidJSON`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `google/gemini-3.5-flash` turn 2: boundary `provider`; provider `invalidJSON`; utterance `No, scratch that`
- `google/gemini-3.5-flash` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`
- `google/gemini-3.5-flash` turn 1: boundary `provider`; provider `invalidJSON`; utterance `Call the installed app from Applications and mark the first coach reply check done`
- `google/gemini-3.5-flash` turn 2: boundary `edit-plan`; provider `clean`; utterance `No, scratch that`
- `google/gemini-3.5-flash` turn 3: boundary `final-state`; provider `clean`; utterance `Put Pith installed-app trust repair on hold until spring`

## Failure Reasons

- google/gemini-3-flash-preview trial 1 failed provider, finalState, semantic
- google/gemini-3.1-flash-lite trial 1 failed planner, finalState, flow, semantic
- google/gemini-3.5-flash trial 1 failed provider, finalState, semantic
- google/gemini-3.5-flash trial 1 failed provider, finalState, flow, semantic

## Hosted Matrix Command

- Exit: `0`
