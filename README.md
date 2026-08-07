# Pith

Pith is a native macOS app for a voice-led GTD weekly review over OmniFocus and Obsidian.

Current sources of truth:

- UX and conversation spec: `docs/plans/2026-06-04-feat-pith-rebuild-ux-spec-plan.md`
- Architecture plan: `docs/plans/2026-06-04-feat-pith-native-rebuild-architecture-plan.md`

This repository is a greenfield native rebuild. The previous Bun, TypeScript, and Tauri implementation has been removed and is not reused.

The default local voice path uses the same Parakeet.cpp speech-to-text runtime as AutoImproveRecorder:

- Runtime: `~/Library/Application Support/AutoImproveRecorder/ParakeetCpp`
- Default STT: AutoImproveRecorder's current Parakeet.cpp mode when available; this machine currently uses `Parakeet.cpp Fast` (`tdt_ctc-110m-q4_k.gguf`)
- TTS: Apple `AVSpeechSynthesizer` with a tuned review-coach voice/rate configuration

The app now starts through a swappable backend runtime. A runtime profile picks the spoken brain provider, edit extraction provider, speech-to-text provider, text-to-speech provider, prompt version, schema version, and fallback policy before the SwiftUI app creates a review model.

Runtime profiles:

- `hosted-openrouter`: hosted brain and edit extraction through OpenRouter, with local Parakeet.cpp STT and Apple speech synthesis.
- `direct-openai`: hosted brain and edit extraction through OpenAI Responses, with local Parakeet.cpp STT and Apple speech synthesis.
- `direct-openai-realtime-test`: development-only GPT-Realtime-2 lane with native Realtime microphone input, semantic VAD, model audio output, and local Pith staging/commit validation.
- `fixture-offline`: deterministic fixture brain and text-only voice path for tests and offline replay.
- `dev-codex`: development-only Codex App Server brain, with local Parakeet.cpp STT and Apple speech synthesis.

Default profile selection is explicit. Set `PITH_PROFILE` to a profile id to force one. Without that variable, the registry picks `hosted-openrouter` when `OPENROUTER_API_KEY` is set, then `direct-openai` when `OPENAI_API_KEY` is set, then `fixture-offline`. Development-only profiles, including `direct-openai-realtime-test` and `dev-codex`, only load when `PITH_ENABLE_DEV_PROFILES=1` is set or the Settings window enables development profiles. Set `PITH_DISABLE_LOCAL_VOICE=1` to run the selected brain in text-only mode. For OpenRouter replay batches, set `PITH_OPENROUTER_MODEL` to test one model id across spoken and edit turns. Set `PITH_OPENROUTER_SPOKEN_MODEL` and `PITH_OPENROUTER_EDIT_MODEL` to split the spoken coach and structured edit extraction models.

On launch, the app silently seeds the brain with an opening review request and shows only the coach's first reply. The conversation pane keeps the full transcript visible and selectable so missed voice turns are recoverable on screen.

## Real Review Profile

The `hosted-openrouter` default is `google/gemini-3.1-flash-lite` on both lanes with the
`schema-no-reasoning-param` edit policy (bake-off: `docs/plans/2026-06-23-newer-gemini-model-bakeoff.md`).
The dogfood recipe below pins those values explicitly; drop the overrides to use the profile default.

```sh
xcodebuild -project Pith.xcodeproj -scheme Pith -configuration Debug -derivedDataPath build build
launchctl setenv PITH_PROFILE hosted-openrouter
launchctl setenv PITH_OPENROUTER_SPOKEN_MODEL google/gemini-3.1-flash-lite
launchctl setenv PITH_OPENROUTER_EDIT_MODEL google/gemini-3.1-flash-lite
launchctl setenv PITH_OPENROUTER_EDIT_POLICY schema-no-reasoning-param
launchctl setenv PITH_OPENROUTER_EXEMPLAR_COUNT 0
launchctl setenv PITH_TIMEOUT_SECONDS 90
launchctl setenv PITH_DISABLE_LOCAL_VOICE 1
open -n ./build/Build/Products/Debug/Pith.app
```

Launch with `open`, not the app binary, so macOS gives the SwiftUI app its normal window lifecycle. Audits are written to `~/Library/Application Support/Pith/Audits/`. Staged edits do not write to OmniFocus or Obsidian until the commit gate records verified commit events.

Before a real review, run the preview full-session proof, the real-data no-write traversal, and the broad hosted corpus gate:

```sh
PITH_OPENROUTER_MODEL=google/gemini-3.1-flash-lite PITH_OPENROUTER_EDIT_POLICY=schema-no-reasoning-param PITH_OPENROUTER_EXEMPLAR_COUNT=0 PITH_TIMEOUT_SECONDS=90 ./build/Build/Products/Debug/PithReplay full-session-dry-run --profile hosted-openrouter --verbose
PITH_OPENROUTER_MODEL=google/gemini-3.1-flash-lite PITH_OPENROUTER_EDIT_POLICY=schema-no-reasoning-param PITH_OPENROUTER_EXEMPLAR_COUNT=0 PITH_TIMEOUT_SECONDS=90 ./build/Build/Products/Debug/PithReplay real-data-dry-run --profile hosted-openrouter --data-timeout-seconds 45 --verbose
PITH_OPENROUTER_MODEL=google/gemini-3.1-flash-lite PITH_OPENROUTER_EDIT_POLICY=schema-no-reasoning-param PITH_OPENROUTER_EXEMPLAR_COUNT=0 PITH_TIMEOUT_SECONDS=90 ./build/Build/Products/Debug/PithReplay all-golden --profile hosted-openrouter
```

