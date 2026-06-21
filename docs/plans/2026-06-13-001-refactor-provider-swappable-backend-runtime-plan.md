---
title: "refactor: Build a provider-swappable backend runtime"
type: refactor
date: 2026-06-13
---

# refactor: Build a provider-swappable backend runtime

## Summary

Replace the prototype Codex App Server default with a local backend runtime that owns session orchestration, provider selection, provider tracing, and evaluation. Keep Codex App Server as a dev-only brain adapter, but make the shipping path depend on stable Vocal Review contracts for brain, transcription, synthesis, replay, and audit.

---

## Problem Frame

The current app has good internal seams: `ReviewEngine` owns the mutation boundary, `CoachBrain` already supports a spoken turn plus schema-constrained edit extraction, and voice input/output sits behind protocols. The product risk is composition. `ReviewCanvasModel.codexAppServerPrototype` chooses providers with ad hoc environment logic, starts the engine directly, and treats Codex App Server as the default runtime when `OPENROUTER_API_KEY` is missing.

That is useful for dogfooding, but it is not a shippable backend. A shipped Vocal Review needs a backend boundary that can run the same review through different brain, STT, TTS, and turn-taking providers; collect quality, latency, cost, and failure traces; and prove changes through replay and the installed app.

---

## Assumptions

- The shipped product remains a local-first macOS app. OmniFocus, Obsidian, microphone, and TTS permissions stay on-device.
- The first backend runtime should run in process so the app can ship without a daemon, account service, or remote data plane.
- The runtime contract should be narrow enough to move behind XPC, a local HTTP service, or a hosted provider gateway later.
- Provider evaluation covers brain providers first, then STT/TTS once the profile and trace model exists.

---

## Requirements

**Backend Boundary**

- R1. The app must construct review sessions through a backend runtime instead of wiring `ReviewEngine`, `SessionStore`, `CoachBrain`, `TurnController`, and `SpeechSynthesizing` directly in SwiftUI.
- R2. The backend must preserve `ReviewEngine` as the only mutation boundary. Provider adapters may propose speech and edits, but only the engine validates and stages operations.
- R3. Codex App Server must become an explicit dev-only provider profile, not the silent default for shipped builds.
- R4. The backend contract must support in-process execution first and leave room for XPC or HTTP without changing UI and replay callers.

**Provider Swapping**

- R5. A runtime profile must independently choose the spoken-turn brain, edit-extraction brain, transcription provider, synthesis provider, turn mode, prompt version, and model ids.
- R6. Provider adapters must expose capabilities such as structured output support, streaming support, offline support, key requirement, cost metadata, and expected latency class.
- R7. Provider credentials must live outside repo files. The app uses Keychain or user settings, while CLI and replay may use environment variables.
- R8. Voice selection must avoid a hidden cascade. A profile may name one primary provider and one explicit fallback policy, with trace events when fallback occurs.

**Evaluation**

- R9. `VocalReviewReplay` must run the same backend profile contract as the app, not a parallel `--brain fixture|codex|openrouter` switch.
- R10. Evaluation must score operation correctness, flow correctness, spoken budget, unsafe write claims, silent edit drops, latency, error rate, and estimated cost per session.
- R11. Live provider evaluation must stay opt-in. CI uses fixture and fake providers only.
- R12. Every provider-backed turn must record a trace with provider id, model id, prompt version, schema version, latency, token or character usage when available, error classification, and retry/fallback decisions.

**Shipping Acceptance**

- R13. The installed app must prove the first real coach reply through the backend profile selected for shipping.
- R14. Replay must prove full-session behavior before a provider profile can become the default.
- R15. Audit export must show provider profile and trace summaries so a failed review can be debugged after the fact.

---

## Key Technical Decisions

