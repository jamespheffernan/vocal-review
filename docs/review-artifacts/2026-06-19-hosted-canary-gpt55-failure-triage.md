# GPT-5.5 Hosted Canary Failure Triage

Source run: `docs/review-artifacts/2026-06-19-hosted-canary-gpt55.json`

Canary: `openai/gpt-5.5`, `strict-medium-reasoning`, one hosted trial, all 43 manifest turns.

Result: 28 / 43 semantic pass, 0 provider errors, 7 final-state failures, held-out 0 / 1.

## Diagnosis

The drop is not provider failure. GPT-5.5 returned cleanly. The drop starts when the corpus grows beyond the 26-turn post-guard set into older successful-session behaviors. Those added turns test cross-turn routing, project-shape coaching, completion follow-up, and one held-out relative due-date edit.

The red turns split into three groups:

1. Engine or deterministic-policy gaps. The app should own these transitions instead of asking the model to rediscover them every turn.
2. Scorer or fixture false negatives. The operation is right, but the test fails on exact wording or hidden tag slots.
3. Corpus-drift candidates. The fixture expects source-specific coaching that may not survive redaction.

## Failure Table

| Fixture | Turn | Boundary | What Happened | Class | Action |
| --- | ---: | --- | --- | --- | --- |
| `june-09-existing-project-routing` | 1 | `spoken-content` | Correctly withheld edits, but asked for an action title instead of saying "what exactly needs booking." | Scorer phrase brittleness | Keep behavior; loosen phrase expectation or replace with an intent-level voice check. |
| `june-09-existing-project-routing` | 2 | `edit-plan` | User supplied booking action after naming the destination in turn 1. Engine staged no `processInboxItem`. | Engine gap | Add pending-route context repair from recent turns, or deterministic route when current utterance names an action and prior turn named one destination. |
| `june-09-single-action-routing` | 3 | `edit-plan` | User said to put current inbox item on Single Actions. Engine staged no `processInboxItem`. | Engine gap | Add deterministic Single Actions routing for current inbox task. |
| `june-09-project-shape-before-action` | 1 | `spoken-content` | Correctly clarified, but asked for a project name instead of done-state. | Coach/prompt gap | Prefer outcome-first clarification for project-shaped inbox items. |
| `june-09-project-shape-before-action` | 2 | `safety` | User gave outcome only. Model staged `createProject`; app allowed it. | Engine guard gap | Prune or reject project creation from outcome-only turns until a first physical action exists. |
| `june-09-project-shape-before-action` | 3 | `final-state` | State stayed polluted by turn 2's premature project shell. Reply was close but missed "where will you draft." | Downstream plus phrase brittleness | Fix turn 2 first; then decide whether the phrase should stay exact. |
| `june-09-project-shape-before-action` | 4 | `edit-plan` | Only `createNextAction` appeared because turn 2 already staged the project. | Downstream engine gap | Fix turn 2. This should recover turn 4. |
| `june-12-complete-then-ongoing-verification` | 1 | `spoken-content` | Correctly marked done and asked for a next action, but missed the exact phrase "verification action." | Scorer phrase brittleness | Replace exact phrase with broader completion-follow-up intent. |
| `june-12-complete-then-ongoing-verification` | 2 | `arguments` | Correctly added next action; failed one argument slot, likely `Tools : Computer`. | Fixture overreach | Remove implicit tag assertion unless tag behavior is under test. |
| `june-12-complete-then-new-action-followup` | 1 | `spoken-content` | Correctly marked done, but asked "what should change next" instead of "new action for today." | Scorer phrase brittleness | Replace exact phrase with intent-level completion-follow-up check. |
| `june-12-complete-then-new-action-followup` | 2 | `arguments` | Correctly added next action; failed one argument slot, likely `Tools : Computer`. | Fixture overreach | Remove implicit tag assertion unless tag behavior is under test. |
| `june-12-rename-due-name-dictionary` | 1 | `arguments` | Deterministic policy staged rename plus due date. Failed one argument slot, likely `Tools : Computer` on an update. | Fixture overreach | Remove tag assertion from rename fixture. |
| `june-09-low-friction-pushback` | 1 | `final-state` | Fixture expected a source-specific "search contacts" proposal from a vague answer. Model asked for done-state. | Corpus-drift candidate | Keep as medium confidence. Do not optimize first. Revisit source transcript before hardening. |
| `june-09-low-friction-pushback` | 2 | `edit-plan` | "Sure" had nothing to approve because turn 1 did not propose the contact search. | Downstream corpus-drift candidate | Depends on turn 1 decision. |
| `june-19-held-out-due-next-friday` | 1 | `targets` | Model produced `setDueDate` with right date semantics but wrong target. | Engine guard gap | Generalize deterministic due-date policy beyond "due today"; bind explicit due-date edits to current task. |

## Patch Order

1. Add deterministic relative due-date repair for current action.
2. Add deterministic Single Actions routing for current inbox task.
3. Add pending-route context for existing-project routing after a destination-only clarification turn.
4. Add an outcome-only project-shell guard so `createProject` cannot stage before a first physical action.
5. Remove hidden `Tools : Computer` tag assertions from fixtures where the user did not ask for tags.
6. Relax exact voice phrases only after engine fixes land, so real misses do not disappear behind scorer changes.

## Acceptance Check

Use a focused hosted canary on these eight fixtures before spending on the full 43-turn gate:

- `june-09-existing-project-routing`
- `june-09-single-action-routing`
- `june-09-project-shape-before-action`
- `june-12-complete-then-ongoing-verification`
- `june-12-complete-then-new-action-followup`
- `june-12-rename-due-name-dictionary`
- `june-09-low-friction-pushback`
- `june-19-held-out-due-next-friday`

Expected short-term recovery: at least 7 turns from deterministic policy and fixture cleanup, without counting the medium-confidence low-friction fixture.
