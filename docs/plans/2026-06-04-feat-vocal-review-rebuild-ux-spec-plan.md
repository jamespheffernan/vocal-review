---
title: "Vocal Review rebuild — voice-led GTD weekly review (UX spec)"
type: feat
date: 2026-06-04
status: draft
scope: UX + conversation design only (architecture → Codex; visual polish → later pass)
---

# 🎙️ Vocal Review — UX & Conversation Spec

Greenfield rebuild. Same intent as the old app, **zero code reused**. Native macOS app. This document
specifies the **experience, flow, and conversational brain**. It deliberately does **not** decide
architecture (Codex owns that) or final visual design (comes back to James for a polish pass).

---

## 1. What this is

A **native macOS app** that talks you through your **GTD weekly review**. You speak; it facilitates —
asking the right question at the right moment, absorbing messy spoken answers, and turning them into
clean, staged GTD operations against OmniFocus. Nothing is written until you confirm.

**One-liner:** a calm, David-Allen-trained GTD coach that runs your whole weekly review with you,
hands-mostly-free, and only commits changes when you say so.

**North-star feel (tone only; visuals later):** *calm focus.* The review is a slightly vulnerable
ritual — you're staring down every open loop in your life. The app's job is to remove dread and keep
momentum, not to nag.

---

## 2. Decisions locked in this session

| Decision | Choice | Why |
|---|---|---|
| Platform | **Native macOS app** | The old Tauri-spawns-Bun-CLI shell was brittle; the screen is an asset, not a terminal. |
| Old code | **Trash all of it** | Intent carries over; implementation does not. |
| Interaction model | **Voice-led, living canvas** | You mostly talk; the screen continuously reflects state (focus object, staged-changes rail, progress). |
| Review scope | **Full GTD review, staged delivery** | Becomes "the weekly review app," not a list reader. Project-walk is the MVP stage. |
| Voice stack | **One STT + one TTS + one offline fallback** | The old multi-provider fallback maze was the core pain. No cascade. **On-device first** (Apple Speech + AVSpeech); hosted seam later. |
| Turn-taking | **Swappable modes, feel-tested** | Build push-to-talk / tap-to-toggle / open-mic behind one interface; pick by feel, not upfront. |
| The crux | **The conversational brain** | What it asks, how it interprets, what the LLM receives — §7. This is where the product lives or dies. |
| Persona | **David Allen-trained GTD coach** | Authoritative on the method, calm and non-judgmental with the person. |
| Data system | **OmniFocus + Obsidian** | Tasks/projects in OmniFocus; project pages, timestamped notes, and the Someday/Maybe DB live in Obsidian. |
| Commit | **Per-stage** | Apply each stage's staged changes as you finish it — never one all-or-nothing commit. |
| Phrasing | **Start fully flexible** | LLM phrases everything; robotic repetition was the old version's defining flaw. |

**Explicitly out of scope here:** tech stack, data layer, threading, build/distribution mechanics
(Codex), and final colors/typography/motion (later visual pass). The "calm focus" mood is a tone
guide, not a visual brief.

---

## 3. The old app, and what we're fixing

The old app did **only step 8** of a real review (walk active projects), with a brittle
rule-parser-first → tiny-intent-enum → LLM-fallback pipeline, hard-coded question strings, and a
4-provider voice cascade with per-session disabling and timeout juggling. It never functioned reliably.

Three root failures we will not repeat:

1. **Robotic dialogue** — a fixed `next_action|skip|defer|complete|on_hold|brain_dump|note|chitchat|unknown`
   enum + hard-coded prompts. Real speech is multi-intent, self-correcting, and rambling. → **§7** replaces
   this with an LLM that owns understanding *and* speech, emitting many operations per utterance.
2. **Over-built voice I/O** — Deepgram + Cartesia + Whisper + `say`, all fighting. → **§8** mandates one
   STT, one TTS, one offline fallback.
3. **Wrong shape** — a CLI with TTS bolted on, driven by a desktop subprocess. → native app, voice-led
   canvas, the whole ritual.

---

## 4. The experience skeleton

The review is the **canonical 11-step GTD ritual** (verbatim from the David Allen Company checklist),
grouped into three stages, bookended by a kickoff and a commit gate.

