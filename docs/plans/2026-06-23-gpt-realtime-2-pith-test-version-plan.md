---
title: GPT-Realtime-2 Test Version Of Pith
type: feat
date: 2026-06-23
status: reviewed-draft
---

# GPT-Realtime-2 Test Version Of Pith

Build GPT-Realtime-2 as an explicit test runtime for Pith, not as a replacement for the current profiles.

The test version should prove one thing: can Pith run a real weekly-review loop with lower-latency speech, reliable staged operations, measured cost, and the same local commit gate that protects OmniFocus and Obsidian today?

## Current Status

The worktree now has the first native Realtime audio lane.

- `direct-openai-realtime-test` exists as a development-only runtime profile using `gpt-realtime-2`.
- `OpenAIRealtimeClient` can connect over WebSocket, send text, receive streaming text events, decode `response.done.usage`, and estimate cost.
- `OpenAIRealtimeCoachBrain` reuses the existing `SubmitTurnResult` JSON contract for a one-turn text adapter.
- `RealtimeAudioEngine` captures and plays mono 24 kHz PCM audio for Realtime sessions.
- `OpenAIRealtimeReviewSessionController` opens a persistent WebSocket session, streams microphone audio, uses semantic VAD, receives model audio deltas, and applies local Pith staging through function calls.
- `ReviewCanvasModel` now routes the Realtime profile through `realtimeSessionProvider`; it does not create a Parakeet turn controller or Apple speech synthesizer for this profile.
- `PithReplay realtime-smoke` reads `OPENAI_API_KEY` from environment, keychain, or `.env`.
- The local key named `pith-realtime-test` is stored in the repo-ignored `.env` file at the user's direction. Do not print it, stage it, or move it.
- Focused Realtime and local voice tests pass in `PithBackendTests` and `PithTests`.
- A live text smoke returned a Realtime response and cost estimate.
- A live adapter check passed one golden turn through `direct-openai-realtime-test`.

The next proof is a live microphone dogfood run. The remaining architecture gap is single-session tool ownership: the current controller submits heard words to the local backend, and the backend can still use its existing brain path for staging. A later hardening pass should let the same Realtime session submit the full `SubmitTurnResult` so voice input, reasoning, and spoken output all come from one session.

## Repo Fit

Pith already has the right trust boundary.

- `RuntimeProfile` separates provider, model, voice, timeout, prompt, schema, fallback, and development-only selection.
- `AppBackendFactory` resolves profile, credential, review data, brain, voice providers, audit URL, and commit coordinator.
- `ReviewBackend` gives the UI a stable app contract: seed, submit, replace review data, record recovery, retract, edit staged operations, and commit.
- `ReviewCanvasModel` owns the user-visible state machine: idle, listening, transcribing, thinking, speaking, auto-listen, recovery, and commit.
- `InProcessReviewBackend` keeps staged operations and writes local.
- Existing Parakeet and Apple Speech code already shows how Pith handles microphone permission, `AVAudioEngine` input taps, trailing silence, and playback failure.

The mismatch is the turn shape. Current voice is:

1. capture audio;
2. finish capture;
3. transcribe into a `SpeechTurn`;
4. submit text;
5. speak a returned string through Apple TTS.

Realtime voice is now:

1. open or reuse a persistent session;
2. stream input audio buffers;
3. let server VAD commit speech and create a response;
4. receive a function call for local Pith staging;
5. receive audio, transcript, tool-call, usage, cancellation, and error events while playback is happening.

Do not stretch `TurnController` until it means both things. Add a streaming lane and keep the current local voice path intact.

## OpenAI Findings

The current OpenAI docs point to `gpt-realtime-2` for low-latency voice-agent sessions. Realtime sessions keep an open connection while the client sends audio, receives events, and updates session state. The docs recommend starting `reasoning.effort` at `low` for most voice agents, then raising it only if task complexity justifies latency and cost.

For this local macOS test, WebSocket is the shortest path because the trusted app process can own `URLSessionWebSocketTask`, local audio capture, and a development API key. WebRTC remains a fallback if WebSocket buffering or playback feels worse than it should.

Important API details for the audio controller:

