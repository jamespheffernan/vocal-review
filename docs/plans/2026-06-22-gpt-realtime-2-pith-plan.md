# Pith with GPT-Realtime-2

Research and architecture sketch for a native macOS Pith profile backed by OpenAI Realtime. Current date: 2026-06-22.

## Summary

The right version of Pith with `gpt-realtime-2` is not a model-string swap. It is a second runtime lane: a stateful voice session that streams audio and events, while Pith keeps local ownership of staging, validation, commit gating, audits, and OmniFocus/Obsidian writes.

The first useful version should be a new runtime profile, tentatively `direct-openai-realtime`, that keeps the current app contract intact:

- Pith still loads real OmniFocus, Obsidian, tag, routing, and local GitHub context before the review starts.
- Pith still stages operations locally and writes nothing until the deterministic commit gate.
- Pith still shows the transcript, current focus object, ledger rail, confidence styling, recovery messages, and audit artifacts.
- GPT-Realtime-2 replaces the local Parakeet STT + Apple TTS + request/response spoken lane with a live speech-to-speech session.
- Function tools, not remote MCP tools, carry structured review decisions back into the app.

The user-facing change is simple: Pith feels more like a live review coach. It can start speaking sooner, stream transcript/read-back text as it speaks, handle interruption, and keep the rhythm of "heard it -> staged it -> moving on" without waiting for a full STT pass and a second TTS pass.

## Current Shape

Pith is already close to supporting this as a profile-level experiment. The README says the app is a native macOS voice-led GTD weekly review over OmniFocus and Obsidian, and the default voice path now chains local Parakeet STT, hosted brain/edit extraction, and Apple speech synthesis. Runtime profiles choose spoken brain, edit brain, STT, TTS, prompt version, schema version, and fallback policy.

The core seams are:

- `RuntimeProfile` has separate `spokenBrain`, `editBrain`, and `voice` components, plus capability flags for streaming and credentials.
- `AppBackendFactory` resolves the profile, builds a `CoachBrain`, builds voice providers, loads real review data, and creates an `InProcessReviewBackend`.
- `ReviewBackend` exposes the stable app-facing turn contract: seed conversation, submit text, replace review data, record recovery, retract, and commit.
- `ReviewCanvasModel` currently runs a batch voice turn: capture audio, transcribe to text, call `backend.submitText`, speak the returned `spokenReply`, then return to idle or auto-listen.
- `OpenAIResponsesBrain` already uses a strict JSON schema to return `SubmitTurnResult`, and the prompt is built around staged writes, read-back, GTD next-action discipline, confidence, and no external writes before the commit gate.

That is enough for an incremental Realtime lane. The only part that does not fit is the current voice loop: Realtime is stateful and event-driven, not a one-shot "transcribe, submit, speak" path.

## Research Findings

OpenAI's current docs identify `gpt-realtime-2` as the strongest realtime reasoning voice model. It supports speech-to-speech interaction, configurable reasoning effort, stronger instruction following, and more reliable tool use for complex voice-agent workflows.

The Realtime API now centers on a stateful Session. A client connects through WebRTC or WebSocket, sends client events, and listens for server events. The session owns a Conversation, and Responses add model output items back into that conversation. Realtime sessions have a 60-minute maximum duration, which is enough for most weekly-review runs but still needs a reconnect/resume story.

OpenAI recommends WebRTC for browser and mobile clients because media handling is more robust there. For server-to-server or lower-level integrations, WebSocket is supported and requires the app to send and receive JSON events plus base64-encoded audio chunks. Pith is a native macOS app, not a browser app. Starting with WebSocket is the pragmatic path because Foundation gives us `URLSessionWebSocketTask`, and Pith can own audio capture/playback through `AVAudioEngine`.

The Realtime prompting guide matters for Pith. `gpt-realtime-2` should start with `reasoning.effort` set to `low` for production voice agents, then move up only when failure cost justifies added latency and cost. The guide also calls out preambles, exact entity capture, tool policy, unclear audio, and long-session state as first-class prompt sections. Pith needs all of those, but in a Pith-specific form.