```mermaid
flowchart TD
  K["Kickoff — orient + pick entry point"] --> GC
  subgraph GC["① GET CLEAR"]
    C1["1 Collect loose stuff"] --> C2["2 Inbox → zero<br/>(per-item Clarify tree)"] --> C3["3 Mind-sweep<br/>(trigger list, spoken)"]
  end
  GC --> GCur
  subgraph GCur["② GET CURRENT"]
    R4["4 Review action lists"] --> R5["5 Calendar look-back"] --> R6["6 Calendar look-ahead"] --> R7["7 Waiting-for list"] --> R8["8 Projects one-by-one<br/>(next-action GATE)"] --> R9["9 Checklists"]
  end
  GCur --> GCre
  subgraph GCre["③ GET CREATIVE"]
    Cr10["10 Someday/maybe<br/>(activate / keep / drop)"] --> Cr11["11 New ideas"]
  end
  GCre --> Commit["Commit gate — read-back + apply"]
  Commit --> Close["Close + reschedule next review"]
```

**Staged delivery (build order):**
- **MVP (Stage A):** Kickoff → Step 8 project-walk → Commit gate. The heart; voice shines; proves the brain.
- **Stage B:** Get Clear (inbox→zero + mind-sweep). The real inbox is small (a handful of *remaining* items — reads must exclude completed, §10), so the value here is the spoken **mind-sweep**, not bulk triage.
- **Stage C:** Get Current extras (action lists, calendar look-back/ahead via EventKit, waiting-for).
- **Stage D:** Get Creative (someday/maybe, new ideas) + checklists.

**Pacing & control (apply to every stage):**
- **One decision per turn.** Never stack questions. This single rule is what separates "coach" from "form."
- **Time-box + checkpoints.** Target 30–45 min (experienced) / 60–90 (first time). Checkpoint every ~5
  items or ~10 min: *"About a third through. Keep going, take a breather, or wrap and finish later?"*
- **Always resumable.** Staged state autosaves continuously. Quitting mid-review never loses work and
  never force-commits. *"We can stop any time — everything we've decided is saved."*