- session audio uses `audio/pcm` at 24 kHz for PCM;
- output voices include `marin` and `cedar`, which OpenAI recommends for quality;
- with semantic VAD, the client streams `input_audio_buffer.append`; the server emits speech start/stop events and creates responses after detected turns;
- with `turn_detection: null`, the push-to-talk fallback would need `input_audio_buffer.commit` plus `response.create`, but that is no longer the first dogfood path;
- assistant audio streams as `response.output_audio.delta` with base64 audio bytes;
- assistant audio transcript streams as `response.output_audio_transcript.delta` and finishes with `response.output_audio_transcript.done`;
- user audio transcription streams through `conversation.item.input_audio_transcription.delta` and completes with `conversation.item.input_audio_transcription.completed`;
- interruption should send `response.cancel`, stop local playback, and when possible send `conversation.item.truncate` with the assistant item id, content index, and played milliseconds;
- `response.done` carries status and usage; cancelled, failed, and incomplete responses must stay auditable.

Current GPT-Realtime-2 pricing is audio input `$32` per 1M tokens, cached audio input `$0.40`, audio output `$64`, text input `$4`, cached text input `$0.40`, and text output `$24`. Keep the earlier planning range: `$1-$2` for short reviews, `$2-$5` for normal reviews, and `$5-$10+` for long talk-heavy sessions. Treat higher costs as a context or verbosity bug unless the session was unusually long.

## Product Contract

The test runtime should feel like Pith with a faster coach.

Startup:

- The user explicitly selects `PITH_PROFILE=direct-openai-realtime-test`.
- Pith loads the same real review data before opening or priming the Realtime session.
- The header shows `direct-openai-realtime-test · gpt-realtime-2`.
- The audit records profile, model, voice, reasoning effort, transport, credential source, and Realtime session metadata without recording secrets.

During review:

- Listen starts local capture and streams audio into the Realtime session.
- Semantic VAD detects user turns and creates model responses without local transcription.
- Typed input still works by creating a text conversation item in the same session.
- The transcript pane shows user transcript and assistant transcript when Realtime emits them.
- The staged rail updates only after local validation accepts a function call.
- The coach speaks the exact local staged read-back after staging succeeds.
- The user can interrupt assistant speech; Pith cancels playback and reconciles the server conversation with what was actually heard.

At the commit gate:

- Realtime may read the commit summary aloud.
- Realtime does not get a write tool.
- The local app still recognizes bare authorization and calls `commitStage()`.
- OmniFocus and Obsidian writes remain behind the existing commit phase and verification events.

## Audio Controller Wiring

Add three layers. Keep them small enough to test separately.

### 1. Realtime Transport

Extend `OpenAIRealtimeClient` from text smoke client into a typed session transport.

Responsibilities:

- connect to `wss://api.openai.com/v1/realtime?model=gpt-realtime-2`;
- send `session.update` with instructions, tools, audio input/output config, transcription config, `reasoning.effort`, and semantic VAD;
- send `conversation.item.create` for typed turns and local context updates;
- send `input_audio_buffer.clear`, `input_audio_buffer.append`, `input_audio_buffer.commit`, `response.create`, `response.cancel`, `conversation.item.truncate`, and function-call output events;
- expose a typed `AsyncThrowingStream<OpenAIRealtimeServerEvent, Error>`;
- decode only the event subset Pith needs first: session created/updated, input buffer committed/cleared, user transcript deltas/done, output item added/done, output audio deltas/done, assistant transcript deltas/done, function-call argument deltas/done, response done, rate limits, and errors;
- keep raw JSON in debug-only audit attachments when decoding fails, redacted for secrets.

This layer does not own microphone state and does not stage operations. It only speaks Realtime.

### 2. Local Audio Engine

Add `RealtimeAudioEngine` under `PithIntegrations/Voice`.

Responsibilities:

- request/check microphone permission through the same app-level permission path used by Parakeet;
- use `AVAudioEngine` input taps for capture;
- convert microphone buffers to mono 24 kHz PCM16 with `AVAudioConverter` when the device format differs;
- chunk captured PCM into small append events, targeting roughly 20-60 ms per chunk after converter stability is proven;
- expose captured chunks as an async stream rather than writing a WAV file;
- decode assistant base64 PCM deltas into `AVAudioPCMBuffer`;
- play assistant audio through `AVAudioPlayerNode` or an equivalent low-latency path;
- track, per assistant response and item, queued milliseconds, render-clock played milliseconds, output index, and content index;
- cancel playback cleanly and return a `RealtimePlaybackCursor` for truncation;
- tear down taps, engines, and player nodes on cancellation, profile switch, app shutdown, and test cleanup.

Proposed shape:

