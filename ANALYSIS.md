# Vocal Review — Technical Analysis

## 1. First Impressions

This is a genuinely good product idea targeting a real, painful friction point. Weekly reviews are the single most important GTD habit — and the one most people skip. The reason is always the same: it feels like homework. Sitting down with a task manager, reading through lists, typing responses — it's cognitively heavy and unrewarding.

Voice changes the interaction model fundamentally. Instead of "review 47 projects in a list," you get a conversation: "Let's talk about KitchenLux. Last week you completed the outreach batch. What's the next move?" That's closer to how David Allen actually runs reviews with coaching clients — conversational, not clerical.

What excites me most: this could make the weekly review feel like a 20-minute debrief instead of a 90-minute slog. That's not incremental improvement — that's the difference between a habit that sticks and one that dies.

The OmniFocus specificity is a strength, not a limitation. Trying to support every task manager would kill the MVP. OmniFocus users are exactly the kind of GTD-serious people who'd pay for this.

## 2. Architecture Recommendations

### Speech-to-Text (STT)

**Recommendation: Deepgram Nova-3 for real-time, OpenAI Whisper API as fallback.**

- Deepgram Nova-3 gives you streaming transcription with <300ms latency. For a conversational interface, latency is everything — waiting 3 seconds for Whisper to process a chunk kills the flow.
- Whisper (API, not local) is the fallback for batch processing or if you want to re-transcribe session recordings for the summary.
- Don't run Whisper locally unless you're on Apple Silicon with CoreML — the latency is terrible otherwise, and you're burning compute for no reason.
- AssemblyAI is fine but more expensive for equivalent quality. No compelling reason to pick it over Deepgram.

### Text-to-Speech (TTS)

**Recommendation: Cartesia Sonic for the MVP, ElevenLabs as the premium upgrade.**

- Cartesia Sonic has the best latency-to-quality ratio right now. Sub-200ms time-to-first-byte. For a conversational assistant, this matters more than voice quality.
- ElevenLabs produces more natural speech but has higher latency and costs 3-5x more. Save it for a "premium voice" option later.
- OpenAI TTS is good but not great — the voices sound slightly robotic compared to Cartesia/ElevenLabs, and the API doesn't support streaming well enough for real-time conversation.

### Dialogue Management

**Recommendation: Hybrid — LLM-driven conversation with a deterministic state machine for review progression.**

This is the most critical architectural decision. Pure LLM-driven dialogue will hallucinate review steps, skip projects, and lose track of where you are. Pure state machine will feel robotic and inflexible.

The right answer:

- **State machine** owns the review workflow: which phase you're in (Inbox → Projects → Waiting-For → Someday → Contexts → Review Complete), which project is current, what's been reviewed vs. skipped.
- **LLM** generates the actual conversational prompts, interprets user responses, and decides sub-actions (create task, mark reviewed, skip, defer).
- The state machine constrains the LLM: "You are currently reviewing project X. The user's last response was Y. Generate the next conversational prompt." The LLM never decides what project to review next — the state machine does.

This is the same pattern as Ratchet: the program decides WHEN and WHETHER, the LLM decides WHAT and HOW to say it.

### OmniFocus Integration

**Recommendation: Omni Automation (JavaScript for Automation) via URL scheme, with the existing `of` CLI as a read layer.**

- **Read path:** The `of` CLI (`~/.bun/bin/of`) already handles listing projects, tasks, contexts. Use it for pulling the review data.
- **Write path:** Omni Automation via `omnifocus:///omnijs-run?script=...` URL schemes. This is the officially supported automation API, works headlessly, and gives you full CRUD on projects/tasks/tags.
- **Don't use AppleScript/JXA** for writes — it's fragile, poorly documented for OmniFocus 4, and Apple keeps deprecating parts of the scripting bridge.
- **Don't try to use the OmniFocus database directly** — it's a custom format and Omni Group explicitly discourages it.

### Runtime & Framework

**Recommendation: TypeScript, Bun, local macOS app (not web).**

- This is inherently a macOS app — it needs OmniFocus access, microphone access, and local-first is the right model for something handling your task data.
- Bun for the runtime (fast startup, good TypeScript support, native SQLite for session state).
- For the voice interface: a minimal Electron/Tauri window showing the current project context + a big "listening" indicator. The visual component is a companion, not the primary interface.
- Alternative: pure CLI with system audio. Less polished but faster to ship. Start here for MVP.

