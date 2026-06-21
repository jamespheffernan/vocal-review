# P0 Redacted Replay Corpus Source Notes

Date: 2026-06-18

## Added Fixtures

| Fixture | Source | Confidence | Verification note |
| --- | --- | --- | --- |
| `Fixtures/golden-opsets/june-12-inbox-project-first-action-full-session.jsonl` | June 12 `3AC42567`, turns 79-80, staged S36-S37 | High | Uses the inbox-project fixture and asserts same-turn first-action binding to staged project ref `S1`. |
| `Fixtures/golden-opsets/june-12-complete-waiting-subtype.jsonl` | June 12 `3AC42567`, turn 52, staged S19-S20 | High | Uses a dedicated waiting-reply session fixture so `Waiting on : Reply` can pass through tag policy. |
| `Fixtures/golden-opsets/june-12-direct-inbox-someday-task-target.jsonl` | June 12 `3AC42567`, turn 78, staged S35 | High | Guards the repaired inbox-task Someday target path. |
| `Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl` | June 9 `A9DB4F6C`, turns 21-24, staged S14-S16 | High | Uses `latestStagedChange` so each correction retracts the prior staged decision before staging the replacement. |
| `Fixtures/golden-opsets/june-09-trailing-speech-project-action.jsonl` | June 9 `A9DB4F6C`, turns 12-13, staged S9-S10 | High | Verifies no premature operation on partial speech, then same-turn project/action binding. |

## Redaction Policy

The fixtures keep operation kind, target role, staged-ref role, tag subtype, confirmation state, and flow. They replace private task titles, checkout URLs, people, and account names with redacted fixture names unless the wording defines the expected operation.

## Integration Status

`all-golden` reads a static fixture registry in `VocalReviewReplay/VocalReviewReplay.swift`. The integration lane registered all five P0 fixtures after adding a waiting-reply session fixture and deterministic support for replacing a pending confirmation with a corrected decision.
