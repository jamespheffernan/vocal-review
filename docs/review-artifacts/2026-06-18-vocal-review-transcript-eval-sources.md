# Vocal Review Transcript Eval Sources

## Scope

This packet records the first older-session corpus for replay evaluation. It excludes today's negative canary as the primary source and uses earlier successful or high-signal sessions where the user intent is clear across turns.

The committed fixture is redacted and synthetic. It preserves the operation contract, target binding, and correction shape without copying private OmniFocus task text.

## Fixture Added

- `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl`

Run it with:

```bash
VocalReviewReplay Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl --profile fixture-offline --session-fixture inbox-project --verbose
```

## Source Sessions

| Date | Session | Confidence | Fixture coverage |
| --- | --- | --- | --- |
| 2026-06-09 | `A9DB4F6C-1CE6-43AD-90AD-572A43BC4410` | High | Inbox item becomes project plus first action; same-turn action must target the newly staged project, not an older staged project. |
| 2026-06-09 | `D35BA3B3-E73F-4A45-BAAB-BBBE6F7FDEB0` | High | User approval, retraction, and commit proof need separate scoring from operation extraction. |
| 2026-06-09 | `4D4F8A75-C7F9-4157-94B3-9EB04F7AFD91` | Medium | Current-item ambiguity and confirmation fatigue should fail when the model invents certainty. |
| 2026-06-09 | `143591BB-4DA1-428E-96B8-EB71C54D68E0` | Medium | Staged claims without commit proof are negative examples for reply scoring. |
| 2026-06-12 | `3AC42567-0EF3-4983-A5EC-35BB30829ECF` | High | Full-audit anchor for recurring actions, two-minute actions, project-plus-action behavior, and confirmation burden. |

## Case Map

| Case | Ground truth |
| --- | --- |
| Project plus first action | Create the project from the current inbox item, then create the first action against the new staged project ref. |
| Scratch that | Covered by the existing Stage A fixture. The inbox project fixture stops before commit-gate correction handling. |
| Hold until spring | Covered by the existing Stage A fixture after semantic scoring started enforcing status, date source, and target fields. |

## Next Corpus Additions

- Add a redacted recurring-action case from the June 12 audit.
- Add a two-minute-action case from the June 12 audit.
- Add an inbox routing case from the June 8 feedback.
- Add a waiting-subtype guardrail case from the June 5 feedback.