## 3. Critical Design Decisions

### Which voice stack and runtime constraints?

**Deepgram Nova-3 (streaming STT) + Cartesia Sonic (streaming TTS) + Claude/GPT-4o for dialogue generation.**

Runtime: macOS-only, TypeScript/Bun, local process. Latency budget: <1.5 seconds from end-of-user-speech to start-of-assistant-speech. This is achievable with streaming STT + streaming TTS + a fast LLM (GPT-4o-mini or Claude Haiku for the conversational turns, with Opus/GPT-4o for complex decisions like "should this project be deferred?").

### How should confirmations work for destructive or bulk changes?

**Three tiers:**

1. **No confirmation:** Marking a project as "reviewed" (non-destructive, reversible).
2. **Verbal confirmation:** Creating a new task, changing a due date. Assistant reads back: "I'll add 'Call supplier about copper pans' to KitchenLux with a due date of Monday. Sound good?"
3. **End-of-session confirmation:** All changes are staged, not committed, until the review summary. User gets a full list: "Here's everything we changed today: 3 new tasks, 2 projects marked reviewed, 1 project deferred. Commit all?" This is the safety net.

Bulk changes (like "defer all projects in this folder") should always hit tier 3.

### What minimum OmniFocus fields are required?

**Project level:** Name, status (active/on-hold/dropped/completed), folder path, last review date, review interval, note (first 200 chars), count of remaining tasks, next action title.

