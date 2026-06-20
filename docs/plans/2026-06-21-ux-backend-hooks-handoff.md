# UX → backend seams to wire (handoff for the architecture lane)

The 2026-06-21 UX/craft pass (see memory `vocal-review-design-direction`, "2026-06-21" note) built the UI for two features whose *producers* live in the Voice / Commit integration layers (Codex's lane). The UI consumers are in place with graceful fallbacks; wiring the producers makes them real. Both are additive — no UI changes required to light them up.

## 1. Real-audio waveform (the "is it actually hearing me?" cue)

**Today:** `WaveformBars` (in `VocalReview/UI/ReviewCanvasView.swift`) animates from a state-driven synthetic pulse — distinct per `Mode` (`.listening` = red/lively, `.processing` = accent/breathing, `.idle` = static). It does **not** react to the user's actual voice. This is the single biggest "voice-trust illusion" gap from the critique.

**Seam to add:**
1. `SpeechTranscriber` (`VocalReviewIntegrations/Voice/VoiceProtocols.swift`): expose a normalized input level, e.g.
   ```swift
   public protocol AudioLevelProviding: Sendable {
     /// 0…1 normalized mic level (fast attack / slow decay), emitted while capturing.
     var inputLevels: AsyncStream<Float> { get }
   }
   ```
   Conform `LocalParakeetCppTranscriber` and `AppleSpeechTranscriber`: in the existing capture path install/observe the `AVAudioEngine` input tap, compute per-buffer RMS (or peak), smooth (attack ~0.2 / decay ~0.05), map to 0…1, and yield. Reset to 0 on stop/cancel.
2. `TurnController` (or a `TrailingSilenceAwareTurnController`-style sub-protocol `AudioLevelAwareTurnController`) forwards the transcriber's `inputLevels`.
3. `ReviewCanvasModel`: add `var inputLevel: Double = 0`, updated from the stream **only while `micState == .listening`**, reset to 0 otherwise.
4. `WaveformBars`: add an optional `level: Double` input; when `mode == .listening`, drive each bar's `scaleEffect(y:)` from `level` via `mapRange` (clamped) instead of the synthetic `pulse`. Keep the synthetic breathing for `.processing`. Pass `level: model.inputLevel` from `voiceControlRow`.

**Acceptance:** bars track loudness while listening; silent = near-flat, loud = tall; no change to thinking/idle.

## 2. Per-operation commit results (true partial-write reporting)

**Today:** the commit-state machine (`CommitPhase` in `ReviewCanvasModel`) + the result banner (`commitResultBanner` in `ReviewCanvasView`) + the per-row `.applied` / `.failed` treatments (in `StagedRailView`) are all wired. `performCommitStage` already counts `output.appliedOperations.count` and `output.snapshot.stagedOperations.filter { $0.state == .failed }.count`. Partial detection is therefore **best-effort** — it only works if the commit layer actually sets those states / returns failures.

**Seam to add (in `CommitCoordinator` / the commit backend):**
1. On commit, set each `StagedOperation.state` in the returned snapshot to `.applied` or `.failed` (today most paths leave them `.staged` or clear them). The ledger already renders all six states, so this immediately produces ✓Synced / red+Retry rows.
2. Return an explicit failure list on the commit output, e.g. `failedOperations: [(ref: String, reason: String)]`, so the banner can name what didn't save. `CommitError.unverified(ref)` already exists per-op — surface it instead of collapsing to one thrown error.
3. Retry: `onRetry` in `StagedRailView` currently calls `model.commitStage` (re-commits everything). A `CommitCoordinator.retry(refs:)` that re-applies only `.failed` ops would be cleaner; wire `onRetry` to it.

**Acceptance:** a commit where one op fails verification shows `partial` banner ("Wrote N, but 1 didn't save"), the failed row turns red with a working Retry, and successful rows show ✓Synced.

---
Both are scoped, additive, and independently shippable. The UI will not regress if they're left unimplemented — it just stays at the current synthetic-waveform / best-effort-partial behavior.