```swift
public struct RealtimeAudioChunk: Sendable, Equatable {
  public var pcm16: Data
  public var durationMilliseconds: Int
}

public struct RealtimePlaybackCursor: Sendable, Equatable {
  public var responseID: String
  public var itemID: String
  public var contentIndex: Int
  public var playedMilliseconds: Int
}

public protocol RealtimeAudioControlling: Sendable {
  var inputChunks: AsyncThrowingStream<RealtimeAudioChunk, Error> { get }
  func startCapture() async throws
  func stopCapture() async throws
  func clearCapture() async
  func playOutputAudio(_ chunk: RealtimeAudioChunk, itemID: String, contentIndex: Int) async throws
  func cancelPlayback() async -> RealtimePlaybackCursor?
  func teardown() async
}
```

The exact API can change during implementation, but the separation should hold: capture and playback are local concerns; Realtime events are transport concerns.

Playback accounting must use the player render clock, not scheduled bytes. `AVAudioPlayerNode` can queue audio ahead of what the user has heard, so truncation based on appended or scheduled duration will corrupt the server conversation. Compute heard audio from `lastRenderTime` and `playerTime(forNodeTime:)` sample counts, then convert samples to milliseconds for `conversation.item.truncate`.

Audio format handling must be explicit. The microphone tap will often produce 48 kHz float buffers while Realtime expects mono 24 kHz PCM16. Use fixed input and output converter units, assert the tap format before conversion, and keep conversion tests independent of hardware.

### 3. Realtime Review Session

Add a coordinator that owns one Realtime session, one audio controller, and the local review backend.

Suggested name: `RealtimeReviewSessionController`.

Responsibilities:

- connect lazily when the user starts the first Realtime turn or when startup needs a spoken kickoff;
- install session instructions, tools, voice, audio formats, and truncation policy;
- send compact focus/context items when `ReviewCanvasModel` loads or advances review data;
- stream captured chunks from `RealtimeAudioEngine` to `input_audio_buffer.append`;
- on finish, send `input_audio_buffer.commit` and then `response.create`;
- route typed input through `conversation.item.create` and `response.create`;
- route `response.output_audio.delta` into the audio player;
- route transcript events into UI-facing events;
- collect function-call arguments, map them into `SubmitTurnResult`, and pass them through existing local validation/staging code;
- send function-call output items with `speak_exactly`, staged refs, warnings, and rejection details;
- emit UI-facing events for `ReviewCanvasModel`: listening started, user transcript delta, thinking, assistant transcript delta, snapshot changed, speaking started, speaking ended, response usage, interruption reconciled, recoverable error, fatal error;
- record cost, latency, cancellation, truncation, and tool-call outcomes to the audit log.

Do not make this protocol inherit from `ReviewBackend`. It is a companion controller because it has streaming lifecycle concerns that `ReviewBackend.submitText` should not learn.

Implement the controller as a single serialized actor or actor-backed state machine. WebSocket events, audio callbacks, and UI actions arrive on different execution contexts. Only this controller should mutate Realtime session state, active response id, active output item id, input-buffer state, interruption state, and pending tool calls. Define legal transitions up front:

```text
idle -> listening -> committingInput -> responding -> speaking -> idle
responding -> applyingToolCall -> responding
speaking -> interrupting -> listening
any active state -> recovering -> idle
```

Reject illegal transitions and audit them. This matters more than convenience branching in `ReviewCanvasModel`.

Proposed runtime seam:

```swift
public struct AppBackendRuntime: Sendable {
  public var backend: any ReviewBackend
  public var realtimeSessionProvider: (@Sendable () throws -> any RealtimeReviewSessionControlling)?
  public var turnControllerProvider: (@Sendable () -> any TurnController)?
  public var speechSynthesizer: (any SpeechSynthesizing)?
  ...
}
```

For non-Realtime profiles, `realtimeSessionProvider` is nil and today still works.

For Realtime profiles, `turnControllerProvider` and `speechSynthesizer` should be nil. The streaming session owns capture and playback.

## ReviewCanvasModel Bridge

`ReviewCanvasModel` should preserve the current visible state names. The UI should not need a parallel Realtime screen.

Changes:

- store an optional `RealtimeReviewSessionControlling`;
- update `canUseVoice` and `canToggleVoiceTurn` to include the Realtime controller;
- branch `toggleVoiceTurn`, `submitDraft`, `startSessionIfNeeded`, and interruption handling by streaming capability;
- keep current `TurnController` behavior untouched for Parakeet and Apple Speech;
- subscribe to Realtime UI events in a task and update `micState`, `draftText`, `snapshot`, `latestCoachLine`, `errorMessage`, and audit-visible cost state on the main actor;
- cancel the Realtime event task on teardown/profile switch.

State mapping:

- `idle` means no capture and no active response.
- `listening` means audio capture is active and append events are being sent.
- `transcribing` is optional and short-lived after capture stops while commit/response creation starts.
- `thinking` means response is created and no assistant audio playback has begun, or a tool call is being locally validated.
- `speaking` means output audio is queued or playing.

