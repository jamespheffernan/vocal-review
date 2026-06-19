# Vocal Review

Vocal Review is a voice-led GTD weekly review assistant for clarifying OmniFocus material, reviewing projects, and staging exact edits before any sync.

## Language

**Inbox Item**:
An unclarified captured object from OmniFocus Inbox unless its wording or metadata clearly proves it is already a task, project, waiting-for, reference, trash, or someday item.
_Avoid_: task, action, project

**Captured Object**:
Raw trusted-system input that has not yet been clarified into a concrete GTD outcome.
_Avoid_: to-do, task

**Waiting-For Item**:
An OmniFocus task representing an external dependency the user is tracking, classified by one of the known waiting tags.
_Avoid_: delegated next action, passive note

**Waiting Tags**:
The known OmniFocus waiting classifications: Reply for replies, Delivery for literal postal deliveries, and Contingency for unrelated events or dependencies.
_Avoid_: precise subtype taxonomy

**Single-Action List**:
An OmniFocus list that holds standalone one-off actions that do not belong to a project.
_Avoid_: project, inbox, miscellaneous bucket

**Single-Action Router**:
A bounded routing rule set that assigns standalone actions to the user's actual OmniFocus single-action lists.
_Avoid_: hard-coded example list names, prompt-only destination guessing

**Reference Material**:
Non-action support material that should leave OmniFocus and be saved into the reference/project-support system, usually Obsidian.
_Avoid_: inactive task, completed task

**Inbox Processing Turn Module**:
A coach prompt/module dedicated to quickly classifying and transforming captured inbox objects.
_Avoid_: project-review prompt, generic coach prompt

## Relationships

- An **Inbox Item** starts as a **Captured Object**.
- An **Inbox Item** can resolve into a next action, project, waiting-for item, reference material, trash, or someday item.
- A resolved next action must be a concrete, physical, startable step.
- Inbox clarification defaults to actionability first: ask whether anything needs doing, and ask "what is this?" only for cryptic captures.
- After actionability is confirmed, the coach infers one-step versus multi-step when obvious; it asks "one step, or several?" only when the user's answer sounds like an outcome or remains unclear.
- When an **Inbox Item** resolves into a one-step next action, processing means transforming and moving the original item, not creating a duplicate action while leaving cleanup implicit.
- After a next action is clear, the coach asks for routing only when the destination cannot be inferred; it should propose the transformed item plus destination when the evidence is strong.
- If an **Inbox Item** has no action, the coach asks the user to choose trash, reference, or Someday/Maybe instead of silently defaulting.
- If an **Inbox Item** resolves into a project, processing requires both a project title/outcome and a first concrete next action before the capture can leave the Inbox.
- The two-minute rule is a light momentum check for genuinely quick actions, not a required question for every inbox item.
- Waiting-for is a separate inbox clarification path, but the resolved object is still an OmniFocus task with one known waiting tag.
- Waiting tag subcategories are low stakes; the coach should infer a reasonable tag and avoid spending turns on subtype precision unless the user corrects it.
- A waiting-for follow-up date is useful but not required; missing chase timing should not block processing the item into OmniFocus.
- If an **Inbox Item** is obviously already a task, the coach skips actionability clarification and asks only for missing routing, quality, or scheduling details.
- If an **Inbox Item** is obviously a project or outcome, the coach asks for the desired outcome before asking for the first action.
- The next-action bar is aggressive: "find out" is not startable unless it names the source, person, place, or first lookup surface.
- "Decide" is not startable unless it names the decision surface or procedure, such as reviewing a specific note, comparing known options, or asking a named person.
- For vague inbox actions, the coach proposes a concrete rewrite only when it is grounded in the capture or the user's words; otherwise it asks for the missing source, person, place, or first surface.
- Standalone one-off actions should be assigned to one of the user's OmniFocus **Single-Action Lists**, not left in Inbox and not forced into a fake project.
- **Single-Action List** routing should be deterministic when rules are clear; LLM judgment is only for ambiguous cases and must choose from known lists.
- **Single-Action Router** examples are illustrative only; production routing must use the user's actual list names loaded from OmniFocus or local settings.
- When an inbox action plausibly belongs to an existing project, the coach should propose that project first; the user can correct it to a **Single-Action List**.
- Route proposals should be transparent and easy to correct without sounding tentative: "under X unless this is just a single action" is preferred over repeated "I am guessing" language.
- Inbox processing follows one question per turn for now, except that a grounded action-plus-route proposal may ask for a single yes/no confirmation.
- Reference material should leave OmniFocus and be written to the reference/project-support system with a visible ledger row.
- Reference routing prefers an existing project page when there is a plausible match; otherwise it uses a general reference inbox or folder.
- Inbox Someday/Maybe processing creates an Obsidian Someday item, verifies it, then removes or drops the original OmniFocus inbox capture.
- Trash or no-longer-needed inbox captures should be dropped or removed, not completed.
- After an inbox processing decision is staged, the coach always advances to the next inbox item; stopping to ask whether to continue is a failure of the coach's responsibility.
- The coach pauses before staging when ambiguity is unresolved; after an accepted decision is staged, ledger/undo is the correction surface and the coach advances.
- Spoken inbox readbacks should be terse and transformation-focused; exact operation details belong in the ledger.
- Inbox opening is very short: state the count, say "let's clear them", and start the first item without explaining the whole taxonomy.
- Terse first-item phrasing such as "Hotel receipt. Anything to do, or just reference?" is a behavior to test against real-feeling inbox fixtures.
- Inbox first questions should adapt their contrast to item shape: reference for neutral captures, Someday for ideas, drop for junk, and waiting-for for external dependencies.
- Inbox processing should use its own turn module, sharing the project-review coach principles but optimizing for fast capture classification and transformation.
- One accepted inbox processing decision may stage multiple operations; the coach speaks it as one transformation while the ledger shows each exact write.

## Example Dialogue

> **Dev:** "When the inbox says 'Clarify hotel receipt', should the coach ask whether to keep, complete, drop, or rewrite it?"
> **Domain Expert:** "No. Treat it as an unclarified captured object unless it is obviously already a task or project. Ask what needs to be done about it, or whether it is just reference."

## Flagged Ambiguities

- "inbox item" can sound like a task, but in this context it means **Captured Object** by default; action/project semantics only appear after clarification or obvious evidence.
- "create next action" is ambiguous for inbox processing; resolved inbox actions should preserve the original inbox item as the object being processed unless the user is explicitly capturing a separate new action.
- "processed" is ambiguous unless the original **Inbox Item** leaves the Inbox or is deliberately kept there for a stated reason.
- "complete" is not the same as "trash"; completion means work was done, while trash means the capture no longer belongs in the trusted system.
