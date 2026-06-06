# Codex kickoff — build the Vocal Review conversational coach

**You are Codex.** Claude has finished and empirically validated the conversation/UX design for the coach. Your job is the architecture and the build. Use the **compound-engineering** plugin to plan and execute. Division of labor on this project: *Claude owns UX + conversation design; Codex owns architecture/build decisions* — so the spec is deliberately architecture-light and hands you the stack/runtime choices explicitly.

---

## 1. Read first (source of truth)

1. **`docs/plans/2026-06-06-coach-behavior-spec.md`** — the coach behavior spec. Read in this order:
   - **§8 (Build-ready deployment shape)** — this is your contract. Two-call architecture, model routing, the edit schema, and the 5 required code-side guards.
   - **§1** — the validated **v4 system prompt** (verbatim; runnable copy at `docs/coach/coach-system-prompt-v4.txt`).
   - **§2** — what to **compute in code and feed as `SIGNAL:` lines** (and what not to).
   - **§3** — the validated turn behaviors (anticipatory drafting, review-opening triage agenda, root-cause probe, helpfulness-test emotion handling).
2. **Project context:** `docs/plans/2026-06-04-feat-vocal-review-native-rebuild-architecture-plan.md`, the UX spec `docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md`, and the earlier `docs/plans/2026-06-04-codex-handoff.md`.
3. **Artifacts:** `docs/coach/coach-system-prompt-v4.txt` (prompt), `docs/coach/eval-local/` (eval harness, JSON schema, `run_sessions.py`), `docs/design/model-bakeoff.html` (the ~40-model / 11-session evidence behind the model choices).

---

## 2. Decided — do NOT re-open (validated by ~40-model, 11-session testing)

- The **v4 system prompt** (§1) and the **turn behaviors** (§3). The tone has a strict bar (plain facts + one direct question; helpfulness test for feelings; no AI-slop reframes) — do not regress it.
- **What to compute and feed** (§2): cross-project relational signals (blocked-by, shared-context batching, shared waiting-on, orphan, duplicate) are computed in code and fed as `SIGNAL:` lines; single-project facts (missing next action / outcome) are read by the model. Aggregates belong in the dedicated review-opening turn, not passive context.
- **Model split + picks** (§8.2): coaching is cheap; the binding constraint is reliable structured edits. Lead cheap model = **gemma-4-31b-it**; premium anchor = **Sonnet 4.6**. Avoid the MiniMax family, grok-4.3, and slow reasoners for the edit path.
- The **edit schema** (§8.3) and the **5 code-side guards** (§8.4).

## 3. Yours to decide (§8.5)

Runtime/hosting; **on-device vs hosted** (§6: a local 14B can carry the spoken turn + schema-constrained edits; cloud for max reliability); Swift/SwiftUI structure; the `TurnController` (push-to-talk / tap-to-toggle / open-mic behind one interface); how the two LLM calls sequence and cache; and the deterministic signal computation + the OmniFocus (omnijs / AppleScript for "mark reviewed") and Obsidian (`OmniFocus Sync/` vault) data layer.

---

## 4. The build (the crux = the conversational brain)

Implement the coach as **two LLM calls per turn** behind the deterministic stage machine (§8.1):
- a **cheap spoken turn** (open / confirm / probe / fear / batch / wrap), and
- a **separate, schema-constrained edit-extraction call** (utterance → ops). Do **not** rely on the conversational model to emit inline JSON — that is exactly where models fail over a full session (drop ops, JSON-before-speech, narrate-without-recording).

Wrap it in the 5 required guards (§8.4) and the **edits-ledger** verification surface from the locked UX (every edit shown verbatim; live-apply; undo until "Finish review"; sync to OmniFocus + Obsidian only at the end).

---

## 5. How to run it (compound-engineering plugin)

1. **`/plan`** (`compound-engineering:workflows:plan`) — turn §8 into an implementation plan, making the §8.5 stack/runtime decisions explicit and concrete.
2. **`/plan_review`** (or **`/deepen-plan`**) — harden the plan with parallel review/research before building.
3. **`/work`** (`compound-engineering:workflows:work`) — execute. Use the eval harness in `docs/coach/eval-local/` as your regression check; `/lfg` if you want the full autonomous loop.

---

## 6. Definition of done (MVP = kickoff → project-walk → commit)

- Voice-led living-canvas review per the UX spec; the coach drives turn progression (never re-confirms an explicit "next"/"move on").
- Edits apply live to the ledger and accumulate; **"Finish review" syncs** to OmniFocus + Obsidian; **undo** anything until then.
- Passes the harness end-to-end: a **full multi-turn session records every edit correctly**, relative dates are **resolved in code**, no **auto-applied** status changes, tone on-bar.
- **Validate any model swap over a full session** (`run_sessions.py`), never on isolated turns — single-turn pass ≠ session pass (§7 Finding 3).

## 7. Guardrails

- **Never put James's real OmniFocus projects** in artifacts or tests — use fictional, real-shaped ones (`docs/coach/eval-world-alex-mercer.md`).
- **Keep API keys out of the repo** (the eval harness reads them from env).
- If anything in the conversation design feels wrong as you build, flag it back to Claude — don't quietly change the prompt or the tone bar.