For tools, the OpenAI docs distinguish function tools from MCP tools. Function tools are right when the app owns business logic, approval checks, or private system access. MCP tools are right when the Realtime API should call a remote MCP server or connector. Pith should use function tools for review decisions because the local app must own OmniFocus/Obsidian access and the commit gate.

Cost needs active design. Realtime voice-agent sessions accrue tokens per Response across text, audio, and image modalities. Later turns get more expensive because the whole conversation becomes input for the next Response. OpenAI's current pricing page lists `gpt-realtime-2` audio at $32 per 1M input tokens, $0.40 cached input, and $64 output; text at $4 input, $0.40 cached input, and $24 output. Pith should use truncation, per-focus context, and measured playground/app logs before treating long real reviews as cheap.

## Product Experience

The Realtime version should look like the same app, not a new assistant.

Startup:

- The app selects `direct-openai-realtime` when explicitly requested, not by default at first.
- It loads real review data before opening the Realtime session.
- The header shows the profile and model, for example `direct-openai-realtime · gpt-realtime-2`.
- The first coach line can come from the deterministic project/inbox opener or from the Realtime session, but the displayed line must still match what the user heard.

During a review:

- The mic control starts a Realtime turn rather than a local Parakeet capture.
- Pith streams local audio to OpenAI and streams model audio back into the app.
- The transcript ribbon can show partial user transcript and output transcript deltas as they arrive.
- The focus pane and staged rail update after the app receives and validates a structured tool call.
- The coach still says "staged", "ready to move", or "noted". It never says "saved", "created", "applied", or "completed" until the app has actually committed.
- The user can interrupt speech. For WebSocket, Pith must stop playback, cancel the response, and truncate unplayed output so conversation state matches what the user heard.

At the commit gate:

- Realtime can read back the commit summary, but it does not get a write tool.
- The local app still recognizes the bare authorization token and calls `commitStage()`.
- External writes remain impossible until the existing commit phase runs and verifies applied operations.

## Architecture

### New Profile

Add a new provider and profile:

- `ProviderID.openAIRealtime = "openai-realtime"`
- `TurnModeID.realtimePushToTalk = "realtime-push-to-talk"` or `TurnModeID.streamingVoice = "streaming-voice"`
- `RuntimeProfile.directOpenAIRealtime`
- `modelID = "gpt-realtime-2"`
- `supportsStreaming = true`
- `requiresCredential = true`
- default `reasoning.effort = low`
- default voice `marin` or `cedar`

Do not make it the default while it is experimental. Select it with:

```sh
launchctl setenv PITH_PROFILE direct-openai-realtime
launchctl setenv PITH_OPENAI_REALTIME_MODEL gpt-realtime-2
launchctl setenv PITH_OPENAI_REALTIME_REASONING low
```

### Transport

Use WebSocket first.

The WebSocket connects to:

```text
wss://api.openai.com/v1/realtime?model=gpt-realtime-2
```

The trusted macOS app can send the standard API key through the `Authorization` header. It should also send `OpenAI-Safety-Identifier` with a stable privacy-preserving value.

The session should be configured with:

- `type: "realtime"`
- `model: "gpt-realtime-2"`
- audio input format compatible with the app's PCM stream, likely 24 kHz PCM after conversion
- audio output format compatible with the playback engine
- voice `marin` or `cedar`
- push-to-talk turn detection for the MVP, probably `turn_detection: null`
- output audio plus text/transcript events, so the UI can stay aligned with speech
- `reasoning.effort: "low"` as the starting setting
- a narrow function-tool list
- truncation settings to control long-session cost

WebRTC can come later if WebSocket audio latency or interruption handling proves poor. A native WebRTC lane would likely add dependency and build complexity. It should earn its way in with measured latency, not aesthetics.

### Audio

Add a `RealtimeAudioEngine` under `PithIntegrations/Voice`:

- capture microphone input with `AVAudioEngine`;
- convert to the Realtime session input format;
- chunk and base64-encode audio for `input_audio_buffer.append`;
- on push-to-talk release, send `input_audio_buffer.commit` and `response.create`;
- decode `response.output_audio.delta`;
- play output through an `AVAudioPlayerNode` or equivalent;
- expose cancellation and playback position for interruption/truncation.