- KTD1. Add a `VocalReviewBackend` target: The backend needs to compose core engine code with integration adapters. A separate target keeps `VocalReviewCore` pure and stops SwiftUI from becoming the composition root.
- KTD2. Start with an in-process backend actor: In-process keeps the first migration small and avoids shipping a daemon too early. The protocol still reads like a service boundary so XPC or HTTP can replace the transport later.
- KTD3. Make runtime profiles first-class data: Environment variables are too blunt for provider bakeoffs. Profiles give the app, replay CLI, and evaluation reports one shared way to describe a run.
- KTD4. Keep the two-call brain contract: The June 6 model work showed full-session failures when speech and edits share one loose output stream. Provider adapters should fit `CoachBrain`, not collapse it back to one unstructured prompt.
- KTD5. Treat voice providers like providers, not UI details: STT, TTS, and turn-taking affect product quality as much as model choice. They need the same profile, trace, and evaluation hooks as brain providers.
- KTD6. Promote Codex App Server to a diagnostic adapter: Codex App Server remains valuable for local development and signed-in-account experiments. It should not define the production backend boundary or the default shipping profile.
- KTD7. Score provider profiles with product metrics: Passing schema tests is not enough. A provider earns default status only by replaying full sessions without dropped edits, unsafe write claims, voice-budget failures, or unacceptable latency.

---

## Output Structure

```text
VocalReviewBackend/
  Runtime/
    ReviewBackend.swift
    InProcessReviewBackend.swift
    RuntimeProfile.swift
    ProviderTrace.swift
  Providers/
    ProviderRegistry.swift
    BrainProviderFactory.swift
    VoiceProviderFactory.swift
    CredentialStore.swift
  Evaluation/
    BackendReplayRunner.swift
    ProviderEvaluationReport.swift
    ProviderScorecard.swift
VocalReviewBackendTests/
```

---

## High-Level Technical Design

```mermaid
flowchart TB
  UI["SwiftUI app"] --> Client["ReviewBackend protocol"]
  Replay["VocalReviewReplay"] --> Client
  Client --> Backend["InProcessReviewBackend actor"]
  Backend --> Profiles["RuntimeProfile registry"]
  Backend --> Engine["ReviewEngine"]
  Backend --> Store["SessionStore"]
  Backend --> Traces["ProviderTrace store"]
  Profiles --> BrainFactory["BrainProviderFactory"]
  Profiles --> VoiceFactory["VoiceProviderFactory"]
  BrainFactory --> Codex["Codex App Server adapter dev only"]
  BrainFactory --> OpenRouter["OpenRouter adapter"]
  BrainFactory --> OpenAI["OpenAI Responses adapter"]
  BrainFactory --> FutureBrain["Anthropic, Gemini, local adapters"]
  VoiceFactory --> STT["STT adapters"]
  VoiceFactory --> TTS["TTS adapters"]
  Engine --> Commit["CommitCoordinator"]
  Commit --> Omni["OmniFocus"]
  Commit --> Obs["Obsidian"]
  Traces --> Eval["Provider scorecards"]
```

```mermaid
sequenceDiagram
  participant Caller as App or Replay
  participant Backend as ReviewBackend
  participant Profile as RuntimeProfile
  participant Brain as CoachBrain adapter
  participant Engine as ReviewEngine
  participant Trace as ProviderTrace
  Caller->>Backend: start or resume session(profileID)
  Backend->>Profile: resolve providers and credentials
  Caller->>Backend: submit utterance or speech turn
  Backend->>Engine: build context and start turn
  Engine->>Brain: makeSpokenTurn(context)
  Brain-->>Trace: provider latency and usage
  Engine->>Brain: extractEdits(context, spokenTurn)
  Brain-->>Trace: schema result, latency, usage, error class
  Engine->>Engine: validate, stage, apply legal flow
  Engine-->>Backend: EngineOutput
  Backend-->>Caller: snapshot, spoken reply, trace summary
```

---

## Implementation Units

### U1. Create backend target and service contracts

