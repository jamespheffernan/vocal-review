# Pith repo review + improvement plan (2026-07-02)

## Where the repo stands

Strong shape. Clean layering: `PithCore` (actor `ReviewEngine`, staged ops, commit gate) → `PithBackend` (profiles, factories) → `PithIntegrations` (brains, voice, OmniFocus, Obsidian) → thin SwiftUI app. ~16K LOC of core tests plus a real eval harness (`PithReplay` golden replay + hosted quality gate) — rare asset.

Recently landed on this branch:
- **Gemini 3.1 Flash Lite shipped as hosted default.** Gate PASS (median 0.884, provider-clean 5/5, ~1.5s/turn, 8.5× faster and ~50% cheaper than glm-5.2). Artifacts archived.
- **First-review UX fixes all landed** (commits `9aefd79`→`f848336`): rename/due-date capture, tag inference, rail color-coding, click-to-edit, model-trusted drops. The plan doc's checkboxes are stale, not the code.
- **OpenAI Realtime lane, Phases A–D built and wired.** 2,046 LOC + 337 test LOC (client, events, audio engine, session controller), injected via `direct-openai-realtime-test` profile. Phase E (live mic dogfood) not attempted.

Biggest liabilities, in order:
1. **~2,400 LOC sits uncommitted** (17 modified + 5 new files) — the whole realtime lane and the Gemini ship are one bad `git clean` from gone.
2. **No CI.** Every gate (unit tests, all-golden, dry-runs) is manual. Regressions land silently.
3. **Turn loop is single-shot.** Malformed LLM JSON, an OpenRouter stall (no request timeout/backoff), or the 180s transcriber timeout each drop the utterance with no retry and no preservation. Voice is the whole product; a lost turn is the worst failure.
4. **`ReviewCanvasModel` is a 1,342-line, 57-method god object** — mic, realtime binding, turn flow, commit phase all in one untestable lump.
5. **Docs sprawl:** 32 plan files, no index, no marker for superseded vs. authoritative.

## Plan (ordered)

1. **Commit the in-flight work.** Three logical commits: realtime lane (code + tests), Gemini ship (profile/policy/README), eval artifacts + plan docs. Verify build + full test suite first.
2. **Add CI** (`.github/workflows`): macOS runner, build + all three XCTest targets + `PithReplay all-golden` offline fixtures. No secrets needed; hosted gate stays manual.
3. **Harden the turn loop:** one schema-repair retry on malformed submit-turn JSON (feed the decode error back), explicit OpenRouter request timeout + single backoff retry, preserve the utterance on any turn failure so it resubmits without re-speaking.
4. **Phase E prep:** run `realtime-smoke`, then write the dogfood checklist (transcript display, playback latency, interruption, decline-at-commit, cost <$7, audit parity). The live mic run itself is yours.
5. **Split `ReviewCanvasModel`:** extract realtime event binding and the mic/turn state machine into tested components. Do after Phase E so the refactor doesn't churn under the dogfood.
6. **Docs hygiene:** `docs/plans/README.md` index (authoritative / superseded / done), tick the stale first-review checkboxes, README currency pass.

Not doing now: Phase F hardening (reconnect, device failover, cost warnings) until Phase E verdict; split-provider brains; Deepgram/Cartesia adapters.

## Post-plan review addendum (2026-07-02)

A three-agent adversarial review of the branch ran after the plan landed. Fixes applied: engine guardrail targetID aliasing, broader advance vocabulary with negation guard, rejected-proposals guardrail bypass, task-Someday auto-advance; realtime criticals (socket lifetime, cost guard, event-loop blocking, per-event error isolation, barge-in cancel, transcript accumulation); hardening gaps (voice-path draft restore, full trace preservation on thrown errors, cancellation propagation). Deferred Phase F items are listed in the Phase E checklist.

One deliberate non-fix: the deterministic affirmation matcher can consume a "sure"/"yes" that answers a model-asked free-text question at `awaitingDecision` (staging the review mark instead of the follow-up). Blocking it would reintroduce confirmation friction on the common path — immediacy wins until a live session shows the hijack actually happening.

## Items to review

- [ ] Commit the uncommitted branch work as three logical commits (step 1)
- [ ] CI scope: unit tests + offline all-golden only, hosted gate stays manual (step 2)
- [ ] Turn-loop resilience: JSON repair retry + request timeout + utterance preservation (step 3)
- [ ] Defer `ReviewCanvasModel` split until after Phase E dogfood (step 5 ordering)