- **Low-friction default on hesitation.** When stuck, the app offers the easiest valid move ("park it on
  someday for now") rather than forcing resolution.
- **Skippable stages.** Kickoff lets you jump straight to projects, or run the full ritual. No stage is mandatory.

---

## 5. The living canvas (functional, not visual)

Voice leads; the canvas reflects. Per stage, the canvas shows the **focus object**, the **staged-changes
rail**, and **progress**. (Layout/aesthetics are the later pass — this is *what data is present and how it
updates*, so Codex can build the right state surface.)

| Region | Always shows | Updates when |
|---|---|---|
| **Focus pane** | The current object: a project (+ its tasks, flags, due/defer, last-reviewed) **and its Obsidian project page** (shown alongside — a column or a panel within the focus pane) · an inbox item · a waiting-for item · a someday item · a calendar event | The engine advances to the next object |
| **Staged rail** | Running list of staged operations, grouped by type, each with a one-line description and an inline retract ("×") | Any op is staged / retracted / confirmed |
| **Progress** | Stage + step ("Get Current · project 7 of 23"), time elapsed, items remaining | Every advance |
| **Transcript ribbon** | The last few spoken turns (you + assistant), live captions of your current utterance | Every turn |
| **Mic state** | Idle / listening / thinking / speaking — unambiguous, because turn-taking is the #1 confusion source | Turn-controller state changes |

**Click parity (agent-native principle):** anything the voice can do, the mouse can too — retract a staged
op, mark a task done, advance/go-back, edit a captured title, toggle mic mode. Voice is the lead input,
not the only one. This also makes the app usable when you can't talk.

---

## 6. Operation vocabulary (what the assistant can stage)

Grounded in the **verified** OmniFocus automation surface (omnijs primary; AppleScript for mark-reviewed;
EventKit for calendar; "waiting for" = a tag) **plus Obsidian as a second data sink** — project pages,
timestamped notes, and the Someday/Maybe DB live in the vault, not OmniFocus. Every op writes to a
**staging buffer**, never live, until commit (§9).

| Operation | GTD moment | OmniFocus mechanism (for Codex) | Confirm? |
|---|---|---|---|
| `capture_inbox(text)` | Mind-sweep, brain-dump, any "just capture it" | `new Task(name)` (omnijs) / parse-transport-text for bulk | no |
| `create_next_action(project, title, flag?, context_tag?)` | Project has no/clear next action | `new Task(name, project)` | no |
| `create_project(name, folder?, outcome)` | Multi-step inbox item; someday activation | `new Project(name, folder)` | no |
| `mark_task_done(task_ref)` | "that's done", review action lists | `task.markComplete()` | no |
| `set_project_status(project, active\|on_hold\|dropped\|done)` | Stalled / completed / abandoned project | `project.status = …` (drop = status, not `.drop()`) | **yes** (on_hold/dropped/done) |
| `mark_project_reviewed(project)` | Advancing past a reviewed project | **AppleScript**: set `last review date` = now, `next review date` = missing → auto-recompute | no (implicit on advance) |
| `set_defer_date / set_due_date(ref, date)` | "not till spring", deadline | `deferDate/dueDate = …` | no |
| `add_waiting_for(text, who?, since?)` | Delegated item | `new Task` + add tag `Waiting` (tag status OnHold) | no |
| `resolve_waiting_for(item_ref, received\|nudge)` | Waiting-for review | complete task, or add follow-up action | no |
| `add_note(project, text)` | Capture a thought on a project | **append a timestamped section to the project's Obsidian page** — the vault's `## Pulse Check — YYYY-MM-DD` convention — not the OF note | no |
| `move_to_someday(project)` / `activate_someday(item)` | Shelve a project / revive one | write to the **Obsidian Someday/Maybe DB** + drop from OF / recreate as an active OF project | **yes** (drop from OF) |
| `retract(staged_ref)` | "no, scratch that" | remove from staging buffer | no |

**Flow operations** (not staged — drive the engine): `advance · stay · go_back · clarify · wrap ·
checkpoint_response`.

**Notes / modeling:**
- **Someday/maybe lives in Obsidian, not OmniFocus.** Two databases (Obsidian Bases over note-per-item
  folders): a **general** one (`Someday-Maybe/`) and a **KitchenLux** one (`Someday-Maybe/KitchenLux/`).
  Shelving a project writes a note there (frontmatter-linked to its OF id) and **drops it from OmniFocus**;
  reviving recreates it as an active OF project. (Schema + which-DB routing → §13.)
- **Notes are an Obsidian write, not an OF write.** `add_note` appends a timestamped `## Pulse Check` section
  to the project's Obsidian page (which the focus pane also shows, §5).
- **2-minute rule** isn't an op — it's a *behavior*: the app says "do it now, I'll wait," you do it IRL,
  then confirm; at most a `capture_inbox`+`mark_task_done`.
- **Calendar** is read-only (EventKit). Calendar-derived items become `capture_inbox` /
  `create_next_action`. The app never writes your calendar.

---

## 7. The conversational brain ⭐ (the crux)

> This is the part to get right. Old app = rigid enum + hard-coded strings = robotic. New app = a
> deterministic engine for *structure* + an LLM for *understanding and speech*.

### 7.1 Core pattern: structure in code, brain in LLM

The validated 2025–26 production pattern (StateFlow / Pipecat Flows / LiveKit). **The engine owns *where*
you are; the LLM owns *what was meant* and *what to say*.**

```mermaid
sequenceDiagram
  participant U as You (voice)
  participant TC as TurnController
  participant STT as STT
  participant ENG as Engine (state machine)
  participant LLM as LLM (submit_turn)
  participant BUF as Staging buffer
  participant CV as Canvas
  participant TTS as TTS
  U->>TC: take turn (tap / hold / auto)
  TC->>STT: audio
  STT->>ENG: transcript (+ confidence)
  ENG->>LLM: context envelope (stage, focus, buffer, window, utterance)
  LLM->>ENG: operations[] + flow_signal + spoken_reply
  ENG->>ENG: validate flow_signal vs. legal transitions
  ENG->>BUF: stage ops (destructive → confirm first)
  ENG->>CV: update focus / staged rail / progress
  ENG->>TTS: spoken_reply
  TTS->>U: audio reply
  ENG->>ENG: apply flow_signal (advance / stay / clarify / wrap)
```

The engine keeps the LLM **on-rails** by constraining the tool schema to **what the current step allows**
and validating the returned `flow_signal` against legal transitions (illegal ones ignored). The model
decides the *local* move, never re-plans the whole review. This is what makes it both reliable and natural.

### 7.2 One combined call per utterance: `submit_turn`

Reject the old two-stage "classify intent, then look up a hard-coded reply" design. A spoken agent must
produce the reply **and** the structured ops from the **same understanding, in one round-trip** (latency,
§8). One forced tool call per turn:

```jsonc
submit_turn({
  "operations": [                      // 0..N — multi-intent decomposition lives HERE
    {
      "op": "create_next_action | mark_task_done | set_project_status |
             capture_inbox | add_waiting_for | set_defer_date | add_note | retract | …",
      "target_ref": "T2",              // short ref into the context's task/staged list (NEVER a raw OF id)
      "title": "Call the plumber",
      "date": null,
      "needs_confirmation": false,     // true for destructive/irreversible ops
      "confidence": 0.0                // 0..1; <0.6 → clarify instead of acting
    }
  ],
  "flow_signal": "advance | stay | go_back | clarify | wrap",
  "spoken_reply": "Got it — staging 'call the plumber'. Anything else here?",
  "clarifying_question": null          // required iff flow_signal == "clarify"
})
```

The **`operations` array IS the multi-intent decomposition** — the single biggest upgrade over the old
one-intent model. "Call the plumber, tile's done, and put the whole thing on hold till spring" → three
ops in one turn (`create_next_action`, `mark_task_done` ref=tile, `set_project_status` on_hold +
`set_defer_date`), read back as one confirmation.

### 7.3 What the LLM receives each turn (the context envelope)

Volatile state goes in the per-turn user message; the system prompt stays **static and cached**
(prompt-cache hit ≈ 40% latency cut).

```jsonc
{
  "stage": "per_project_review",
  "sub_step": "awaiting_decision",         // awaiting_decision | confirming | clarifying
  "progress": { "index": 7, "total": 23, "reviewed": 6 },
  "focus": {
    "project": { "id": "p_91", "name": "Kitchen remodel", "folder": "Home",
                 "status": "active", "remaining": 4, "last_reviewed": "2026-05-21",
                 "stalled": true },
    "tasks": [                              // cap ~6; ref is the load-bearing trick
      { "ref": "T1", "name": "Get quote from contractor", "flagged": false },
      { "ref": "T2", "name": "Pick tile", "flagged": false }
    ]
  },
  "staged_buffer": [                        // so the model can reference / retract
    { "ref": "S1", "op": "create_next_action", "project": "Kitchen remodel", "title": "Call plumber" }
  ],
  "recent_turns": [ /* last 3–5 turns ONLY, not the full transcript */ ],
  "utterance": "uh, I think... call the plumber, and tile's done",
  "asr_confidence": 0.82
}
```

Load-bearing choices:
- **`tasks[].ref` / `staged_buffer[].ref`** — short opaque refs ("T2", "S1"). The model returns
  `target_ref`; code resolves ref→real OmniFocus id. **Never** let the LLM emit raw OF ids (it hallucinates
  them). This is how "mark *it* done" and "scratch that" work.
- **`recent_turns` capped at 5** — reference resolution + corrections need a window, not the whole
  transcript (the full transcript is persisted separately for the user, §9).
- **`stalled` / `last_reviewed`** — lets the assistant *have an opinion* ("this one hasn't moved — still
  alive?") instead of asking blank questions.
- **`asr_confidence`** — gates *transcription*-level clarification ("did you say plumber or painter?")
  separately from *intent*-level clarification.

### 7.4 System prompt (draft — the assistant's character + rules)

Target 200–500 tokens, static/cacheable. Volatile state never goes here. Draft sections:

```
[PERSONA]
You are a GTD coach trained in David Allen's method — calm, expert, and exacting about the
method while warm with the person. You move the user through their weekly review one decision
at a time. Brief, encouraging, never chatty, never judgmental.

[SPOKEN STYLE — HARD RULES]
- spoken_reply is READ ALOUD by TTS. 1–2 sentences, ≤ ~30 words.
- ONE question per turn. Never stack questions.
- Plain spoken English: "five projects left", not "5 projects". No markdown/lists/emoji/URLs.
- Acknowledge in ≤3 words, then move: "Got it." "Done." "On hold."

[GTD METHOD]
- A next action is ONE concrete, physical, verb-first step. Outcomes (projects) ≠ actions.
- If the user states an outcome with no step, ask for the next physical action.
- Every active project must end the turn with a defined next action OR a conscious status change.
- "Brain dump / capture" = store verbatim to inbox; do NOT try to action it now.
- If a next action is vague, shrink the question: smallest next step → "decide X" or "find out Y".

[SAFETY — NON-NEGOTIABLE]
- You STAGE operations. NOTHING is written until the user commits at the end.
- NEVER say a change was saved/applied. Say "staged", "I'll note", "ready to add".
- Destructive/irreversible moves (complete, on-hold, drop) REQUIRE needs_confirmation=true and a read-back.
- confidence < 0.6 or ambiguous reference → flow_signal="clarify" with exactly ONE question. Do not guess.
- Don't invent operations from thinking-out-loud, disfluencies, or rambling. No decision → flow_signal="stay".

[OUTPUT]
Call submit_turn exactly once per turn. Never emit prose outside the tool call.
```

### 7.5 What questions the assistant asks (the facilitation banks)

**Design principle — hybrid, not hard-coded:** the **engine** knows *which step we're in and its intent*
(e.g. "processing an inbox item → ask Clarify Q2"); the **LLM** generates the *natural phrasing* and
handles the response, seeded by the canonical question banks below as **few-shot exemplars + per-step
intent**, not as strings read aloud verbatim. This gives reliability (right question, right moment) **and**
naturalness (adapts to context, never robotic) — the exact thing the old hard-coded `prompting.ts` got wrong.
**Start fully flexible:** let the LLM phrase *everything*, including kickoff, checkpoints, and the commit
gate. Robotic, repetitive phrasing was the defining flaw of the old version, so bias hard toward natural
variation; pin a step to fixed wording later only if that specific step proves it needs it.

**Inbox-processing Clarify tree** (steps 2 & 3 — the heart of Get Clear):

```
ITEM → Q1 "What is this one?"
     → Q2 "Is there anything you need to do about it? Yes or no."
            └ NO → trash / reference / someday-maybe?
     → Q3 (multi-step only) "What would 'done' look like, in one sentence?"  → defines a PROJECT
     → Q4 "Is this one step, or several?"   └ several → create project, then define its first action ↓
     → Q5 "What's the very next physical action? Start with a verb."
            └ vague → "If you sat down to do it now, what would your hands do first?"
                    → still stuck → "Is the next move to DECIDE something, or FIND something OUT?"
     → Q6 "Could you knock that out in under two minutes? If so, do it now — I'll wait."   ← momentum engine
     → Q7 "Are you the right person, or should someone else have this?"  └ delegate → waiting-for (who + when)
     → Q8 "Specific day, or just as soon as you can? Calendar or next-actions?"
```

**Per-stage spoken question banks** (short, one decision per turn — full set lives in the appendix):

- **Kickoff:** *"You've got twenty-three active projects and a few things in your inbox. Want to clear the
  inbox first, or jump straight into projects?"*
- **Mind-sweep (trigger-list driven, NOT a blank "what's on your mind"):** read 2–4 triggers per turn,
  pause for capture. *"Any commitments or promises to people you haven't captured?" … "Home stuff —
  repairs, maintenance, anything nagging?" … "Anyone owe you something — replies, money, deliverables?"*
- **Project walk — the core gate first:** *"Does Kitchen remodel have a clear next action? Yes or no."* →
  no → *"What's the very next physical step?"* → stalled → *"This one hasn't moved. Blocked, waiting on
  someone, or gone cold?"* → over-stuffed → *"This feels big. What does done look like — and what's the
  single next move?"*
- **Waiting-for:** *"You're waiting on the contractor's quote since the third. Still outstanding? Want me to
  add a nudge?"*
- **Someday/maybe:** *"'Learn Italian' — pull it active now, keep it parked, or drop it?"*
- **Get creative:** *"Head's clear now — any new idea worth capturing? Big or half-baked, all welcome."*
- **Commit gate:** *"I've got four changes staged: two new actions, one on-hold, one inbox note. Commit
  them to OmniFocus?"*

**Escalation — Natural Planning Model** (gated behind consent, for tangled projects only):
*"This one's knotty. Want two minutes to plan it properly?"* → Purpose → Vision → Brainstorm → next action.

### 7.6 How it interprets messy speech (interpretation patterns)

| Pattern | Behavior |
|---|---|
| **Multi-intent** | Decompose into several `operations` in one turn; read back as one combined confirmation. |
| **Reference resolution** | "mark *it* done", "the second one" → `target_ref` from the context's ref list; ambiguous → clarify, never guess. |
| **Corrections / retractions** | "no, scratch that" → `{op:"retract", target_ref:"S1"}` against the staged buffer (always in context); plus a fresh op if restated. |
| **Low confidence** | Two gates: shaky transcription (`asr_confidence` low) → "did you say X or Y?"; shaky intent (`confidence<0.6`) → one clarifying question. |
| **Thinking-pauses / rambling** | Disfluencies don't spawn ops. No decision present → `stay` + a gentle nudge. (This is why turn-taking, §8, must survive pauses.) |
| **Avoidance / paralysis** | After ~2 stuck attempts on one item, offer the escape valve: "Want to park it and move on?" Then respect it — don't nag. |
| **Chit-chat / tangent** | Acknowledge briefly, steer back. Never rude, never derailed. |

### 7.7 Read-back & confirmation (voice-tuned)

- **Confirm only destructive/irreversible ops** (complete, on-hold, drop) and low-confidence ops — not
  every move. Pattern: object + verb + one yes/no. *"Mark Kitchen remodel complete — sure?"*
- **Non-destructive ops get a ≤3-word ack** ("Staged that."), to keep pace.
- **Commit gate reads back by type counts**, never a 12-item spoken list (TTS-hostile): *"Four changes —
  two actions, one on-hold, one note. Commit?"*

---

## 8. Voice I/O & turn-taking

**Principle: one STT, one TTS, one offline fallback. No cascade.** (The old 4-provider maze is the
anti-pattern we're deleting.)

**Latency budget (design target):** mouth-to-ear **< ~1,100 ms** feels natural; **> ~1,400 ms** feels
broken. Component split: STT/endpoint ≤ 500 ms · LLM first-token ≤ 750 ms · TTS first-audio ≤ 250 ms.

**Provider shortlist (Codex picks; these ground the quality bar):**
- **STT:** Deepgram Flux (conversational end-of-speech detection — survives thinking-pauses) is the hosted
  recommendation; **on-device Apple Speech (SpeechAnalyzer/SpeechTranscriber)** is the zero-key, private,
  free alternative. → **open question §13.**
- **TTS:** Cartesia Sonic-3 or ElevenLabs Flash (natural, low first-audio) hosted; **AVSpeechSynthesizer**
  on-device. Offline fallback = on-device, always.

**Turn-taking — swappable by design (your call to feel-test):** define **one `TurnController` interface**
(`start · onPartial · onEndpoint · cancel`) so all three modes are drop-in and A/B-comparable. Generation
of `spoken_reply` is identical across modes; only the controller changes.

| Mode | Feel | Build cost | Default? |
|---|---|---|---|
| **Push-to-talk** (hold) | Predictable; user owns the pauses — best for rambling | Easiest; no endpointer/barge-in | Safe default A-leg |
| **Tap-to-toggle** + VAD | More hands-free; can cut off a thinker | Medium (VAD 300–500 ms, barge-in <200 ms) | Strong contender (your earlier lean) |
| **Open-mic** continuous | Most natural, full-duplex | Hardest (needs echo cancellation or it self-barges) | Experiment arm |

**Mic-state must be unmistakable on the canvas** (idle / listening / thinking / speaking) — turn ambiguity
is the #1 voice-UX failure.

---

## 9. Safety & trust model

The app writes to your real task system. Trust is the product.

1. **Stage everything; write nothing until commit.** All ops live in a buffer.
2. **Destructive ops confirmed inline** (complete / on-hold / drop), always.
3. **Commit gate** with spoken type-count read-back. Granularity (one final commit vs. commit-per-stage) →
   **open question §13**; recommend per-stage for a long full review so it's never all-or-nothing.
4. **Continuous autosave of staged state** → quit/crash never loses work, never force-writes; fully
   resumable.
5. **Never claim a write that didn't happen** — system-prompt rule + code never lets the LLM touch
   OmniFocus directly.
6. **Full transcript + staged/applied record persisted** every session (the old app's one good instinct —
   keep it). Markdown export.
7. **Undo** — retract staged ops anytime pre-commit; post-commit, surface what changed so the user can
   reverse in OmniFocus.

---

## 10. Edge cases & recovery (UX-level)

| Case | Handling |
|---|---|
| **Inbox count must exclude completed** | The real inbox is small (~a handful of *remaining* items). An earlier "hundreds of items" read counted completed tasks too — OF reads MUST filter to remaining/incomplete or the app will wildly over-state the inbox and waste the user's time. With a correct count, inbox-to-zero is quick; the value in Get Clear is the spoken mind-sweep. |
| **Mishear** | `asr_confidence`-gated re-ask, not a wrong write. Captions on canvas let the user catch it visually. |
| **No active projects / empty stage** | Acknowledge, skip the stage gracefully, offer the next. |
| **Interruption / quit mid-review** | Autosaved; on relaunch: "Pick up where you left off — project seven of twenty-three?" |
| **Provider failure (network STT/TTS down)** | Fall to the single on-device fallback, tell the user once, continue. No cascade, no per-session-disable juggling. |
| **Ambiguous reference** | Clarify with one question; never guess a destructive op. |
| **Avoidance loop** | Cap at ~2 attempts, offer to park, respect the choice. |
| **Long thinking-pause** | Turn controller must not cut off (why push-to-talk is the safe default). |
| **OmniFocus not running / Automation denied** | Detect, explain the one permission to grant, offer a retry. (Permission model → §11.) |

---

## 11. Onboarding & setup

First-run is a few permission grants and one voice test — nothing else.

1. **Microphone** (speech).
2. **Automation / Apple Events → OmniFocus** (read/write your tasks). Explain plainly; handle denial.
3. **Calendar / EventKit** (look-back/look-ahead). Optional; only needed for Get Current steps 5–6.
4. **Obsidian vault access** (read/write project pages, timestamped notes, the Someday/Maybe DB) — direct
   filesystem access to the vault or via an Obsidian plugin/URI (mechanism → §13).
5. **Pick a voice + turn-taking mode**, then a 10-second "say anything" round-trip so the user *hears* it
   work before the first real review.
6. **Enable Omni Automation** in OmniFocus if off.

**Surfaced for Codex (architecture-affecting):** talking to OmniFocus via Apple Events means the **App
Sandbox decision gates distribution** — non-sandboxed (direct download, no Mac App Store) vs. sandboxed
with a fragile Apple-Events temporary-exception entitlement. Decide early; it shapes everything. EventKit
works sandboxed.

---

## 12. Testability (so we can iterate the questions & feel-test turn-taking)

You specifically want to iterate on *what it asks* and *how turns feel*. Build the eval loop early.

- **Transcript replay (fast inner loop, CI):** feed saved utterances back through the `submit_turn` brain
  with a frozen context envelope; assert on emitted `operations` + `flow_signal`. Pure text, deterministic.
- **Golden op-sets:** ~30–50 real review utterances (rambles, multi-intent, "scratch that", "mark it
  done") with hand-labeled expected operations. Regression net for decomposition + reference resolution.
- **Prompt versioning:** system prompt + few-shots in versioned files; stamp each transcript with the
  version that produced it. A/B question phrasings by swapping versions against the fixed golden set.
- **Simulated reviewer (nightly):** a user-sim LLM role-plays a rambling reviewer; a judge LLM scores the
  transcript on a rubric (right ops, ≤1 question when unsure, never claimed a write, replies ≤2 sentences,
  destructive ops confirmed).
- **"Feels-good" metrics:** spoken-reply length distribution (≤30 words), questions-per-turn (≤1),
  turns-to-decision per project, false-clarify rate, destructive-confirm coverage (must be 100%),
  end-to-end turn latency p50/p95 vs. budget.
- **Turn-taking A/B is a *separate* arm:** swap the `TurnController`, hold the prompt fixed — latency &
  feel, not phrasing, is what moves.

---

## 13. Handoff & open questions

**→ Codex decides (architecture):** language/UI framework (Swift/SwiftUI assumed), how it talks to
OmniFocus (omnijs via Apple Event `evaluate javascript`, AppleScript for mark-reviewed), EventKit
integration, sandbox/distribution model, LLM provider + model for the `submit_turn` brain, STT/TTS
wiring, the staging-buffer/autosave data layer, threading/latency engineering, the `TurnController`
implementation.

**→ Comes back to James (later):** full visual design — the "calm focus" execution: palette, typography,
the voice-orb/waveform, the canvas layout, motion, the staged-rail and mic-state visuals.

**Resolved in review (2026-06-04):**
1. **Voice stack** → start **on-device** (Apple Speech + AVSpeech); design the seam so a hosted upgrade
   (Deepgram Flux + Cartesia) drops in later.
2. **Commit granularity** → **per-stage**.
3. **Someday/maybe** → an **Obsidian Someday/Maybe DB** (write the project there, drop it from OmniFocus;
   activating pulls it back into OF) — not an OF status.
4. **Question phrasing** → **start fully flexible / LLM-generated**; robotic repetition was the old flaw.
5. **MVP cut** → **Stage A** (kickoff → project-walk → commit); Get Clear (inbox + mind-sweep) is Stage B.
6. **Persona** → a **David Allen-trained GTD coach**.

**Obsidian integration — what we found (2026-06-04):**
- **Two Someday/Maybe databases**, both **Obsidian Bases** over one-note-per-item folders:
  - **General:** folder `Someday-Maybe/`, view `Inbox/Someday-Maybe.base`.
  - **KitchenLux:** folder `Someday-Maybe/KitchenLux/`, view `KitchenLux Someday-Maybe.base`.
- **OF ↔ Obsidian mapping is by id in note frontmatter** (resolves the old mapping question): each item note
  carries `omnifocus-project-id` (general) / `OF-ID` (KitchenLux) and a `base:` link into its Base; many notes
  also embed the OF id in the filename. An **existing sync already maintains this** (`Sync Hash`, `notion-id`,
  the `OmniFocus Sync/` folder, the "move to someday maybe" OF button) — **reuse it; don't reinvent.**
- **Timestamped notes already have a convention:** item pages accrue `## Pulse Check — YYYY-MM-DD` sections;
  `add_note` should append in that style.

**Still to pin down (Codex):**
1. **Write path — prefer sandbox-friendly.** James is open to a sandbox-compatible mechanism (hook the
   existing sync, an Obsidian plugin/URI, etc.) over direct vault-file edits, *as long as it achieves the same
   ends*. Favor that — it keeps the App Store / sandbox door open (§11).
2. **"Drop from OF" semantics** when shelving to someday: dropped-status vs. delete (the existing sync likely
   already defines this — confirm against it rather than choosing fresh).
3. **General vs. KitchenLux routing:** how the assistant decides which Someday/Maybe DB a shelved project goes
   to (e.g. KitchenLux-tagged/foldered → KitchenLux DB, else general).

---

## 14. References

**GTD method (facilitation banks, Clarify tree, tone):**
- [GTD Weekly Review Checklist — official PDF](https://gettingthingsdone.com/wp-content/uploads/2014/10/Weekly_Review_Checklist.pdf)
- [Incompletion / Mind Sweep Trigger List — official PDF](https://gettingthingsdone.com/wp-content/uploads/2014/10/Mind_Sweep_Trigger_List.pdf)
- [The Clarify Stage, Explained — FacileThings](https://facilethings.com/blog/en/the-clarify-stage-of-gtd-explained) · [Natural Planning Model](https://gettingthingsdone.com/2024/11/the-natural-planning-model/)
- [GTD Weekly Review guide (2026) — Asian Efficiency](https://www.asianefficiency.com/productivity/gtd-weekly-review/)

**OmniFocus automation (verified live vs. OmniFocus 4.8.11):**
- [Omni Automation — Project](https://omni-automation.com/omnifocus/project.html) · [Task](https://omni-automation.com/omnifocus/task.html) · [Database](https://omni-automation.com/omnifocus/database.html) · [Tag](https://omni-automation.com/omnifocus/tag.html) · [Perspective](https://omni-automation.com/omnifocus/perspective.html)
- [Mark-reviewed via AppleScript (next-review-date = missing → auto-recompute)](https://discourse.omnigroup.com/t/automation-to-mark-as-reviewed-and-set-next-review-date-to-specific-date/55902)
- Calendar = EventKit (`EKEventStore`), not OmniFocus. "Waiting for" = `Waiting` tag w/ status OnHold.

**Voice agent brain (pattern, prompts, stack, latency, testability):**
- [StateFlow: state-driven LLM workflows](https://arxiv.org/html/2403.11322v1) · [Pipecat Flows](https://docs.pipecat.ai/guides/features/pipecat-flows) · [LiveKit turn detection](https://livekit.com/blog/turn-detection-voice-agents-vad-endpointing-model-based-detection)
- [Deepgram Flux](https://deepgram.com/learn/introducing-flux-conversational-speech-recognition) · [Cartesia vs OpenAI TTS](https://www.cartesia.ai/vs/cartesia-vs-openai-tts) · [Twilio voice latency budgets](https://www.twilio.com/en-us/blog/developers/best-practices/guide-core-latency-ai-voice-agents)
- [VoiceInfra prompt-engineering guide](https://voiceinfra.ai/blog/voice-ai-prompt-engineering-complete-guide) · [OpenAI function calling](https://developers.openai.com/api/docs/guides/function-calling) · [Braintrust voice eval](https://www.braintrust.dev/articles/best-voice-agent-evaluation-tools-2025)
