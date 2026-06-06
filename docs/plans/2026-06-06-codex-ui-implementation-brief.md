# Codex Brief — Vocal Review: Review Canvas UI (SwiftUI)

*2026-06-06. Author: Claude (UX/design). Audience: Codex (architecture/build). This is a **UI/UX + interaction** spec only — app architecture, state, persistence, the OF/Obsidian sync engine, and STT/TTS plumbing are yours to design. Build idiomatic SwiftUI; the HTML mockups are the visual/interaction source of truth, not code to port.*

## Look at these first
- **Primary target:** `docs/design/native-v16-dossier.html` — the review canvas (two-column "dossier" + edits ledger + voice). Open it; toggle **light/dark** (top-center button), **rest/talk**, and **replay edit** to see states + the live-edit animation.
- Base it builds on: `docs/design/native-v11-edits.html` (the approved live-page + ledger model).
- **Storyboards** (animated; the interaction + coaching behavior beside the scripted ideal exchange):
  - `native-v13-scenarios.html` — edit mechanics: drop/hold, one-utterance-edits-two-projects, correction (vague→exact, no drift).
  - `native-v14-coaching.html` — coaching range: pressure-test, let-go (Someday/Maybe), define-outcome, healthy (restraint).
- Coach behavior (the "brain"): `docs/plans/2026-06-06-coach-behavior-spec.md`.

## Visual language
- Native macOS. **SF Pro** for text; **SF Rounded** (`ui-rounded`) for the title and the next-action text.
- **Single pine-green accent**, full light + dark via **semantic tokens** (define once, theme everywhere — do not hardcode hex in views):