- **Goal:** Add a backend target that owns session orchestration contracts without moving product logic out of `ReviewEngine`.
- **Requirements:** R1, R2, R4.
- **Dependencies:** None.
- **Files:** `project.yml`, `VocalReviewBackend/Runtime/ReviewBackend.swift`, `VocalReviewBackend/Runtime/InProcessReviewBackend.swift`, `VocalReviewBackend/Runtime/RuntimeProfile.swift`, `VocalReviewBackend/Runtime/ProviderTrace.swift`, `VocalReviewBackendTests/ReviewBackendTests.swift`.
- **Approach:** Define a `ReviewBackend` protocol with methods for session start/resume, seed, text turn submission, voice turn submission, commit request, provider trace lookup, and audit URL lookup. Implement `InProcessReviewBackend` as an actor that wraps `ReviewEngine`, `SessionStore`, and injected provider dependencies.
- **Patterns to follow:** `ReviewEngine` actor isolation in `VocalReviewCore/Engine/ReviewEngine.swift`; `JSONSessionStore` persistence in `VocalReviewCore/Persistence/SessionStore.swift`; `CommitCoordinator` event hooks in `VocalReviewCore/Commit/CommitCoordinator.swift`.
- **Test scenarios:** A fixture backend seeds a session through `ReviewEngine`; submitting text returns a snapshot and spoken reply; backend calls serialize concurrent turn submissions; audit URL lookup matches the session id; failed provider calls persist a recovery event instead of losing the turn.
- **Verification:** Backend tests run offline with fake providers and no OmniFocus, Obsidian, microphone, or network access.

### U2. Add runtime profiles, registry, and credentials

- **Goal:** Replace environment-driven provider selection with explicit runtime profiles shared by app, CLI, and evaluator.
- **Requirements:** R3, R5, R6, R7, R8.
- **Dependencies:** U1.
- **Files:** `VocalReviewBackend/Providers/ProviderRegistry.swift`, `VocalReviewBackend/Providers/BrainProviderFactory.swift`, `VocalReviewBackend/Providers/VoiceProviderFactory.swift`, `VocalReviewBackend/Providers/CredentialStore.swift`, `VocalReviewBackendTests/ProviderRegistryTests.swift`, `VocalReviewBackendTests/RuntimeProfileTests.swift`.
- **Approach:** Model profiles as Codable data with stable ids such as `dev-codex`, `hosted-openrouter`, `direct-openai`, and `fixture-offline`. Include component ids for spoken brain, edit brain, STT, TTS, turn mode, prompt version, schema version, model ids, timeout policy, fallback policy, and capability declarations. Add a credential abstraction with Keychain-backed app storage and environment-backed CLI storage.
- **Patterns to follow:** Existing `OpenRouterCoachBrain.Configuration`, `OpenAIResponsesBrain.Configuration`, `LocalParakeetCppConfiguration`, and `AppleSpeechSynthesizer.Configuration`.
- **Test scenarios:** Loading a profile with missing required credentials returns a user-facing setup error; `dev-codex` can only be selected when dev profiles are enabled; a profile can split spoken and edit model ids; voice fallback is explicit and traceable; profile JSON round-trips without losing capability fields.
- **Verification:** App and replay can resolve the same profile id to the same provider configuration in tests.

### U3. Move app construction behind the backend

- **Goal:** Stop SwiftUI from choosing providers or constructing the engine directly.
- **Requirements:** R1, R3, R13.
- **Dependencies:** U1, U2.
- **Files:** `VocalReview/VocalReviewApp.swift`, `VocalReview/UI/ReviewCanvasModel.swift`, `VocalReviewBackend/Runtime/AppBackendFactory.swift`, `VocalReviewTests/ReviewCanvasModelBackendTests.swift`, `README.md`.
- **Approach:** Replace `ReviewCanvasModel.codexAppServerPrototype` with a factory that receives a `ReviewBackend` and an active profile id. `ReviewCanvasModel` should submit text, voice, commit, and audit commands through the backend. Keep UI state in the model, but move provider selection, session store selection, and commit coordinator wiring out of the UI layer.
- **Patterns to follow:** Existing `codexAppServerPrototype` wiring in `VocalReview/UI/ReviewCanvasModel.swift`; app launch seed flow in `startSessionIfNeeded`; installed-app acceptance notes in `README.md`.
- **Test scenarios:** Starting the app with `fixture-offline` does not touch Codex or network; starting with `dev-codex` records that the profile is dev-only; missing hosted credentials blocks the brain call with setup text rather than falling back silently; the first seed reply comes from the selected backend profile; UI recovery still records malformed provider output.
- **Verification:** The installed app can launch with a non-Codex profile and reach the first coach reply.

### U4. Normalize brain adapters and demote Codex App Server