Interruption:

1. User taps while `micState == .speaking`.
2. `ReviewCanvasModel` asks the Realtime controller to interrupt.
3. Controller marks the active response interrupted and drops any later audio deltas for that response.
4. Controller sends `response.cancel`.
5. Audio engine stops playback and returns the render-clock cursor for what was actually heard.
6. If the cursor has response id, assistant item id, content index, and played milliseconds, controller sends `conversation.item.truncate`.
7. Controller records whether truncation succeeded or was skipped.
8. Model starts a fresh capture turn.

If truncation metadata is missing, cancel playback anyway, skip truncate, and audit a degraded interruption. Do not pretend the server conversation is perfectly reconciled.

## Tool Contract

Expose local function tools, not MCP tools.

The first tool should reuse the existing `SubmitTurnResult` contract:

```text
stage_review_turn(result: SubmitTurnResult)
```

The model can propose operations, flow signal, spoken reply, clarifying question, and confidence. The app then:

1. decodes the tool arguments;
2. runs the existing normalizer and policy checks;
3. stages valid operations in `ReviewSession`;
4. rejects unsafe, stale, or low-confidence proposals;
5. records provider and tool traces;
6. returns a compact function-call output item.

Tool result:

```json
{
  "status": "staged",
  "speak_exactly": "Email Marco for flight choices is staged as the next move.",
  "staged_refs": ["stg_123"],
  "warnings": []
}
```

The Realtime prompt must instruct the model to speak `speak_exactly` verbatim after a successful staging result. That keeps audible feedback aligned with the local ledger.

Tool calls must be ordered and idempotent. Collect split argument deltas until the function call is complete, key application by `call_id`, and apply each call exactly once. Ignore duplicate calls and late calls from cancelled responses. Send the function-call output item before asking the model for any follow-up response that should speak the local result.

## Context Strategy

Do not load the whole review corpus into the Realtime session.

At session start, send stable instructions and tool definitions once. At each focus transition, create or update a compact context item with:

- current date and review stage;
- current focus object;
- open tasks;
- relevant recently completed tasks;
- Obsidian excerpt;
- allowed tags and routing destinations;
- staged buffer and pending confirmations;
- recent transcript summary.

Start with conservative truncation and explicit local summaries. Do not rely on default oldest-first truncation to preserve the right project state.

The controller should keep a local map from Pith focus version to Realtime item ids. If focus changes or staged operations mutate, add a new compact context item and retire stale local assumptions in the prompt. Do not ask the model to infer current app state from old conversation history.

## Cost And Audit

Every Realtime response should record:

- session id;
- response id;
- model;
- reasoning effort;
- voice;
- transport;
- input text tokens;
- input audio tokens;
- cached input tokens;
- output text tokens;
- output audio tokens;
- estimated cost;
- response latency;
- tool-call count;
- interruption, cancel, and truncate events.

The review audit should end with:

- total estimated cost;
- cost by modality;
- assistant audio minutes;
- user audio minutes;
- cache hit ratio where available;
- highest-cost turn;
- warning if the session crosses `$7`;
- hard red warning if it crosses `$10`.

## Build Plan

### Phase A: Event Surface And Session Transport

- Expand `OpenAIRealtimeServerEvent` to decode the audio, transcript, output-item, function-call, rate-limit, and error events listed above.
- Add client event encoders for audio append/commit/clear, response create/cancel, item truncate, typed conversation item, and function-call output.
- Convert `runTextResponse` into a convenience wrapper over a reusable session transport.
- Add fixture tests for each event and client event encoding.

Exit gate: text smoke still passes, and event fixtures cover the full Realtime audio lifecycle without using microphone hardware.

### Phase B: Local Audio Engine

- Add synthetic-buffer tests for sample-rate conversion, PCM16 packing, chunk duration, base64 round trip, and render-clock playback cursor math.
- Add `RealtimeAudioEngine` with no network dependency.
- Add a debug-only local loopback or fixture playback harness so output playback can be checked without hitting the API.
- Add tests for tap teardown, converter failure, empty-buffer cancel, and route/configuration-change recovery where the platform exposes it.

Exit gate: audio engine tests pass and teardown leaves no installed input tap or running engine.

### Phase C: Realtime Review Session Controller