| token | light | dark |
|---|---|---|
| accent | `#1f7d5c` | `#46c596` |
| accent-text (on light bg / dark-mode accent text) | `#176049` | `#46c596` |
| accent-soft (tag/badge fills) | `#d8efe4` | `rgba(70,197,150,.16)` |
| accent-tint (hero/section fills) | `#f0f9f4` | `rgba(70,197,150,.08)` |
| on-accent (text on accent button) | `#ffffff` | `#1e1e21` |
| content / bar / ledger / inset | `#ffffff` / `#f7f7f9` / `#f6f6f8` / `#f4f4f7` | `#1d1d20` / `#252529` / `#161618` / `#27272c` |
| ink / ink2 / faint | `#1b1c1e` / `#5a616a` / `#9aa0a8` | `#f1f1f4` / `#b2b2ba` / `#7f7f88` |
| hair / hair2 (hairlines) | `#e6e6ea` / `#eeeef1` | `#34343a` / `#2a2a2f` |
| status-red (record/overdue) | `#ff3b30` | `#ff5a52` |

  (The complete block is in any `native-v16` file's `:root` / `.dark`.)
- **Low-chrome, information-dense.** Hierarchy from type weight/size, color, and alignment — *not* boxes/cards. One hairline divider beats a border. Accent is used sparingly (the next action, live edits, key facts).

## Layout — the review canvas (one project at a time)
Window = **toolbar** + **body**. Body = `[ dossier page (flex) | edits ledger (fixed) ]`. Voice floats bottom-center over the page.

**Toolbar:** traffic lights · "Vocal Review" + "Get Current · N of M" · 4-segment progress bar (filled = reviewed) · spacer · Undo · appearance toggle · **Finish review** (accent button).

**Dossier page:**
- *Header* — eyebrow ("Get Current · Project i of M") · title (rounded) + **⚑ Flagged** chip · **meta-facts row** (Area folder path · Opened/age · Last touched · Last reviewed — real OF/Obsidian facts, dot-separated, faint) · reason line ("**Up for review** — …", accent lead-in).
- *Hairline divider.*
- *Two columns with a vertical hairline between:*
  - **LEFT — "the work":** **Next-action hero** (accent-tint box, 3px accent left-rule, label + "Just added" badge when fresh, large rounded action text, context tag `⌗ Calls` + due + inline Undo) → **Open actions** list (checkbox · name · right-side state: `⌗ tag` / **⚑ Flagged** / `Waiting · person`) → **Earlier** (completed, struck-through, dim, with date).
  - **RIGHT — "the context":** **Purpose** (label + "Obsidian" source; outcome sentence with a soft accent left-rule) → **Notes** (label + "✎ editable" + "Obsidian"; editable plain-text field; pulse lines like `Jun 4 —` bolded lead + freeform paragraphs; a freshly-added line renders in accent with an "added" tag).

**Edits ledger** (fixed ≈344pt, far right, subtle `ledger` bg): header "Edits this review" + "Undo all" · subhead "Confirm each is right — this is exactly what will be written." · rows = icon + **OP** (caps) + exact value + sub-line (tag · due · `→ target project` / `→ Obsidian`) + per-row undo (↶). Fresh row = accent-tint, slides in. Note-append/minor rows = muted icon/label. Footer: "Edits apply to the page as you talk and sync to OmniFocus & Obsidian when you finish the review. Undo anything until then."

## States & badges (see storyboards)
- **Next action:** default · **Just added** (animates in) · **Updated** · **Not a physical action** (flag) · **paused** (when project on hold).
- **Project:** Active · **On hold** · **Someday/Maybe** badges by the title; a status change logs a ledger row and (hold/someday) drops the project off the active list.
- **Outcome:** when the coach defines an outcome, it writes to the right-column **Purpose** (→ Obsidian `## Purpose`) and logs "Outcome defined".
- **Cross-project edit:** a ledger row targeting *another* project, marked with an accent left-spine + a brief on-page hint that this turn also touched another project.

## Interaction model (the core)
- **Edits apply live.** A recorded change animates onto the page (hero write-in; ledger row slide-in) **and stays marked afterward** (badges / distinct treatment — animation can be missed). All changes accumulate in the ledger.
- **No staging cart, no commit step.** **Finish review** is the only sync point → writes every edit to OmniFocus + Obsidian at once. **Undo** any single edit, or **Undo all**, until then.
- **Verification = edit accuracy** — catch STT/LLM mishearing (wrong text/tag/date/project/op). The ledger is that surface. *Not* GTD "health" scoring.
- **Voice-led; the coach speaks.** Bottom-center **pill at rest** (shows the last coach line) expands to a **HUD** when active: green **waveform** (TTS) + the spoken words as a **caption** + a **"speak to reply"** mic + live partial transcript while listening (waveform turns red). **No tap-chips, no button option-cards** — GTD options the coach offers ("drop it, or Someday/Maybe?") are *spoken*; the user answers by voice. (Hard rule — chips were rejected twice.)
- **Never re-confirm an explicit instruction.** "next"/"move on" → advance immediately (or go to wrap-up if last); never ask "ready to wrap up?". Confirmations exist only for edit accuracy.
- **Meaning-accurate read-backs** — echo the user's own wording from the structured edit; never paraphrase (the whole product exists to catch drift).
- **Intensity scales with dysfunction** — hard on the 2–3 broken projects, near-silent + fast-path on healthy ones.

## Data the canvas binds to (per project)
- **OmniFocus:** name; status (active/on-hold/dropped/done); folder/area path; flagged; created + modified + last-review dates; action list (each: title, tag(s) = GTD contexts, defer, due, flag); completed actions; counts (open/done).
- **Obsidian:** page at `~/Obsidian/OmniFocus Sync/Projects/*.md` — frontmatter (`of_id, name, status, omnifocus_link, sync_hash`) + optional `## Purpose` / `## Vision` + a freeform `<!-- user -->` area; **editable as plain text**. Most pages are sparse; the review enriches them.
- **Session:** project queue + progress; an **edit-ledger model** = ordered list of ops with undo that **defers all writes to end-of-review**.
- **Edit ops** (coach ↔ ledger): `set_next_action{text,tag?,due?}`, `complete_action{text}`, `add_action{project,text,tag?,due?}`, `set_tag{tag}`, `set_due{date}`, `change_status{active|on_hold|someday|dropped}`, `append_note{text}`, `mark_reviewed{}`.

## Coach (brain) — pointer, not your build
"Structure in code, brain in LLM." Coaching depth lives in the prompt + computed signals, not the UI. See `docs/plans/2026-06-06-coach-behavior-spec.md` for the system prompt, what to feed each turn, the **model split** (cheap model to talk; capable model to turn speech → structured edits), and accuracy backstops. The canvas only needs to (1) render coach speech as waveform + caption, and (2) apply the structured edits it returns into the page + ledger.

## Out of scope (your call, Codex)
App architecture, state management, persistence, the OF/Obsidian sync engine, STT/TTS integration, concurrency. The brief constrains only the UI/UX + interaction semantics above.

## Acceptance
- Review canvas matches `native-v16-dossier.html` in **both** light and dark.
- **Tokenized** theming (single source) using the pine palette above.
- Live-edit → ledger → undo → finish-to-sync; verification framed as **edit accuracy**.
- **Voice-led**: waveform + caption + speak-to-reply; **zero tap-chips**.
- Renders a real OF next action with **GTD tags** + due/flag, an **editable Obsidian** notes field, and a **Purpose** block.
- Known nit (improve, don't block): the page is a touch top-heavy (empty lower third); rebalancing later is welcome.