- **Goal:** Make all brain providers expose the same profile, trace, timeout, and capability contract.
- **Requirements:** R2, R3, R5, R6, R10, R12.
- **Dependencies:** U2.
- **Files:** `VocalReviewIntegrations/LLM/CodexAppServerBrain.swift`, `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift`, `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift`, `VocalReviewIntegrations/LLM/SubmitTurnJSONSchema.swift`, `VocalReviewBackend/Providers/BrainProviderFactory.swift`, `VocalReviewTests/OpenRouterCoachBrainTests.swift`, `VocalReviewTests/OpenAIResponsesBrainTests.swift`, `VocalReviewBackendTests/BrainProviderFactoryTests.swift`.
- **Approach:** Add a small adapter metadata layer around existing brains: provider id, model id, prompt id, schema id, structured-output support, network requirement, and timeout policy. Keep OpenRouter as the first broad model bakeoff surface and direct OpenAI as the first direct provider. Mark Codex App Server as `developmentOnly` in the registry so it cannot become the release default by missing key accident.
- **Patterns to follow:** `CoachBrain` and `LLMBrain` in `VocalReviewCore/Brain/SubmitTurnResult.swift`; request-shape tests in `OpenRouterCoachBrainTests` and `OpenAIResponsesBrainTests`; current context-hub guidance that OpenAI uses Responses API, Anthropic uses Messages API, and Gemini uses `@google/genai` for future non-Swift gateway work.
- **Test scenarios:** Every brain adapter produces trace metadata on success and failure; timeouts classify as provider failures; OpenRouter and OpenAI request-shape tests still pass; Codex profile selection fails in release mode; missing output text, malformed JSON, and silent empty content use common error categories.
- **Verification:** `VocalReviewReplay` can run the same fixture against fixture, OpenRouter, OpenAI, and Codex-dev profiles without changing code paths.

### U5. Put voice providers under runtime profiles

- **Goal:** Make transcription, synthesis, and turn mode swappable through the same backend profile model as the brain.
- **Requirements:** R5, R6, R8, R12.
- **Dependencies:** U2, U3.
- **Files:** `VocalReviewIntegrations/Voice/VoiceProtocols.swift`, `VocalReviewIntegrations/Voice/LocalParakeetCppTranscriber.swift`, `VocalReviewIntegrations/Voice/AppleSpeechTranscriber.swift`, `VocalReviewIntegrations/Voice/AppleSpeechSynthesizer.swift`, `VocalReviewIntegrations/Voice/PushToTalkTurnController.swift`, `VocalReviewBackend/Providers/VoiceProviderFactory.swift`, `VocalReviewTests/LocalParakeetCppTranscriberTests.swift`, `VocalReviewBackendTests/VoiceProviderFactoryTests.swift`.
- **Approach:** Keep the existing voice protocols, but create provider descriptors for Parakeet.cpp STT, Apple Speech STT, Apple TTS, push-to-talk, and auto-listen. The backend profile chooses one STT, one TTS, and one turn mode. Voice traces capture transcript length, confidence, correction count, listen duration, synthesis duration, and fallback decisions.
- **Patterns to follow:** `SpeechTurn.corrections`, `TrailingSilenceAwareTurnController`, and `voice.capture.finished` diagnostic events.
- **Test scenarios:** A profile selects Parakeet.cpp plus Apple TTS; a profile selects Apple Speech without changing engine behavior; correction dictionary summaries appear in traces; a missing local STT runtime produces a setup error instead of a hidden cascade; auto-listen traces include endpointing reason.
- **Verification:** Text replay remains independent from voice, while a voice smoke run records enough trace data to compare STT/TTS profiles.

### U6. Rebuild replay and provider evaluation around backend profiles

