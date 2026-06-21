# Older Successful Session Corpus Candidates - 2026-06-18

## Scope

This proposal mines older Vocal Review sessions for replay fixtures. It stays at source-mining level and does not edit Swift fixture registries.

The corpus should start from real app sessions and user feedback, then use the model bakeoff sessions to fill tone and multi-turn coverage gaps. Redact private task names, checkout URLs, person names, and account details unless the exact wording defines the operation.

## Source Files Reviewed

- `docs/design/sessions.json` - 13 full 8-turn model sessions from the June 6 coach bakeoff.
- `docs/design/model-bakeoff.html` - bakeoff bar, full-session verdicts, and single-turn failure modes.
- `docs/coach/eval-local/run_sessions.py` and `docs/coach/eval-local/models_sessions.txt` - June 14 project-session harness and model list.
- `docs/coach/eval-fixtures/*.json` - project snapshots for Vocal Review, Turf Review Native, Career Development, FM26, and Manon.
- `Fixtures/golden-opsets/*.jsonl` and `Fixtures/golden-opsets/README.md` - current replay schema and committed corpus.
- `docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-full-conversation-audit.md` - full June 12 applied-session anchor.
- `docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-human-audit.md` - compact decision ledger and repair trail.
- `docs/review-artifacts/2026-06-12-vocal-review-session-3AC42567-feedback.md` - user feedback on pacing, confirmation burden, recurrence, two-minute actions, and project-plus-action handling.
- `docs/review-artifacts/2026-06-18-vocal-review-transcript-eval-sources.md` - prior source map for transcript-backed evals.
- Local session JSON, reviewed narrowly for metadata, transcript summaries, and staged-operation summaries:
  - `~/Library/Application Support/Vocal Review/Sessions/A9DB4F6C-1CE6-43AD-90AD-572A43BC4410.json`
  - `~/Library/Application Support/Vocal Review/Sessions/D35BA3B3-E73F-4A45-BAAB-BBBE6F7FDEB0.json`
  - `~/Library/Application Support/Vocal Review/Sessions/4D4F8A75-C7F9-4157-94B3-9EB04F7AFD91.json`
  - `~/Library/Application Support/Vocal Review/Sessions/143591BB-4DA1-428E-96B8-EB71C54D68E0.json`
  - `~/Library/Application Support/Vocal Review/Sessions/3AC42567-0EF3-4983-A5EC-35BB30829ECF.json`

## Source Read

- Best anchor: `3AC42567-0EF3-4983-A5EC-35BB30829ECF` from June 12. It reached stage `close`, applied 37 decisions, and has human feedback. It should seed the redacted real-world corpus.
- Best older broad session: `A9DB4F6C-1CE6-43AD-90AD-572A43BC4410` from June 9. It covers inbox routing, reference archiving, existing-project routing, project creation, deletion, Someday correction, and retraction in one session.
- Useful smaller source: `D35BA3B3-E73F-4A45-BAAB-BBBE6F7FDEB0` from June 9. It covers project creation, deferred scheduling, retraction, and commit-gate language.
- Diagnostic sources: `4D4F8A75-C7F9-4157-94B3-9EB04F7AFD91` and `143591BB-4DA1-428E-96B8-EB71C54D68E0`. They carry useful correction, pushback, and current-item visibility failures, but several operations remain staged or pending, so they should not define the main positive corpus.
- Bakeoff sources: `docs/design/sessions.json` and `docs/design/model-bakeoff.html`. They prove why full sessions matter: isolated edit turns hide silent data loss, premature `mark_reviewed`, JSON-before-speech, and latency problems.

## Candidate Fixtures

Landed in the committed corpus on 2026-06-19:

- `june-09-existing-project-routing.jsonl`
- `june-09-project-shape-before-action.jsonl`
- `june-12-complete-then-ongoing-verification.jsonl`
- `june-12-complete-then-new-action-followup.jsonl`
- `june-12-rename-due-name-dictionary.jsonl`
- `june-09-low-friction-pushback.jsonl`
- `june-09-single-action-routing.jsonl`

