# Vocal Review

Vocal Review is a native macOS app for a voice-led GTD weekly review over OmniFocus and Obsidian.

Current sources of truth:

- UX and conversation spec: `docs/plans/2026-06-04-feat-vocal-review-rebuild-ux-spec-plan.md`
- Architecture plan: `docs/plans/2026-06-04-feat-vocal-review-native-rebuild-architecture-plan.md`

This repository is a greenfield native rebuild. The previous Bun, TypeScript, and Tauri implementation has been removed and is not reused.

The default local voice path uses the same Parakeet.cpp speech-to-text runtime as AutoImproveRecorder:

- Runtime: `~/Library/Application Support/AutoImproveRecorder/ParakeetCpp`
- Default STT: AutoImproveRecorder's current Parakeet.cpp mode when available; this machine currently uses `Parakeet.cpp Fast` (`tdt_ctc-110m-q4_k.gguf`)
- TTS: Apple `AVSpeechSynthesizer` with a tuned review-coach voice/rate configuration

The app now starts through a swappable backend runtime. A runtime profile picks the spoken brain provider, edit extraction provider, speech-to-text provider, text-to-speech provider, prompt version, schema version, and fallback policy before the SwiftUI app creates a review model.

Runtime profiles:

- `hosted-openrouter`: hosted brain and edit extraction through OpenRouter, with local Parakeet.cpp STT and Apple speech synthesis.
- `direct-openai`: hosted brain and edit extraction through OpenAI Responses, with local Parakeet.cpp STT and Apple speech synthesis.
- `fixture-offline`: deterministic fixture brain and text-only voice path for tests and offline replay.
- `dev-codex`: development-only Codex App Server brain, with local Parakeet.cpp STT and Apple speech synthesis.

Default profile selection is explicit. Set `VOCAL_REVIEW_PROFILE` to a profile id to force one. Without that variable, the registry picks `hosted-openrouter` when `OPENROUTER_API_KEY` is set, then `direct-openai` when `OPENAI_API_KEY` is set, then `fixture-offline`. The `dev-codex` profile only loads when `VOCAL_REVIEW_ENABLE_DEV_PROFILES=1` is set. Set `VOCAL_REVIEW_DISABLE_LOCAL_VOICE=1` to run the selected brain in text-only mode. For OpenRouter replay batches, set `VOCAL_REVIEW_OPENROUTER_MODEL` to test one model id across spoken and edit turns. Set `VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL` and `VOCAL_REVIEW_OPENROUTER_EDIT_MODEL` to split the spoken coach and structured edit extraction models.

On launch, the app silently seeds the brain with an opening review request and shows only the coach's first reply. The conversation pane keeps the full transcript visible and selectable so missed voice turns are recoverable on screen.

## Real Review Profile

Use this profile for a text-only GPT-5.5 dogfood run:

```sh
xcodebuild -project VocalReview.xcodeproj -scheme VocalReview -configuration Debug -derivedDataPath build build
launchctl setenv VOCAL_REVIEW_PROFILE hosted-openrouter
launchctl setenv VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL openai/gpt-5.5
launchctl setenv VOCAL_REVIEW_OPENROUTER_EDIT_MODEL openai/gpt-5.5
launchctl setenv VOCAL_REVIEW_OPENROUTER_EDIT_POLICY strict-medium-reasoning
launchctl setenv VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT 0
launchctl setenv VOCAL_REVIEW_TIMEOUT_SECONDS 90
launchctl setenv VOCAL_REVIEW_DISABLE_LOCAL_VOICE 1
open -n ./build/Build/Products/Debug/VocalReview.app
```

Launch with `open`, not the app binary, so macOS gives the SwiftUI app its normal window lifecycle. Audits are written to `~/Library/Application Support/Vocal Review/Audits/`. Staged edits do not write to OmniFocus or Obsidian until the commit gate records verified commit events.

Before a real review, run the preview full-session proof, the real-data no-write traversal, and the broad hosted corpus gate:

