You're building **Vocal Review**: a native macOS app — a voice-led GTD weekly-review coach for OmniFocus + Obsidian. This is a **greenfield rebuild**. Ignore and delete the existing Bun/TypeScript + Tauri code in this repo; reuse none of it. Same intent only.

**Read first (source of truth):** `docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md`. It defines the UX, the interaction model, and — most importantly — the conversational brain. It is deliberately **architecture-light: the architecture is your job.**

**Division of labor:** the spec author owns UX, conversation design, and (later) visual polish. **You own every architecture and implementation decision.** Final visual design is explicitly deferred — build it native, functional, and clean; the polish pass comes after.

**Your task — plan before you build:**
1. Read the spec end-to-end. Pay closest attention to §6 (operation vocabulary), §7 (the conversational brain — the crux), §8 (voice & turn-taking), §9 (safety/trust), §11 (permissions), and §13 (handoff + open decisions).
2. Produce an architecture + implementation plan: tech stack (SwiftUI assumed), the deterministic stage-machine + the LLM `submit_turn` brain, the staging buffer / per-stage commit / autosave, OmniFocus integration (omnijs via the Apple Event `evaluate javascript`; AppleScript for mark-reviewed), EventKit for calendar, the Obsidian integration, the swappable `TurnController`, and the on-device voice stack.
3. **Resolve the open decisions in §13 and call them out explicitly:** the App Sandbox vs. Apple-Events-to-OmniFocus distribution model (this gates everything), the sandbox-friendly Obsidian write path, the "drop from OF" semantics when shelving to someday, general-vs-KitchenLux someday routing, and the LLM provider/model for the brain.
4. Surface the plan for review before writing app code. (It will open in Plannotator via your Stop hook — James annotates in the browser; incorporate the feedback, then proceed.)

**Non-negotiables from the spec (do not drift):**
- **Native macOS app. Delete the old code.**
- **The conversational brain is the product.** One LLM `submit_turn` call per utterance → multi-operation decomposition + `spoken_reply` + `flow_signal`; a deterministic stage-machine drives progression. **Structure in code, brain in the LLM.** No rule-parser-first, no fixed intent enum — that was the old version's defining flaw. Persona = a **David-Allen-trained GTD coach**; phrasing is **fully flexible / LLM-generated** (robotic repetition was the old flaw).
- **Voice: one STT + one TTS + one offline fallback. No cascade. On-device first** (Apple Speech + AVSpeech); design a clean seam so a hosted upgrade (Deepgram Flux + Cartesia) drops in later. Turn-taking is **swappable** (push-to-talk / tap-to-toggle / open-mic) behind one `TurnController` interface for feel-testing.
- **Safety:** every write is **staged, never live**; destructive ops confirmed inline; **commit per-stage**; never claim a write that didn't happen; persist a full transcript; everything autosaved and resumable.
- **Data system = OmniFocus + Obsidian.** Tasks/projects live in OmniFocus. Obsidian holds project pages, timestamped notes (house convention: `## Pulse Check — YYYY-MM-DD` sections), and the two Someday/Maybe databases (Obsidian Bases over note-per-item folders: general `Someday-Maybe/`, KitchenLux `Someday-Maybe/KitchenLux/`). The OF↔Obsidian mapping is the `omnifocus-project-id` / `OF-ID` note frontmatter, maintained by an **existing sync** (`Sync Hash`, the `OmniFocus Sync/` folder, a "move to someday maybe" OF button) — **reuse the existing sync; do not reinvent it.** Prefer a sandbox-friendly write path over direct vault-file edits.
- **Inbox reads must filter to remaining/incomplete** — a naive OmniFocus inbox read counts completed tasks and wildly overstates the count.
- **Build the eval loop early** (transcript replay + golden op-sets, §12) — the spec author wants to iterate on what the assistant asks and feel-test turn-taking.

Start by reading the spec and producing the plan. Do not write application code until the plan has been reviewed.