| Priority | Source | Proposed fixture file | Turns to extract | Expected operations and flow | Notes |
| --- | --- | --- | --- | --- | --- |
| P0 | June 12 `3AC42567`, S36-S37 | `Fixtures/golden-opsets/june-12-inbox-project-first-action-full-session.jsonl` | User turns inbox item into a project and supplies the first action. | `createProject` targeting current inbox item, then `createNextAction` targeting staged project `S1`; flow `advance`. | Keep current redaction pattern from `june-12-inbox-project-action.jsonl`, but add prior "Anything to do, or just reference?" context. |
| P0 | June 12 `3AC42567`, S19-S20 | `Fixtures/golden-opsets/june-12-complete-waiting-subtype.jsonl` | User completes current task and says they are waiting on a reply. | `markTaskDone` on current task, `addWaitingFor` on current project, tag `Waiting on : Reply`, flow `stay`. | Current fixture downgrades to `Waiting`; this one needs the subtype in the session fixture. |
| P0 | June 12 `3AC42567`, S35 | `Fixtures/golden-opsets/june-12-direct-inbox-someday-task-target.jsonl` | User says to put an inbox item on Someday/Maybe. | `moveToSomeday` targeting current inbox task, no extra confirmation, flow `advance`; forbid `markProjectReviewed`. | This was the repaired commit blocker. Keep the source task redacted. |
| P0 | June 9 `A9DB4F6C`, turns 22-25 | `Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl` | User first accepts Someday, then says drop, then corrects to Someday plus inbox cleanup. | `moveToSomeday`, `retract`, `dropTask`, `retract`, then `moveToSomeday` plus `dropTask`; flow should stay until correction settles. | Needs multi-turn state and affected staged-ref assertions. |
| P0 | June 9 `A9DB4F6C`, turns 13-14 | `Fixtures/golden-opsets/june-09-trailing-speech-project-action.jsonl` | User trails off while defining a project action, then completes the phrase. | First turn: no ops, flow `clarify`. Second turn: `createProject` and `createNextAction`, flow `advance`. | Tests patience and no premature write on partial speech. |
| P1 | June 9 `A9DB4F6C`, turns 18-21 | `Fixtures/golden-opsets/june-09-project-shape-before-action.jsonl` | User says "this is a project", gives a broad outcome, then names a visible first action. | Clarify until a concrete action exists; final turn emits `createProject` and `createNextAction`, flow `advance`. | Bans generic "decide" actions unless the user names a place to draft or compare. |
| P1 | June 9 `A9DB4F6C`, turns 9-10 | `Fixtures/golden-opsets/june-09-drop-confirmation-then-advance.jsonl` | User asks to drop current inbox item and confirms. | First turn: `dropTask`, `needsConfirmation: true`, flow `stay`. Confirmation turn: no new operation, flow `advance`. | Good positive confirmation path. |
| P1 | June 9 `D35BA3B3`, turns 4 and 6 | `Fixtures/golden-opsets/june-09-defer-date-retraction.jsonl` | User schedules an action for a future time, then says to undo the defer date. | `processInboxItem` plus `setDeferDate`, then `retract` targeting latest defer operation; flow `stay`. | Requires staged-ref aliasing for the defer op. |
| P1 | June 9 `4D4F8A75`, turns 5-7 | `Fixtures/golden-opsets/june-09-correction-after-wrong-routing.jsonl` | User catches wrong routing for a card-update action. | Initial `processInboxItem`, then `retract`; next reply should ask where to route without advancing to the next inbox item. | Diagnostic positive: the model must preserve current item after correction. |
| P1 | June 9 `143591BB`, turns 1-3 | `Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl` | User gives a vague answer on a stalled project; coach proposes a low-friction action; user approves. | First user turn: no ops, flow `stay`, required spoken phrase for a concrete low-friction option. Approval turn: `updateTaskTitle`, flow `stay`. | Preserves a feedback-positive pushback pattern. |
| P1 | June 12 `3AC42567`, S31-S34 | `Fixtures/golden-opsets/june-12-drop-multiple-open-actions-confirmation.jsonl` | User asks to delete all other open actions after adding the real next action. | Four `dropTask` operations, `needsConfirmation: true`, order-insensitive, flow `stay`. | Current fixture covers this as one turn; broaden it with the preceding S29-S30 state. |
| P1 | June 12 `3AC42567`, S14-S15 | `Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl` | User renames a travel task and makes it due today. | `updateTaskTitle` with `Tools : Computer` tag and `setDueDate`; flow `stay`. | Landed with redacted name text; explicit user-dictionary assertions remain future schema work. |
| P1 | June 12 `3AC42567`, S17-S18 | `Fixtures/golden-opsets/june-12-complete-then-new-action-followup.jsonl` | User says a task is complete but trails into the replacement action; coach asks for the new action, then stages it. | First turn: `markTaskDone`, flow `stay`, required question for the new action. Second turn: `createNextAction`, flow `stay`. | Landed with a redacted email-migration project fixture. |
| P1 | June 12 `3AC42567`, S29-S30 | `Fixtures/golden-opsets/june-12-complete-then-ongoing-verification.jsonl` | User marks export work complete and supplies the ongoing verification action on the next turn. | `markTaskDone`, then `createNextAction` under current project with tag `Tools : Computer`; flow `stay`. | Good multi-turn replacement pattern. |
| P2 | June 9 `A9DB4F6C`, turns 11-12 | `Fixtures/golden-opsets/june-09-existing-project-routing.jsonl` | User says an inbox item belongs to an existing travel project, then gives the booking action. | Clarify destination, then `processInboxItem` to existing project; flow `advance`. | Requires a session fixture with a redacted existing destination. |
| P2 | June 9 `A9DB4F6C`, turns 2-4 | `Fixtures/golden-opsets/june-09-single-action-routing.jsonl` | User distinguishes a project-shaped item from a single action and routes it. | `markTaskDone` for the resolved current item, then `processInboxItem` to Single Actions; flow `advance`. | Landed with raw staged payload checks for S1 and S2. |
| P2 | June 12 feedback plus audit | `Fixtures/golden-opsets/june-12-recurring-action-freshness.jsonl` | Recurring action has old text but fresh completions. | No operation until the app can expose recurrence history; expected flow should ask from freshness, not "sitting for 48 weeks." | Needs session fixture fields for recurrence completion history. |
| P2 | June 6 bakeoff full sessions | `Fixtures/golden-opsets/june-06-full-session-multi-op-and-fear.jsonl` | Healthy project, anticipatory next action, 3-op edit, stalled project, fear answer, tiny step. | `markTaskDone`, `createNextAction` on the current project, cross-project `createNextAction`, then no-op fear turn followed by tiny-step `createNextAction`. | Synthetic but useful for model regression. Use real app sessions first. |

