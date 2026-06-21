# Read-back review on the existing canvas (chosen direction — revised 2026-06-21, James)

Outcome of a conceptual-range exploration (interfacecraft.dev/library/conceptual-range) + three rendered prototypes. After review, James's final call **supersedes the "Board" concept** (cleared/inbound conveyor): keep the current canvas; change the conversation.

## The decision
- **Keep the existing canvas.** Central focus pane (dossier, updates live) + the right edits-ledger rail. These are better than the board's cleared/inbound sections. **The board / flight-strip conveyor is DROPPED.**
- **Read-back becomes the core conversational model.** The coach reads tasks and edits back — reworded — far more than today; read-back is the primary verification AND the conversational rhythm, largely replacing the current question-heavy ask/answer logic.
- **Keep the live central-pane updates.** Edits land and are visible in the focus pane as the coach reads them back (already happens; keep, optionally strengthen).
- **Fix GTD-correctness** of what the coach proposes / reads back (see below).

## GTD discipline the coach must follow (this is a correction — current proposals fail it)
- A **next action** = the single, concrete, physical, VISIBLE next step — verb-first, doable in one sitting.
  - ✗ "Get three quotes by Friday" (outcome / multi-step) → ✓ "Email three contractors for a quote" / "Call ABC Plumbing for a quote".
  - If the outcome is unclear (stalled/empty project), ask the OUTCOME first ("what does done look like?"), write it to Obsidian Purpose, then the next action falls out (natural planning — already in the coach spec).
- **Due-date discipline:** only set a due date when the user states a genuine hard deadline. Do NOT auto-attach soft targets like "by Friday." Soft timing → defer/start date or nothing.

## Conversational model: read-back (the substance — coach/prompt layer = Codex lane)
- After every edit, the coach restates it in DIFFERENT words and rides it forward (the receipt). A mishear then surfaces as a sentence that sounds wrong — caught by ear, not by reading a row.
- The read-back is a forward-moving ASSERTION ("Marco gets flight options — that's the next move. Next: kitchen reno."), never a yes/no re-confirmation (honors "never re-confirm an explicit instruction").
- Net: fewer open-ended questions, more "here's what I heard, here's what changed, moving on." Verification shifts from the ledger-as-audit to read-back-as-you-go (the ledger stays as the durable record + the safety net).

## UI (existing canvas — minimal change, Claude/UI lane)
- No layout change: focus pane + ledger rail stay.
- The central pane already reflects staged edits live — keep it. Optional strengthening: a brief echo-trail highlight on the changed line in the focus pane when a read-back edit lands (mirrors the prototype's stamp), reinforcing "you can see it land while you hear it."
- The coach line is already the prominent serif read-back surface.

## Lanes / next steps
1. **Coach behavior** (read-back model + GTD-correct next actions + due-date discipline) → update the coach system prompt in `docs/coach/` (next version). This is the bulk of the change. Codex lane.
2. **UI** (optional central-pane echo-trail highlight) → small, Claude lane.

Prototypes that informed this (rendered in chat 2026-06-21): "Read-Back Walk", "The Board" (dropped), "Board + Read-Back synthesis" (board layer dropped; read-back + live-central-update kept).