This replaces the `SpeechTranscriber` and `SpeechSynthesizing` pair only for the Realtime profile. The old local Parakeet and Apple Speech path should stay intact as fallback.

### Backend Adapter

Do not force Realtime through the old synchronous `ReviewBackend.submitText` path.

Add a Realtime-aware backend or adapter, for example:

```swift
public protocol StreamingReviewBackend: ReviewBackend {
  func connectRealtimeSession() async throws -> AsyncStream<RealtimeReviewEvent>
  func startRealtimeTurn() async throws
  func finishRealtimeTurn() async throws
  func cancelRealtimeResponse() async
  func submitRealtimeText(_ text: String) async throws
}
```

`ReviewCanvasModel` can branch by profile capability:

- request/response profiles use the current `submitSynchronously` path;
- Realtime profiles subscribe to backend events and mutate `micState`, `snapshot`, `latestCoachLine`, transcript, and errors from those events.

Keep typed input working. Typed turns should create a text conversation item and `response.create`, not bypass the Realtime session.

### Tool Contract

Use function tools, not MCP, for Pith's local review actions.

The main tool should look like an application-owned staging tool:

```text
stage_review_turn(context_summary, proposed_operations, flow_signal, spoken_readback, confidence_notes)
```

But the actual parameters should reuse the existing `SubmitTurnResult` JSON schema as much as possible:

- `operations`
- `flowSignal`
- `spokenReply`
- `clarifyingQuestion`

The function does not write OmniFocus or Obsidian. It hands proposed operations to the local app. The local app then:

1. normalizes operations;
2. validates targets, destinations, tags, dates, confidence, and destructive confirmation state;
3. stages accepted operations in `ReviewSession`;
4. records attribution and provider traces;
5. returns a compact result envelope.

The tool result should be machine-explicit:

```json
{
  "status": "staged",
  "response_text": "Trip options are ready to compare. 'Email Marco for flight choices' is the next move.",
  "require_repeat_verbatim": true,
  "staged_refs": ["stg_123"],
  "warnings": []
}
```

Then the Realtime prompt should say: after a successful staging tool call, speak `response_text` exactly when `require_repeat_verbatim` is true. This keeps the audible read-back aligned with the local state that actually landed.

### Context Strategy

Do not dump the whole review corpus into the Realtime session.

At session start, load the same real data as the app does today. Then use `session.update` at focus-object transitions to give the model only:

- current stage/substep;
- current focus project or inbox item;
- open tasks, recently completed tasks, and Obsidian excerpt for that focus object;
- allowed tags and routing destinations, trimmed to useful candidates where possible;
- staged buffer;
- recent turns;
- current date and day;
- operation vocabulary and safety rules.

This keeps context lower, improves cache stability, and reduces risk that the model edits a stale focus object. If long reviews approach context limits, replace older conversation items with a local summary and use Realtime truncation settings rather than trusting default oldest-first dropping.

### Prompt

The Realtime prompt should be a smaller, sharper variant of the current v5 prompt. It needs these sections:

- Role and objective: Pith is a GTD weekly-review coach.
- Review rhythm: read back staged changes in different words and keep moving.
- Write boundary: all changes are staged; no external writes before local commit gate.
- Tools: use only the local staging function; never simulate tool completion.
- Unclear audio: ask one brief clarification; do not guess or call tools.
- Exact entity capture: preserve dictated titles, dates, tags, project names, and repository names.
- Preambles: usually skip them. Use a short preamble only when local data lookup or staging will be perceptibly slow.
- Verbosity: spoken lines stay short.
- GTD method: next actions are single visible physical steps; dates default to due dates unless phrased as start/defer.
- Long-session behavior: respect current focus from session state; do not act on old focus objects.

`reasoning.effort` should start at `low`. Use `medium` only in a second pass for specific high-failure turns, such as ambiguous inbox routing, multi-operation correction turns, or project/inbox classification with conflicting evidence.

## Phased Build

### Phase 0: Connection Spike

Goal: prove the app can open a Realtime WebSocket, send `session.update`, send a text conversation item, receive `response.done`, and record provider traces.

No audio. No staging. No UI rewrite.

Acceptance:

