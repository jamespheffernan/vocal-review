# Inbox Processing Build Notes

These notes capture the implementation consequences of the inbox-processing design decisions in `CONTEXT.md` and `docs/coach/turn-module-inbox-processing.txt`.

## Current Mismatch

The current inbox seed in `ReviewEngine.deterministicSeedOutput` asks:

> Inbox item is next: X. Should we keep it as-is, complete it, drop it, or rewrite it?

That is the wrong product behavior. It treats an inbox capture like a task bookkeeping object. The desired behavior treats it as a captured object, asks the next useful GTD clarification question, stages the transformation, then auto-advances.

## Required Data

- Remaining inbox count and current inbox item metadata.
- Known active projects for project-first routing proposals.
- Actual OmniFocus single-action lists.
- A local Single-Action Router rule set, using the user's real list names.
- Known waiting tags, including Reply, Delivery, and Contingency when present.
- Known reference destinations and Someday/Maybe destinations.

## Required Operations

Inbox processing cannot be modeled as `createNextAction` alone. It needs operations that transform the original inbox item and verify that it left Inbox.

Required operation shapes:
- Rewrite and move original inbox item to an existing project.
- Rewrite and move original inbox item to a single-action list.
- Rewrite/tag original inbox item as waiting-for.
- Create a project from an inbox capture, create its first action, and remove or attach the original capture.
- Save inbox capture as reference in Obsidian/project support, then remove/drop the OmniFocus capture.
- Create Obsidian Someday/Maybe item from inbox capture, verify it, then remove/drop the OmniFocus capture.
- Drop/remove trash capture without marking it complete.

Each accepted decision may stage multiple low-level writes, but the coach should speak it as one transformation.

## Engine Behavior Changes

- Replace the hard-coded inbox seed with an inbox-processing turn module.
- Select the inbox module when `focus.project == nil` and `focus.tasks.first` is an inbox item.
- Feed single-action lists and routing rules to the context envelope.
- Validate model-selected destinations against known projects, known single-action lists, known waiting tags, and known Obsidian destinations.
- Auto-advance after a staged inbox-processing decision. Pause only when ambiguity remains before staging.
- Keep spoken readbacks terse; exact write detail belongs in the ledger.

## Prompt/Eval Work

Add fictional inbox fixtures that test:
- Neutral capture: "Hotel receipt" -> actionability vs reference.
- Cryptic capture -> "What is this?"
- Obvious task -> skip actionability and route/tighten.
- Vague action: "find out" / "decide" rejected unless a source/procedure is named.
- Existing-project routing with correction to single-action list.
- Waiting-for with low-stakes subtype inference.
- Reference and Someday leaving OmniFocus.
- Trash as drop/remove, not complete.
- Multi-op project creation with first action.
- Auto-advance after staging.

Unsettled: whether to preserve original capture text for clean one-step rewrites versus only for project/reference/Someday transformations.
