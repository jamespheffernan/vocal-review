# Realtime Phase E dogfood checklist (2026-07-02)

Live-mic gate for the `direct-openai-realtime-test` profile. Phases A–D are built, tested, and committed (043de79); this run decides whether the lane graduates from scaffolding to usable. Work through the setup once, then the checklist in one sitting.

## Setup

```sh
xcodebuild -project Pith.xcodeproj -scheme Pith -configuration Debug -derivedDataPath build build
launchctl setenv PITH_ENABLE_DEV_PROFILES 1
launchctl setenv PITH_PROFILE direct-openai-realtime-test
open -n ./build/Build/Products/Debug/Pith.app
```

Preflight (no app, no mic — proves credentials and model access):

```sh
./build/Build/Products/Debug/PithReplay realtime-smoke --verbose
```

Session log lands in `~/Library/Application Support/Pith/Sessions/<UUID>.json`; audit in `Audits/<UUID>.md`. Cost guard thresholds: warn at $7, stop at $10.

## Items to review

- [x] `realtime-smoke` succeeds: prints status=ok, usage tokens, and estimated cost — verified 2026-07-02, `resp_Dx9IqmQDDBQ6RH3loxJs0`, $0.000408
- [ ] App launches on the realtime profile with mic permission granted (no Parakeet subprocess spawned)
- [ ] Speaking a turn shows the user transcript in the ribbon within ~2s of end of speech
- [ ] Assistant reply plays as audio AND appears as coach transcript, matching the staged-line text
- [ ] Semantic VAD ends the turn on natural pauses without clipping mid-sentence
- [ ] Interrupting mid-playback stops audio promptly and the next capture starts clean (no stale buffer replayed)
- [ ] Staging works end to end: a spoken decision stages the op in the rail with correct kind/target
- [ ] Retraction by voice removes the staged op
- [ ] "Move on" / affirmation advances focus in the same turn (immediacy rule — no confirmation round-trip)
- [ ] Commit gate: decline by voice, session ends with zero external writes (check audit ledger)
- [x] Real-data no-write run: full traversal on real OmniFocus/Obsidian data, decline at gate, audit exported — PASS 2026-07-02: 34/34 focus objects, 28/28 review marks staged, 0 provider errors, 0 commits. Took three fixes to get here: prefer function-call args over prose (b0afe00), enable planning helpers on the profile (cfad2f1)
- [ ] Audit structure matches a hosted-profile audit (same sections, staged ledger, event names)
- [ ] Total session cost stayed under $7 (read usage from session JSON; note actual figure)
- [ ] Latency feel: end-of-speech to first audio is subjectively conversational (note rough seconds)

## Failure notes

Record anything that fails here with the session UUID — the session JSON's `events[]` (`operation.proposed`, `turn.deterministicPreflight`, `flow.applied`) and the WebSocket event log are enough to diagnose most issues offline. Phase F (reconnect, device failover) starts only after this list has a verdict.

## Pre-dogfood review fixes (2026-07-02)

An adversarial review of the never-live-tested lane found and fixed, before this checklist runs:

- Socket moved off `.llmDefault` (its 300s resource timeout killed any session at exactly 5 minutes) onto a dedicated long-lived URLSession.
- The $7/$10 cost guard now exists: usage accumulates per response, warns once at $7, hard-stops the session at $10. `close()` is now actually called on model teardown.
- Playback drain no longer blocks the event loop — barge-in and errors process during the audio tail.
- Per-event handler errors (malformed function args, one bad audio chunk) no longer tear down the whole session.
- Barge-in sends `response.cancel` and suppresses late audio deltas from the cancelled response.
- User transcript deltas accumulate (the draft box was showing only the last fragment).

Known-open, deliberately deferred to Phase F — expect these during the dogfood:

- Echo cancellation is split across two AVAudioEngines with `try?` — watch for the coach interrupting itself off speaker output, or whisper-quiet playback (use headphones for the first run).
- No device/route-change handling: unplugging headphones mid-session can silently kill capture.
- No `conversation.item.truncate` on barge-in (server-side transcript may include unspoken tail).
- Unbounded audio buffering on a stalled socket; repeat-while-speaking can glitch; text-lane (`realtime-smoke`) timeout can hang on a dead-quiet socket.
