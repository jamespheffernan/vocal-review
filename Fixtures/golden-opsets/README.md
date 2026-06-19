# Golden Opsets

Top-level `.jsonl` files are the committed replay corpus used by `all-golden`.
As of 2026-06-19, the committed corpus has 43 turns across 28 fixtures.

Corpus split:

- `fixture-offline all-golden`: 42 smoke turns.
- Hosted-only held-out fixture: 1 fixture.
- Hosted `matrix --all-golden`: 43 total manifest turns.

`fixture-offline` is an orchestration smoke test. It proves the replay runner,
`ReviewEngine`, staging, confirmation, retraction, snapshot assertions, and
commit-gate plumbing still line up. It is not a coach-quality gate, because the
fixture brain is deterministic by design. Hosted full-corpus runs against the
shipping prompt, schema, and model are the quality signal.

Corpus metadata lives in `corpus-manifest.json`. That manifest marks held-out
fixtures, behavior tags, owned coverage gaps, and the rule that held-out
expected values must not be edited to make a model pass. Held-out entries must
not match a `FixtureCoachBrain` branch. If a held-out fixture should run only in
hosted quality gates, set `fixture_offline_smoke` to `false`; fixture-offline
`all-golden` skips it.

Immediate hardening order:

1. Make `corpus-manifest.json` canonical and fail loudly when fixture paths,
   held-out flags, smoke eligibility, or expected counts disagree.
2. Add the replay binary hash to the hosted cache key.
3. Add a held-out contamination guard that runs independently from
   deterministic policy mode.
4. Add a wrapper setup check that proves the pre-release wrapper can reach the
   replay binary and credential source.

Run the full committed smoke corpus:

```bash
VocalReviewReplay all-golden --profile fixture-offline --verbose
```

Run a hosted quality matrix:

```bash
VocalReviewReplay matrix \
  --models-file docs/coach/eval-local/openrouter-repeat-all-golden-shortlist-matrix.json \
  --all-golden \
  --trials 5 \
  --semantic-pass-rate-threshold 0.8 \
  --output docs/review-artifacts/hosted-all-golden.json \
  --markdown docs/review-artifacts/hosted-all-golden.md
```

## June 12 Transcript Corpus

- `june-12-complete-waiting.jsonl`: complete the current action and add a waiting-for action.
- `june-12-due-today.jsonl`: set a due date from a lightweight utterance.
- `june-12-drop-open-actions.jsonl`: stage destructive drops with confirmation.
- `june-12-someday-route.jsonl`: route the current project to Someday/Maybe; review marking waits for confirmation.
- `june-12-mark-reviewed.jsonl`: plain reviewed-and-advance flow emits `markProjectReviewed`.
- `june-12-inbox-project-action.jsonl`: create an inbox project and first action.

The waiting case uses the root `Waiting` tag because the offline `stage-a` session fixture exposes that tag, not the `Waiting on : Reply` subtype from the source transcript.

## P0 Redacted Corpus Additions

- `june-12-inbox-project-first-action-full-session.jsonl`: June 12 inbox item becomes a project and first action. The first action must target the staged project ref.
- `june-12-direct-inbox-someday-task-target.jsonl`: June 12 direct inbox Someday routing. The target must be the current inbox task, not the current project.
- `june-09-trailing-speech-project-action.jsonl`: June 9 partial project/action speech. The first turn must clarify with no operation; the second binds the first action to staged project ref `S1`.
- `june-12-complete-waiting-subtype.jsonl`: June 12 task completion plus waiting-for action. This preserves the `Waiting on : Reply` source subtype through a dedicated waiting-reply session fixture.
- `june-09-someday-drop-correction.jsonl`: June 9 correction sequence. Each later turn retracts the prior pending decision before staging the replacement.

Each added line carries source provenance, confidence, redaction notes, expected operation assertions, expected flow, and forbidden operations.

## P1 Redacted Corpus Additions

- `june-09-drop-confirmation-then-advance.jsonl`: accept a pending destructive drop and advance the review.
- `june-09-defer-date-retraction.jsonl`: retract a previously staged defer date.
- `june-09-correction-after-wrong-routing.jsonl`: retract a previously staged wrong route.
- `june-12-drop-multiple-open-actions-confirmation.jsonl`: stage and confirm drops for multiple open actions without marking the project reviewed.
- `june-09-project-shape-before-action.jsonl`: clarify project outcome and reject internal action wording until the user supplies a visible first action.
- `june-12-complete-then-ongoing-verification.jsonl`: mark a setup task complete, then add the ongoing verification action on the follow-up turn.
- `june-12-complete-then-new-action-followup.jsonl`: mark a task complete after trailing replacement speech, then add the replacement action on the next turn.
- `june-12-rename-due-name-dictionary.jsonl`: rename the current travel action, apply the computer tag, and set the due date from "today".
- `june-09-low-friction-pushback.jsonl`: push back on a vague stalled-project answer with a low-friction action, then accept the user's approval.
- `june-09-single-action-routing.jsonl`: mark a project-shaped inbox item complete, then route the next inbox item to Single Actions.

These fixtures cover confirmation, correction, and multi-action staging behavior from older successful sessions. Some source requests remain outside the current fixture-brain envelope and are tracked in the source notes instead of forced into false ground truth.

## P2 Redacted Corpus Additions

- `june-09-existing-project-routing.jsonl`: clarify a vague "belongs with existing project" answer, then route the inbox item into the redacted existing project once the concrete action is named.
- `june-19-held-out-due-next-friday.jsonl`: hosted-only held-out tripwire. The fixture asserts due-date intent while staying unknown to `FixtureCoachBrain`. It accounts for the one manifest fixture excluded from the 42-turn `fixture-offline` smoke run.

## Deliberately Loose Areas

- Recurring-action freshness: the June 12 feedback names the failure, but the session fixture needs recurrence history fields before the expected operation is meaningful.
- Two-minute actions: the feedback calls for an immediate-execution suggestion. The scorer now tolerates required spoken intent, but the corpus still needs a transcript-backed positive case.
- Reference-to-Obsidian routing: tracked as an owned coverage gap until a transcript-backed fixture lands.
- Direct single-item `Drop it`: the current offline smoke brain stages `markTaskDone`; the committed case models the confirmation path from a pending drop.
- Name-dictionary correction is covered by `june-12-rename-due-name-dictionary.jsonl`, but broader dictionary assertions remain a schema gap.