```sh
VOCAL_REVIEW_OPENROUTER_MODEL=openai/gpt-5.5 VOCAL_REVIEW_OPENROUTER_EDIT_POLICY=strict-medium-reasoning VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT=0 VOCAL_REVIEW_TIMEOUT_SECONDS=90 ./build/Build/Products/Debug/VocalReviewReplay full-session-dry-run --profile hosted-openrouter --verbose
VOCAL_REVIEW_OPENROUTER_MODEL=openai/gpt-5.5 VOCAL_REVIEW_OPENROUTER_EDIT_POLICY=strict-medium-reasoning VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT=0 VOCAL_REVIEW_TIMEOUT_SECONDS=90 ./build/Build/Products/Debug/VocalReviewReplay real-data-dry-run --profile hosted-openrouter --data-timeout-seconds 45 --verbose
VOCAL_REVIEW_OPENROUTER_MODEL=openai/gpt-5.5 VOCAL_REVIEW_OPENROUTER_EDIT_POLICY=strict-medium-reasoning VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT=0 VOCAL_REVIEW_TIMEOUT_SECONDS=90 ./build/Build/Products/Debug/VocalReviewReplay all-golden --profile hosted-openrouter
```

`real-data-dry-run` loads the same OmniFocus, Obsidian, tag, routing, and local GitHub context as the app. It advances through every loaded focus object, stages project review marks, reaches the commit gate, declines, writes an audit, and fails if any commit starts or applies an operation.

Unset the launch environment after the app starts if you do not want later launches to inherit it:

```sh
for key in VOCAL_REVIEW_PROFILE VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL VOCAL_REVIEW_OPENROUTER_EDIT_MODEL VOCAL_REVIEW_OPENROUTER_EDIT_POLICY VOCAL_REVIEW_OPENROUTER_EXEMPLAR_COUNT VOCAL_REVIEW_TIMEOUT_SECONDS VOCAL_REVIEW_DISABLE_LOCAL_VOICE; do
  launchctl unsetenv "$key"
done
```

## Build

Generate the Xcode project, then build:

```sh
xcodegen generate
xcodebuild -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS' build
```

Install and launch the app from a stable, certificate-signed bundle:

```sh
./scripts/install-vocal-review.sh
```

Use the install script for local dogfooding. It refuses to install ad-hoc or partially signed bundles because macOS microphone permissions are keyed to the app's signed identity.

Run tests:

```sh
xcodebuild -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS' test
```

Run the backend replay evaluator:

```sh
xcodebuild -project VocalReview.xcodeproj -scheme VocalReview -destination 'platform=macOS' -derivedDataPath ./build build
./build/Build/Products/Debug/VocalReviewReplay --profile fixture-offline
VOCAL_REVIEW_ENABLE_DEV_PROFILES=1 ./build/Build/Products/Debug/VocalReviewReplay --profile dev-codex
OPENROUTER_API_KEY=... ./build/Build/Products/Debug/VocalReviewReplay --profile hosted-openrouter
VOCAL_REVIEW_OPENROUTER_MODEL=x-ai/grok-build-0.1 OPENROUTER_API_KEY=... ./build/Build/Products/Debug/VocalReviewReplay --profile hosted-openrouter
VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL=google/gemma-4-31b-it VOCAL_REVIEW_OPENROUTER_EDIT_MODEL=mistralai/mistral-large-2512 OPENROUTER_API_KEY=... ./build/Build/Products/Debug/VocalReviewReplay --profile hosted-openrouter
OPENAI_API_KEY=... ./build/Build/Products/Debug/VocalReviewReplay --profile direct-openai
```

`VocalReviewReplay --brain codex` still works as a compatibility alias for `--profile dev-codex`, but new evaluation work should use profiles.

Run the OmniFocus operation contract suite:

```sh
./scripts/run-omni-operation-suite.sh
./scripts/run-omni-operation-suite.sh --live
```

The `--live` mode creates a disposable `[VocalReview Test ...]` namespace in the real OmniFocus database, verifies supported writes by reading OmniFocus back, and deletes the test data afterward. See `docs/omni-operation-contract.md`.
