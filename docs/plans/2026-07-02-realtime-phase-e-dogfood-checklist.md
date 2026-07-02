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
- [ ] Real-data no-write run: full traversal on real OmniFocus/Obsidian data, decline at gate, audit exported
- [ ] Audit structure matches a hosted-profile audit (same sections, staged ledger, event names)
- [ ] Total session cost stayed under $7 (read usage from session JSON; note actual figure)
- [ ] Latency feel: end-of-speech to first audio is subjectively conversational (note rough seconds)

## Failure notes

Record anything that fails here with the session UUID — the session JSON's `events[]` (`operation.proposed`, `turn.deterministicPreflight`, `flow.applied`) and the WebSocket event log are enough to diagnose most issues offline. Phase F (reconnect, device failover, cost warnings) starts only after this list has a verdict.
