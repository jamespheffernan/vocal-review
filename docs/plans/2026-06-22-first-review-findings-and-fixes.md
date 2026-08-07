---
title: First real review — findings & fix plan
type: plan
date: 2026-06-22
source_session: ~/Library/Application Support/Pith/Sessions/8A5AA156-4A7E-4D16-9678-A508D75A4142.json
status: DONE — all items landed 2026-06-23: A2 (d16b0ec), B1+B2+legibility (9aefd79), A3 (7ee6e03), A1+P1 (cbc59ac), B3 click-to-edit (2f51b6c), drops model-trusted (f848336)
---

# First real review — findings & fix plan

Forensic of session `8A5AA156` (14 turns, reached commit). "Big improvement, still not great."

## What the log showed

| # | Turn(s) | Symptom | Root cause | Layer |
|---|---|---|---|---|
| A2 ✅ | 9–14 | "mark complete" looped 6× on "already has a staged drop"; never recovered | `terminalTaskConflict` matched staged drop by reused focus ref `T1`; earlier gifts-drop aliased onto "purge files" | engine — **FIXED `d16b0ec`** |
| A1 | 8 | `make it "Transcribe your notes…" + due tomorrow` → kept old title, no due date | model emitted only `processInboxItem` w/ original title; ignored rename + date | model/prompt |
| A3 | all | 0 tags on 10 ops despite 37 tags available | model proposed `tags:""`; `OperationTagPolicy` only maps model-proposed tags, infers none | model + policy |
| P1 | 4–7 | titles keep ASR typos/casing ("restuarants", "newmarket", "anothe") | model doesn't normalize created titles | model/prompt (polish) |
| B-notes | — | your 4 UI notes | see below | UI |

## Your notes → plan

- **#1 rename (A1):** route + rename + due-date in one utterance. Fix: deterministic clause extraction for `processInboxItem`/route turns (new title in quotes → set op title; "due tomorrow" → emit `setDueDate`), mirroring the projectWalk next-action helper. Backstop the model. Files: `ReviewEngine` (post-brain helper), tests.
- **#2 color-code by kind (B1):** rail colors today key on *state*, not *kind*. Add semantic palette: add=green(accent), drop=red(statusRed), someday=amber, complete=blue(new token), edit/rename/status/date=amber-neutral, note/reference=neutral, retract=faint. Apply to icon chip + left bar + eyebrow. Files: `StagedRailView`, `Theme` (+1 blue token). Small.
- **#3 tags created + visible (A3 + B2):**
  - *Created:* extend `OperationTagPolicy` with deterministic context inference ("look online/research/website"→Tools:Computer; "call/phone"→Tools:Phone; "email/reply"→…) + prompt nudge so the model proposes tags. Files: `OperationPolicy.swift`, tests.
  - *Visible:* rail shows only `appliedTags.first` as one `#tag`. Show ALL tags as chips. Files: `StagedRailView`.
- **#4 click-to-edit everything + legible (B3):** biggest. No backend edit path exists today (only `retract`). Needs:
  1. `ReviewEngine.editStagedOperation(ref:, changes:)` — patch a staged op's title/tags/date/destination/status without a model round-trip; re-validate; keep audit trail.
  2. Inline editors in `StagedRailView` rows: 1 click on any field → text field / tag picker / date picker → commit.
  3. Wire through `ReviewCanvasModel`.
  4. Legibility pass: bump headline 13.5→15, context 11.5→13, stronger ink. 
  Medium-large; touches engine + model + UI + tests.

## Recommended sequence
1. **Quick wins (½ day):** B1 color, B2 tag-visible, A3 tag inference, A1 rename/date capture, P1 title normalization, legibility bump. All deterministic + testable; immediately visible.
2. **Then B3 click-to-edit** (its own focused pass: backend edit API + inline editors).

## Unresolved questions
1. Sequence: quick-wins-first then click-to-edit, or click-to-edit first?
2. Color: OK to add one blue token for "complete" so it's distinct from green "add"? (drops red, adds green as you said.)
3. Tags: deterministic inference + model nudge (recommended), or model-only?
4. A1/P1: should Pith silently fix obvious title typos/casing on created actions, or preserve verbatim?