`real-data-dry-run` loads the same OmniFocus, Obsidian, tag, routing, and local GitHub context as the app. It advances through every loaded focus object, stages project review marks, reaches the commit gate, declines, writes an audit, and fails if any commit starts or applies an operation.

Unset the launch environment after the app starts if you do not want later launches to inherit it:

```sh
for key in PITH_PROFILE PITH_OPENROUTER_SPOKEN_MODEL PITH_OPENROUTER_EDIT_MODEL PITH_OPENROUTER_EDIT_POLICY PITH_OPENROUTER_EXEMPLAR_COUNT PITH_TIMEOUT_SECONDS PITH_DISABLE_LOCAL_VOICE; do
  launchctl unsetenv "$key"
done
```

## GPT-Realtime-2 Review Profile

`direct-openai-realtime-test` is the current GPT-Realtime-2 dogfood lane. It opens a Realtime WebSocket session, streams mono 24 kHz PCM microphone audio to GPT-Realtime-2, uses semantic VAD for spoken turns, and plays model audio returned as Realtime PCM deltas. It does not create a Parakeet.cpp turn controller or an Apple speech synthesizer.

The local Pith backend still owns staging, validation, retraction, and commit. The Realtime session can submit a heard review turn through a function call; Pith applies the result locally and returns an exact line for the model to read aloud.

The profile is development-only and opt-in:

```sh
xcodebuild -project Pith.xcodeproj -scheme Pith -configuration Debug -derivedDataPath build build
launchctl setenv PITH_ENABLE_DEV_PROFILES 1
launchctl setenv PITH_PROFILE direct-openai-realtime-test
open -n ./build/Build/Products/Debug/Pith.app
```

The app can read `OPENAI_API_KEY` from process environment, Keychain, or a local `.env`/`.env.local` when launched from the repo. The Settings window now includes OpenAI key status plus save/remove controls. For a command-line no-write proof:

```sh
./build/Build/Products/Debug/PithReplay realtime-smoke --verbose
./build/Build/Products/Debug/PithReplay real-data-dry-run --profile direct-openai-realtime-test --data-timeout-seconds 45 --verbose
```

`real-data-dry-run` declines at the commit gate by default. Use it before a real review to confirm model access, credential resolution, real-data loading, staging, audit export, and no external writes.

## Build

Generate the Xcode project, then build:

```sh
xcodegen generate
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' build
```

Install and launch the app from a stable, certificate-signed bundle:

```sh
./scripts/install-pith.sh
```

Use the install script for local dogfooding. It refuses to install ad-hoc or partially signed bundles because macOS microphone permissions are keyed to the app's signed identity.

Run tests:

```sh
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test
```

CI runs the same tests plus the offline golden replay on every PR (`.github/workflows/ci.yml`). The hosted quality gate (real models, API keys) stays manual.

Plan documents live in `docs/plans/`; the [plans index](docs/plans/README.md) says which are authoritative versus historical.

Run the backend replay evaluator:

```sh
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' -derivedDataPath ./build build
./build/Build/Products/Debug/PithReplay --profile fixture-offline
PITH_ENABLE_DEV_PROFILES=1 ./build/Build/Products/Debug/PithReplay --profile dev-codex
OPENROUTER_API_KEY=... ./build/Build/Products/Debug/PithReplay --profile hosted-openrouter
PITH_OPENROUTER_MODEL=x-ai/grok-build-0.1 OPENROUTER_API_KEY=... ./build/Build/Products/Debug/PithReplay --profile hosted-openrouter
PITH_OPENROUTER_SPOKEN_MODEL=google/gemma-4-31b-it PITH_OPENROUTER_EDIT_MODEL=mistralai/mistral-large-2512 OPENROUTER_API_KEY=... ./build/Build/Products/Debug/PithReplay --profile hosted-openrouter
OPENAI_API_KEY=... ./build/Build/Products/Debug/PithReplay --profile direct-openai
PITH_ENABLE_DEV_PROFILES=1 OPENAI_API_KEY=... ./build/Build/Products/Debug/PithReplay --profile direct-openai-realtime-test
```

`PithReplay --brain codex` still works as a compatibility alias for `--profile dev-codex`, but new evaluation work should use profiles.

Run the OmniFocus operation contract suite:

```sh
./scripts/run-omni-operation-suite.sh
./scripts/run-omni-operation-suite.sh --live
```

The `--live` mode creates a disposable `[Pith Test ...]` namespace in the real OmniFocus database, verifies supported writes by reading OmniFocus back, and deletes the test data afterward. See `docs/omni-operation-contract.md`.