- `PithReplay` or a small test harness can connect with `OPENAI_API_KEY`;
- the harness records `session.created`, `session.updated`, `response.done`, and usage metadata;
- failure events become Pith-style provider errors.

### Phase 1: Audio Spike

Goal: prove native macOS audio capture/playback against `gpt-realtime-2`.

Acceptance:

- push-to-talk sends audio and gets audio back;
- output transcript is captured and shown in a debug transcript;
- cancel while speaking stops playback and sends the needed Realtime cancellation/truncation event;
- no OmniFocus/Obsidian data is sent yet.

### Phase 2: Staging Tool

Goal: connect Realtime function calls to the local operation staging path.

Acceptance:

- tool schema reuses `SubmitTurnResult` semantics;
- the app validates and stages operations locally;
- the Realtime assistant speaks the app's returned `response_text`;
- no function, MCP, or connector can write OmniFocus or Obsidian;
- provider traces include Realtime response id, tool call id, latency, usage, and failure class.

### Phase 3: Real Review No-Write Dogfood

Goal: run a full real-data review with Realtime, reach the commit gate, decline, and prove no external write started.

Acceptance:

- real data loader path matches the current app;
- staged operations appear in the same rail and audit model;
- the run writes an audit to `~/Library/Application Support/Pith/Audits/`;
- the audit includes Realtime session lifecycle, usage, transcript, tool-call, and staging events;
- real-data no-write traversal fails if any commit starts before the gate.

### Phase 4: Realtime Eval Harness

Goal: make Realtime testable without hand-driving the app.

Acceptance:

- text-only Realtime replay can run fixture turns through the same tool contract;
- audio fixture replay can feed canned WAV/PCM turns and inspect output transcripts;
- golden ops compare staged operations, read-back text, confidence, and flow signal;
- interruption, unclear audio, and correction-turn cases have fixtures.

## What Not To Do

- Do not let Realtime call OmniFocus, Obsidian, Google, GitHub, or filesystem tools directly.
- Do not expose remote MCP write tools to the session.
- Do not replace the commit gate with model intent.
- Do not make Realtime the default profile until a real review no-write run passes.
- Do not treat WebRTC as required for the first native macOS build.
- Do not remove Parakeet or Apple Speech fallback while the Realtime lane is experimental.
- Do not let the model's spoken output claim a staged action before the local app confirms it staged.

## Items to review

- [ ] Use WebSocket first for the native macOS Realtime profile.
- [ ] Add `direct-openai-realtime` as an explicit opt-in profile, not a default.
- [ ] Use function tools for local staging and keep MCP/connectors out of the write boundary.
- [ ] Require the model to speak the app-returned `response_text` after staging.
- [ ] Start with push-to-talk and add VAD/auto-listen only after the manual loop works.
- [ ] Keep `reasoning.effort` at `low` for the default profile.
- [ ] Treat a full real-data no-write review as the acceptance bar, not a startup smoke test.

## Source Research

- OpenAI Realtime overview: https://developers.openai.com/api/docs/guides/realtime
- OpenAI Realtime conversations: https://developers.openai.com/api/docs/guides/realtime-conversations
- OpenAI Realtime WebSocket guide: https://developers.openai.com/api/docs/guides/realtime-websocket
- OpenAI Realtime WebRTC guide: https://developers.openai.com/api/docs/guides/realtime-webrtc
- OpenAI GPT-Realtime-2 model page: https://developers.openai.com/api/docs/models/gpt-realtime-2
- OpenAI Realtime prompting guide: https://developers.openai.com/api/docs/guides/realtime-models-prompting
- OpenAI Realtime tools guide: https://developers.openai.com/api/docs/guides/realtime-mcp
- OpenAI Realtime costs guide: https://developers.openai.com/api/docs/guides/realtime-costs
- OpenAI pricing page: https://developers.openai.com/api/docs/pricing
- OpenAI changelog, May 7 2026 Realtime 2 release: https://developers.openai.com/api/docs/changelog
- Apple `URLSessionWebSocketTask`: https://developer.apple.com/documentation/foundation/urlsessionwebsockettask
- Apple `AVAudioEngine`: https://developer.apple.com/documentation/avfaudio/avaudioengine