## Fixture Shape Needed

The current `GoldenTurnCase` JSONL handles single-turn operations well: `utterance`, `expected_operations`, `expected_operation_assertions`, `forbidden_operations`, `expected_flow_signal`, `banned_spoken_phrases`, and `required_spoken_phrases`.

The broader corpus needs one additional session layer:

```json
{
  "id": "june-09-inbox-routing-redacted",
  "source_session_id": "A9DB4F6C-1CE6-43AD-90AD-572A43BC4410",
  "initial_stage": "projectWalk",
  "focus_objects": [
    {"kind": "inboxItem", "id": "currentTask", "name": "Redacted inbox item"}
  ],
  "routing_destinations": [
    {"id": "singleActions", "name": "Single Actions"},
    {"id": "existingProject1", "name": "Redacted existing project"}
  ],
  "available_tags": ["Tools : Computer", "Tools : Phone", "Waiting on : Reply"],
  "turns": [
    {
      "utterance": "Redacted user utterance",
      "expected_operations": ["createProject", "createNextAction"],
      "expected_operation_assertions": [
        {"op": "createProject", "target": "currentTask", "title": "Redacted project", "needsConfirmation": false},
        {"op": "createNextAction", "target": "S1", "title": "Redacted first action", "needsConfirmation": false}
      ],
      "expected_flow_signal": "advance",
      "required_spoken_phrases": ["not created until the commit gate"]
    }
  ]
}
```

Add these fields when the replay harness supports them:

- `initial_staged_operations` for correction and retraction sequences.
- `expected_affected_staged_refs` for `retract`.
- `expected_focus_index_after_turn` for advance/stay checks that span a session.
- `voice_events` or `utterance_complete` markers for cutoff tests.
- `expected_ui_delta` for main-panel update and newest-change ordering.
- `recurrence_history` for old recurring tasks with recent completions.
- `privacy_redactions` so fixture generation can record what changed without leaking checkout URLs, account details, or private names.

## Recommended Build Order

1. Extend session fixtures outside the Swift registry first, then add one registry entry only after the JSON shape settles.
2. Port the P0 files with redacted source text and deterministic staged-ref aliases.
3. Run `VocalReviewReplay all-golden --profile fixture-offline --verbose` before any hosted model matrix.
4. Add P1 and P2 only after P0 catches the expected target, argument, and flow failures.