- Add `RealtimeReviewSessionController` with injectable transport, audio controller, backend, clock, and audit sink.
- Implement semantic-VAD audio: start capture, append chunks, receive speech lifecycle events, and let Realtime create responses.
- Implement typed turns in the same session.
- Implement assistant audio playback and transcript forwarding.
- Implement interruption: cancel response, cancel playback, truncate if cursor metadata exists.
- Implement function-call mapping through the existing `SubmitTurnResult` staging path.
- Serialize session state in one actor and reject illegal state transitions.
- Key tool-call application by `call_id` and ignore duplicates or late calls from cancelled responses.
- Drop in-flight assistant audio deltas after a response is cancelled or interrupted.

Exit gate: fixture transport can stage the same operation as the current Responses path, speak the local read-back, and handle interruption coherently.

### Phase D: App Runtime And UI Bridge

- Add `realtimeSessionProvider` to `AppBackendRuntime`.
- Teach `VoiceProviderFactory` or a new `RealtimeProviderFactory` to create the streaming controller only for `openai-realtime`.
- Branch `ReviewCanvasModel` by streaming capability while preserving existing Parakeet, Apple Speech, and typed-text behavior.
- Keep `turnControllerProvider` nil for Realtime profiles.
- Add model tests for Realtime start, finish, typed input, assistant playback, interruption, recoverable error, and auto-listen disabled for MVP.

Exit gate: existing local voice tests still pass, and Realtime model tests pass without live network or live audio hardware.

### Phase E: Live Audio Dogfood

- Run the Realtime profile against practice data with microphone input and output audio.
- Verify user transcript display, assistant transcript display, playback, interruption, staging, retraction, and commit-decline flow.
- Run one real-data no-write review and decline at the commit gate.
- Compare audit output against the hosted profile.

Exit gate: one full no-write dogfood run produces a reviewable audit and stays under the `$7` warning threshold unless the session was unusually long.

### Phase F: Hardening

- Add reconnect behavior for dropped WebSockets before response creation.
- Add a 55-minute warning and session rollover plan.
- Handle missing key, quota/rate-limit errors, model access errors, malformed tool calls, audio device failure, playback failure, and tool-call timeout.
- Handle macOS audio engine configuration changes, device removal, headphone route changes where observable, and app lifecycle teardown.
- Commit only non-empty input buffers and send `input_audio_buffer.clear` on cancelled capture.
- Add a later comparison lane for a cheaper/faster Realtime model only after `gpt-realtime-2` establishes the quality baseline.

Exit gate: the Realtime profile is reliable enough for repeated local dogfood, still not default.

## Verification Plan

Minimum gates before calling the audio version usable:

- Existing `PithBackendTests` and `PithTests` pass.
- Realtime client fixture tests pass.
- Realtime audio engine synthetic-buffer tests pass.
- ReviewCanvasModel Realtime tests pass with fake transport and fake audio controller.
- Existing Parakeet/Apple Speech tests still pass unchanged.
- Live `realtime-smoke` text check passes.
- Live practice-data audio run can listen, respond, interrupt, stage, retract, and decline commit.
- Live real-data no-write run produces audit entries for cost, usage, tool calls, interruption, and commit-decline.

## Risks

- WebSocket audio may feel worse than WebRTC if chunking or playback scheduling is poor.
- Function calling may be less schema-strict than the Responses JSON-schema path, so local validation must remain strict.
- Assistant audio dominates cost. Long read-backs can make a review expensive.
- Realtime conversation state can drift from Pith state after interruption unless truncation is correct and audited.
- The current `ReviewCanvasModel` assumes a simple turn lifecycle. The Realtime bridge must not make the existing local voice path fragile.
- A long Realtime session can accumulate context cost. Local summaries and focus-scoped context items are required.
- A distributed app should not ship with a standard API key in a native client. This plan is local-development only until credential architecture is revisited.

## Items To Review

- [ ] Keep `direct-openai-realtime-test` as the profile id.
- [ ] Start with WebSocket for the local macOS test, with WebRTC as a fallback only if audio quality or latency is poor.
- [ ] Keep the first audio prototype on function tools only, not MCP tools.
- [ ] Use semantic VAD for the first dogfood path; keep push-to-talk/null-VAD as a fallback only if VAD feels wrong in practice.
- [ ] Add a separate streaming session controller instead of retrofitting `TurnController`.
- [ ] Treat `$7/review` as the warning threshold and `$10/review` as the hard review threshold.
- [ ] Require a no-write real-data dogfood audit before considering this profile usable.

## Source Links

- [Realtime and audio](https://developers.openai.com/api/docs/guides/realtime)
- [Realtime API reference](https://developers.openai.com/api/reference/resources/realtime)
- [OpenAI API pricing](https://openai.com/api/pricing/)
- [GitHub issue #6](https://github.com/jamespheffernan/pith/issues/6)