- **Goal:** Turn provider bakeoff into a first-class backend evaluation path instead of standalone scripts and `--brain` switches.
- **Requirements:** R9, R10, R11, R12, R14.
- **Dependencies:** U1, U2, U4.
- **Files:** `VocalReviewReplay/VocalReviewReplay.swift`, `VocalReviewCore/Eval/GoldenReplay.swift`, `VocalReviewBackend/Evaluation/BackendReplayRunner.swift`, `VocalReviewBackend/Evaluation/ProviderEvaluationReport.swift`, `VocalReviewBackend/Evaluation/ProviderScorecard.swift`, `VocalReviewCoreTests/GoldenReplayTests.swift`, `VocalReviewBackendTests/BackendReplayRunnerTests.swift`, `docs/coach/eval-local/run_sessions.py`.
- **Approach:** Replace `--brain fixture|codex|openrouter` with `--profile <profile-id>`. Run every turn through `ReviewBackend`, collect engine results plus provider traces, and emit machine-readable scorecards. Keep the Python scripts as historical fixtures or data import helpers until the Swift evaluator reaches parity.
- **Patterns to follow:** `ReplayReport` scoring in `VocalReviewCore/Eval/GoldenReplay.swift`; existing full-session lessons in `docs/plans/2026-06-06-coach-behavior-spec.md`; full-audit replay requirements in `docs/plans/2026-06-12-001-fix-review-feedback-rework-plan.md`.
- **Test scenarios:** Fixture profile produces a passing scorecard offline; a brain that drops an expected edit fails operation correctness; a spoken reply over 30 words fails spoken budget; a provider error records error class and latency; live profiles require explicit credentials and opt-in flags; results include profile id, provider ids, model ids, prompt id, schema id, and total estimated cost when available.
- **Verification:** One command can compare at least two profiles against the same JSONL fixture and produce deterministic offline output for CI.

### U7. Persist provider traces and expose them in audit artifacts

- **Goal:** Make provider behavior debuggable after a failed review or provider bakeoff.
- **Requirements:** R12, R15.
- **Dependencies:** U1, U6.
- **Files:** `VocalReviewCore/Persistence/SessionStore.swift`, `VocalReviewCore/Persistence/TranscriptTurn.swift`, `VocalReviewBackend/Runtime/ProviderTrace.swift`, `VocalReviewCoreTests/SessionStoreTests.swift`, `VocalReviewBackendTests/ProviderTraceTests.swift`.
- **Approach:** Store compact trace summaries with each turn and keep raw provider payloads out of normal audits unless a debug export is explicitly requested. Add audit sections for active profile, provider components, latency summary, failures, retry/fallback decisions, and profile changes during a session.
- **Patterns to follow:** `SessionAuditExporter.render`, event timeline rendering, and existing recovery events such as `turn.submitRecovered`.
- **Test scenarios:** Saving and loading a session preserves trace summaries; audit export names the active profile and providers; failed provider calls show error class without leaking API keys or full prompts; a fallback event names source and destination provider ids; debug export can be disabled for privacy.
- **Verification:** A failed replay leaves a readable audit explaining which provider failed and why.

### U8. Add settings, documentation, and default-profile rules

- **Goal:** Give dogfooding and release builds clear provider behavior.
- **Requirements:** R3, R5, R7, R13, R14.
- **Dependencies:** U2, U3, U6.
- **Files:** `VocalReview/Settings/AppSettings.swift`, `VocalReview/Onboarding/PermissionCoordinator.swift`, `VocalReviewBackend/Runtime/AppBackendFactory.swift`, `README.md`, `docs/coach/eval-local/README-keys.txt`, `VocalReviewTests/PermissionCoordinatorTests.swift`.
- **Approach:** Add a settings-backed active profile id, credential setup status, and dev-profile enable flag. Release builds refuse `dev-codex` unless explicitly enabled by a debug setting. Documentation should explain profile ids, credential sources, replay commands, and the rule that a profile needs full-session replay before it can become the default.
- **Patterns to follow:** README build/install instructions and the prior architecture plan's onboarding guidance.
- **Test scenarios:** Default release profile does not select Codex App Server; changing profile persists across launches; missing credential setup surfaces before the first brain turn; replay docs do not mention storing keys in repo files; onboarding can run a 10-second voice smoke under the selected profile.
- **Verification:** A fresh install has a visible setup path for the shipping profile and a separate dev-only path for Codex App Server experiments.

---

## Scope Boundaries

### In Scope

- A local in-process backend runtime.
- Provider profiles for brain, STT, TTS, and turn mode.
- A shared provider registry for app and replay.
- Provider trace persistence and audit summaries.
- Replay and scorecards across backend profiles.
- Demoting Codex App Server from silent default to dev-only adapter.

### Deferred to Follow-Up Work

- A hosted multi-user backend or cloud sync service.
- XPC daemonization or a local HTTP server after the in-process contract proves stable.
- Direct Anthropic, Gemini, Deepgram, Cartesia, or local model adapters beyond the first profile-compatible placeholders.
- Nightly simulated reviewer evaluation and hosted dashboarding.
- Cross-device settings sync.