**Task level (for the current project's tasks):** Title, status, due date, defer date, flagged, context/tag, note (first 200 chars).

**Not needed for MVP:** Attachments, custom perspectives, forecast data, completed task history.

### Should session transcripts be stored?

**Yes. Always. Non-negotiable.**

Store the full transcript (user speech + assistant speech + all actions taken) as a timestamped markdown file. Location: `~/Documents/Vocal Review/sessions/YYYY-MM-DD.md`.

Reasons:
1. Accountability — "what did I decide last week?" is a common question.
2. Debugging — when the assistant misinterprets something, you need the transcript.
3. Pattern analysis — over time, you can see which projects always get deferred, which contexts are stale, etc.
4. The transcript IS the session summary with minimal extra processing.

### What does a "successful" weekly review look like in measurable terms?

**Quantitative:**
- Every active project has been seen (reviewed or explicitly skipped — no orphans).
- Every project marked "reviewed" has a defined next action.
- Zero waiting-for items without a "who/what/when" captured.
- Session completed in <30 minutes (if consistently >45, the UX is failing).

**Qualitative:**
- User ends the session feeling lighter, not heavier.
- User could articulate their top 3 priorities for next week if asked.
- No "I forgot about that" moments in the following week for any reviewed project.

## 4. Risk Assessment

### Hardest Technical Challenges

1. **Latency chain.** STT → LLM → TTS is three network round trips minimum. If any one of them is slow, the conversation feels broken. Mitigation: streaming everything, using fast models for routine turns, pre-generating common prompts.

2. **Voice Activity Detection (VAD).** Knowing when the user has finished speaking is surprisingly hard. Too aggressive = cuts them off mid-sentence. Too passive = awkward 3-second silences. Deepgram's endpointing helps but isn't perfect. You'll need to tune this per-user.

3. **Intent extraction from natural speech.** "Yeah, that one's fine, but actually can you push it to next month and also add a thing about calling Sarah" contains three distinct actions. The LLM needs to parse this reliably. This is where GPT-4o/Claude shines over cheaper models.

4. **OmniFocus state sync.** If the user modifies OmniFocus during the review (on their phone, say), the session state goes stale. Mitigation: re-read project state before each project transition, not just at session start.

5. **The "just one more thing" problem.** GTD reviews naturally trigger brain dumps. The system needs to handle "oh wait, I just remembered I need to..." gracefully — capture it, don't derail the review flow.

### What Could Go Wrong

- **Voice fatigue.** Talking for 30+ minutes is tiring. The assistant needs to be concise — no 200-word monologues.
- **Privacy.** People are weird about saying their task lists out loud. If you're in a coffee shop, voice review is a non-starter. Need a text fallback mode.
- **Over-engineering the MVP.** The temptation to build "the perfect conversational AI" is strong. Ship a dumb version first — even a script that reads project names and waits for "next/skip/done" is useful.

## 5. MVP Scope Refinement

### The README's MVP boundary is almost right. Adjustments:

**Add to MVP:**
- Session transcript storage (it's trivial and essential for trust).
- Text input fallback (for when voice isn't appropriate). Just a text box that feeds the same dialogue system.
- "Brain dump" capture mode — a way to quickly dump thoughts that get processed into inbox items at the end.

**Cut from MVP:**
- "Create basic next actions" is too vague. Scope it to: "Create a next action with a title and optional context/tag." No due dates, no defer dates, no notes in v1.
- "Mark projects as reviewed" — start with read-only. Just tracking which projects you've looked at, without writing back to OmniFocus. This eliminates the entire write-path complexity for v1. Add OmniFocus writes in v1.1 once the conversation flow is solid.

**Revised MVP:**
1. Load OmniFocus project list (read-only via `of` CLI)
2. Voice-guided walkthrough of each active project
3. Capture decisions as text (next actions, deferrals, notes) — stored in session transcript
4. Session summary at end (markdown file)
5. Text input fallback

That's it. No OmniFocus writes. No fancy UI. A CLI that talks to you about your projects and writes down what you decide.

## 6. Competitive Landscape

### Direct Competitors

Essentially none. Nobody is doing voice-first GTD reviews. This is greenfield.

### Adjacent Products

- **Focuster / Sunsama / Reclaim.ai** — AI-powered daily planning, but text-first and not GTD-specific. They optimize scheduling, not the review ritual.
- **OmniFocus itself** — Has a built-in Review perspective. It's functional but feels like checking boxes, not thinking. That's exactly the gap Vocal Review fills.
- **Otter.ai / Fireflies** — Meeting transcription with action item extraction. Similar STT→action pipeline, but for meetings, not personal reviews.
- **ChatGPT Voice Mode** — Technically you could do a GTD review with ChatGPT voice. But it has no OmniFocus integration, no state tracking, no review workflow. It's a general assistant, not a GTD tool.

### What To Learn From Them

- **Sunsama's onboarding** is excellent — they teach you the methodology as you use the tool. Vocal Review should do the same: the first review should include brief explanations of why each step matters.
- **Otter's speaker detection** — if Vocal Review ever supports two-person reviews (GTD coaching scenario), speaker diarization becomes important.
- **ChatGPT's conversation pacing** — they've solved the "when to speak vs. when to wait" problem reasonably well. Study their VAD tuning.

## 7. Implementation Roadmap

### Phase 0: Proof of Concept (1 week)
- CLI script that reads OmniFocus projects via `of` CLI
- Hardcoded review prompts (no LLM yet) — literally reads project names aloud via `say` command
- Records user responses via system microphone → Whisper API → text
- Outputs a markdown session transcript
- **Goal:** Validate that the core loop (hear project → speak response → capture) feels natural enough to continue.

### Phase 1: Conversational MVP (2-3 weeks)
- Replace hardcoded prompts with LLM-generated conversation (Claude Haiku or GPT-4o-mini)
- Add Deepgram streaming STT (replace batch Whisper)
- Add Cartesia TTS (replace macOS `say`)
- Implement the state machine (review phases, project traversal, skip/done/defer)
- Text input fallback
- Session transcript with action items extracted
- **Goal:** A usable weekly review tool that one person (you) actually uses every week.

### Phase 2: OmniFocus Write-Back (1-2 weeks)
- Implement Omni Automation writes (mark reviewed, create tasks)
- Staged commits with end-of-session confirmation
- Brain dump capture → OmniFocus inbox
- **Goal:** The review actually changes your OmniFocus state, not just generates a transcript.

### Phase 3: Polish & Distribution (2-3 weeks)
- Minimal GUI (Tauri or Electron) — project context display, listening indicator, session history
- Settings: voice selection, review order preferences, which folders to include/skip
- Error recovery (network drops, OmniFocus not running)
- Package as a macOS app or Homebrew formula
- **Goal:** Something you could give to another OmniFocus user and they'd find it useful without hand-holding.

### Phase 4: Growth Features (ongoing)
- Multi-user voice profiles
- Analytics dashboard (review consistency, project velocity, common deferrals)
- Integration with calendar (flag projects with upcoming deadlines)
- "Quick review" mode — only flagged/overdue projects, 10-minute version
- Siri Shortcuts integration for "Hey Siri, start my weekly review"

---

*Analysis prepared for the Vocal Review project. Opinionated by design — push back on anything that doesn't match your instincts.*