### Outside This Plan

- Changing the GTD coach product behavior.
- Changing OmniFocus or Obsidian write semantics.
- Replacing the final commit gate.
- Reworking the visual design beyond settings and setup states needed for provider selection.

---

## Acceptance Examples

- AE1. Given the release app has no `OPENROUTER_API_KEY`, when it starts a review, then it does not silently choose Codex App Server. It shows setup or uses an explicit fixture/dev profile.
- AE2. Given the same golden fixture, when replay runs `--profile fixture-offline` and `--profile hosted-openrouter`, then both runs use `ReviewBackend` and produce comparable scorecards.
- AE3. Given a provider returns a spoken line that claims a change but edit extraction returns no operations, when the engine finishes the turn, then the scorecard flags a silent drop and the audit records the provider trace.
- AE4. Given a user switches STT from Parakeet.cpp to Apple Speech, when they complete a voice turn, then the review engine path, operation policy, and commit gate remain unchanged.
- AE5. Given a live provider times out during seed, when the installed app launches, then the app records the profile id, provider id, timeout class, and recovery reply without hanging before the first visible coach response.

---

## Risks And Mitigations

- **Boundary overbuild:** A new backend target can become ceremony if it only wraps existing calls. Mitigation: keep U1 narrow and prove value by moving app and replay through the same contract by U6.
- **Provider matrix sprawl:** Too many providers can revive the old cascade problem. Mitigation: profiles pick explicit providers, live runs are opt-in, and release defaults require full-session replay evidence.
- **Trace privacy risk:** Provider traces can contain task names, Obsidian excerpts, or prompts. Mitigation: audits store compact summaries by default and reserve raw payloads for explicit debug exports.
- **Evaluation false confidence:** Single-turn tests can pass while sessions fail. Mitigation: default provider promotion requires full-session replay, not only request-shape tests.
- **Codex dev path drift:** Keeping Codex App Server as an adapter can hide release bugs if dogfooding uses it too much. Mitigation: label it dev-only in traces and settings, and require release-profile installed-app smoke before closeout.

---

## Documentation And Operational Notes

- Update `README.md` to distinguish dev profiles from release profiles.
- Keep `docs/coach/eval-local/` until the Swift backend evaluator reaches parity, then either delete it or mark it historical.
- Store no provider keys in docs, fixtures, audits, scorecards, or plan artifacts.
- Treat provider scorecards as product evidence. Keep them under `docs/review-artifacts/` or another repo-backed review path when they guide a default-profile decision.
- Closeout for implementation should verify both backend replay and the installed app, because prior Codex App Server work proved those can diverge.

---

## Sources And Research

- `README.md` documents the current Codex App Server prototype default and build/install path.
- `VocalReview/UI/ReviewCanvasModel.swift` currently constructs `ReviewEngine`, provider adapters, voice, session store, and commit coordinator directly.
- `VocalReviewCore/Brain/SubmitTurnResult.swift` defines `CoachBrain`, `LLMBrain`, spoken turns, and edit extraction.
- `VocalReviewIntegrations/LLM/CodexAppServerBrain.swift` is the current Codex App Server adapter.
- `VocalReviewIntegrations/LLM/OpenRouterCoachBrain.swift` and `VocalReviewIntegrations/LLM/OpenAIResponsesBrain.swift` are the current hosted brain adapters.
- `VocalReviewIntegrations/Voice/VoiceProtocols.swift` defines the existing voice seams.
- `VocalReviewCore/Eval/GoldenReplay.swift` and `VocalReviewReplay/VocalReviewReplay.swift` define the current replay path.
- `docs/plans/2026-06-04-feat-vocal-review-native-rebuild-architecture-plan.md` established local-first voice, replay, and provider seams.
- `docs/plans/2026-06-06-001-feat-coach-two-call-brain-plan.md` established the two-call coach brain.
- `docs/plans/2026-06-06-coach-behavior-spec.md` records the full-session provider bakeoff lesson.
- `docs/plans/2026-06-12-001-fix-review-feedback-rework-plan.md` names the need for a real backend boundary and replay coverage.
