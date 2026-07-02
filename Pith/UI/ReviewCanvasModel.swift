import AppKit
import Foundation
import Observation
import SwiftUI
import PithBackend
import PithCore
import PithIntegrations

/// Provenance of the data on screen — drives the toolbar status color (never a string match).
enum DataSourceStatus {
  case pending, real, practice, blocked
}

/// The end-of-review write phase — a distinct, higher-stakes state than a voice turn.
enum CommitPhase: Equatable {
  case idle
  case committing
  case succeeded(applied: Int, reviewed: Int)
  case partial(applied: Int, failed: Int)
  case failed(String)
}

@MainActor
@Observable
final class ReviewCanvasModel {
  private let backend: any ReviewBackend
  private var turnController: (any TurnController)?
  private let turnControllerProvider: (() -> (any TurnController))?
  private var realtimeSession: (any RealtimeReviewSessionControlling)?
  private let realtimeSessionProvider: (() -> (any RealtimeReviewSessionControlling))?
  private let speechSynthesizer: (any SpeechSynthesizing)?
  private let reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))?
  private let microphonePermissionStatusProvider: @Sendable () -> MicrophonePermissionStatus
  private let microphonePermissionRequester: @Sendable () async -> MicrophonePermissionStatus
  let auditURL: URL?
  private(set) var snapshot: ReviewSnapshot
  @ObservationIgnored private var silenceAutoSubmitTask: Task<Void, Never>?
  @ObservationIgnored private var realtimeEventsTask: Task<Void, Never>?
  @ObservationIgnored private var autoListenSuspendedForRecovery = false
  @ObservationIgnored private var suppressNextRealtimeIdleEvent = false
  var draftText = ""
  var micState: MicState = .idle
  var microphonePermissionStatus: MicrophonePermissionStatus = .unavailable
  var autoListenEnabled: Bool
  var errorMessage: String?
  var lastCommitSummary: String?
  var dataSourceLabel: String
  var dataSourceStatus: DataSourceStatus = .pending
  var commitPhase: CommitPhase = .idle
  private var hasStartedSession = false
  private var hasLoadedAvailableTags = false

  init(
    backend: any ReviewBackend,
    snapshot: ReviewSnapshot,
    turnController: (any TurnController)? = nil,
    turnControllerProvider: (() -> (any TurnController))? = nil,
    realtimeSession: (any RealtimeReviewSessionControlling)? = nil,
    realtimeSessionProvider: (() -> (any RealtimeReviewSessionControlling))? = nil,
    speechSynthesizer: (any SpeechSynthesizing)? = nil,
    reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))? = nil,
    microphonePermissionStatusProvider: @escaping @Sendable () -> MicrophonePermissionStatus = {
      LocalParakeetCppTranscriber.microphonePermissionStatus()
    },
    microphonePermissionRequester: @escaping @Sendable () async -> MicrophonePermissionStatus = {
      await LocalParakeetCppTranscriber.requestMicrophonePermissionIfNeeded()
    },
    auditURL: URL? = nil,
    autoListenEnabled: Bool = false
  ) {
    self.backend = backend
    self.snapshot = snapshot
    self.turnController = turnController
    self.turnControllerProvider = turnControllerProvider
    self.realtimeSession = realtimeSession
    self.realtimeSessionProvider = realtimeSessionProvider
    self.speechSynthesizer = speechSynthesizer
    self.reviewDataLoader = reviewDataLoader
    self.microphonePermissionStatusProvider = microphonePermissionStatusProvider
    self.microphonePermissionRequester = microphonePermissionRequester
    self.auditURL = auditURL
    self.autoListenEnabled = autoListenEnabled
    dataSourceLabel = Self.initialDataSourceLabel(profile: backend.profile, hasReviewDataLoader: reviewDataLoader != nil)
    dataSourceStatus = backend.profile.id == RuntimeProfile.fixtureOffline.id ? .practice : .pending
    self.microphonePermissionStatus = (turnController != nil || turnControllerProvider != nil || realtimeSession != nil || realtimeSessionProvider != nil)
      ? microphonePermissionStatusProvider()
      : .unavailable
    if let realtimeSession {
      bindRealtimeEvents(realtimeSession)
    }
  }

  deinit {
    silenceAutoSubmitTask?.cancel()
    realtimeEventsTask?.cancel()
  }

  init(
    engine: ReviewEngine,
    commitCoordinator: CommitCoordinator,
    snapshot: ReviewSnapshot,
    turnController: (any TurnController)? = nil,
    turnControllerProvider: (() -> (any TurnController))? = nil,
    realtimeSession: (any RealtimeReviewSessionControlling)? = nil,
    realtimeSessionProvider: (() -> (any RealtimeReviewSessionControlling))? = nil,
    speechSynthesizer: (any SpeechSynthesizing)? = nil,
    reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))? = nil,
    microphonePermissionStatusProvider: @escaping @Sendable () -> MicrophonePermissionStatus = {
      LocalParakeetCppTranscriber.microphonePermissionStatus()
    },
    microphonePermissionRequester: @escaping @Sendable () async -> MicrophonePermissionStatus = {
      await LocalParakeetCppTranscriber.requestMicrophonePermissionIfNeeded()
    },
    auditURL: URL? = nil,
    autoListenEnabled: Bool = false
  ) {
    self.backend = InProcessReviewBackend(
      engine: engine,
      commitCoordinator: commitCoordinator,
      sessionID: UUID(),
      profile: .fixtureOffline,
      auditURL: auditURL
    )
    self.snapshot = snapshot
    self.turnController = turnController
    self.turnControllerProvider = turnControllerProvider
    self.realtimeSession = realtimeSession
    self.realtimeSessionProvider = realtimeSessionProvider
    self.speechSynthesizer = speechSynthesizer
    self.reviewDataLoader = reviewDataLoader
    self.microphonePermissionStatusProvider = microphonePermissionStatusProvider
    self.microphonePermissionRequester = microphonePermissionRequester
    self.auditURL = auditURL
    self.autoListenEnabled = autoListenEnabled
    dataSourceLabel = Self.initialDataSourceLabel(profile: backend.profile, hasReviewDataLoader: reviewDataLoader != nil)
    dataSourceStatus = backend.profile.id == RuntimeProfile.fixtureOffline.id ? .practice : .pending
    self.microphonePermissionStatus = (turnController != nil || turnControllerProvider != nil || realtimeSession != nil || realtimeSessionProvider != nil)
      ? microphonePermissionStatusProvider()
      : .unavailable
    if let realtimeSession {
      bindRealtimeEvents(realtimeSession)
    }
  }

  var canCommit: Bool {
    snapshot.stagedOperations.contains { $0.state == .staged }
  }

  var canFinishReview: Bool {
    canCommit || snapshot.stage == .stageCommitGate
  }

  var canUseVoice: Bool {
    turnController != nil || turnControllerProvider != nil || realtimeSession != nil || realtimeSessionProvider != nil
  }

  var canToggleVoiceTurn: Bool {
    canUseVoice && (micState == .idle || micState == .listening || micState == .thinking || micState == .speaking)
  }

  var canSubmitTurn: Bool {
    micState != .thinking && micState != .speaking && micState != .listening && micState != .transcribing
  }

  var canSubmitDraft: Bool {
    micState == .idle || micState == .listening
  }

  var runtimeProfileSummary: String {
    let profile = backend.profile
    let spokenModel = profile.spokenBrain.modelID ?? "none"
    let editModel = profile.editBrain.modelID ?? "none"
    if spokenModel == editModel {
      return "\(profile.id) · \(spokenModel)"
    }
    return "\(profile.id) · spoken \(spokenModel) · edit \(editModel)"
  }

  var latestCoachLine: String {
    lastCommitSummary ?? snapshot.transcript.last?.assistantReply ?? "Let's get the review current."
  }

  func startSessionIfNeeded() async {
    guard !hasStartedSession else { return }
    hasStartedSession = true
    recordDiagnosticEvent("ui.session.startRequested")
    await refreshMicrophonePermission(promptIfNeeded: false)
    guard snapshot.transcript.isEmpty else {
      await startAutoListeningIfAppropriate()
      return
    }
    micState = .thinking
    let didLoadReviewData = await loadReviewDataIfPossible()
    guard didLoadReviewData else {
      micState = .idle
      await startAutoListeningIfAppropriate()
      return
    }
    do {
      let output = try await backend.seedConversation(Self.seededKickoffUtterance)
      snapshot = output.snapshot
      micState = .speaking
      if let realtimeSession = ensureRealtimeSession() {
        try await realtimeSession.speak(output.spokenReply)
        return
      } else if let speechSynthesizer {
        try await speechSynthesizer.speak(output.spokenReply)
      }
      if micState == .speaking {
        micState = .idle
      }
      await startAutoListeningIfAppropriate()
    } catch {
      recordDiagnosticEvent(
        "ui.session.seedFailed",
        metadata: ["error": error.localizedDescription]
      )
      errorMessage = error.localizedDescription
      micState = .idle
    }
  }

  private func loadReviewDataIfPossible() async -> Bool {
    guard !hasLoadedAvailableTags, let reviewDataLoader else { return true }
    hasLoadedAvailableTags = true
    do {
      let reviewData = try await reviewDataLoader()
      guard !reviewData.focusObjects.isEmpty else {
        recordDiagnosticEvent("reviewData.loadEmpty")
        if backend.profile.id == RuntimeProfile.fixtureOffline.id {
          dataSourceLabel = "Practice data"
          dataSourceStatus = .practice
          errorMessage = "OmniFocus returned no active projects; using practice data."
          return true
        }
        dataSourceLabel = "Data blocked"
        dataSourceStatus = .blocked
        errorMessage = "OmniFocus returned no active projects. The real-review session did not start."
        return false
      }
      dataSourceLabel = "Real data"
      dataSourceStatus = .real
      snapshot = try await backend.replaceReviewData(
        focusObjects: reviewData.focusObjects,
        availableTags: reviewData.availableTags,
        routingDestinations: reviewData.routingDestinations,
        githubRepositories: reviewData.githubRepositories
      )
      return true
    } catch {
      recordDiagnosticEvent(
        "reviewData.loadFailed",
        metadata: ["error": error.localizedDescription]
      )
      if backend.profile.id == RuntimeProfile.fixtureOffline.id {
        dataSourceLabel = "Practice data"
        dataSourceStatus = .practice
        errorMessage = "Could not load OmniFocus data; using practice data. \(error.localizedDescription)"
        return true
      }
      dataSourceLabel = "Data blocked"
      dataSourceStatus = .blocked
      errorMessage = "Could not load OmniFocus data. The real-review session did not start. \(error.localizedDescription)"
      return false
    }
  }

  func submitDraft() {
    if realtimeSession != nil || realtimeSessionProvider != nil, micState == .listening {
      let utterance = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
      if utterance.isEmpty {
        stopRealtimeListening()
      } else {
        draftText = ""
        autoListenSuspendedForRecovery = false
        errorMessage = nil
        micState = .thinking
        Task {
          try? await realtimeSession?.finishListening()
          do {
            try await submitSynchronously(utterance: utterance, confidence: 1.0)
          } catch {
            await recoverFromSubmittedTurnFailure(error, utterance: utterance, confidence: 1.0)
          }
        }
      }
      return
    }
    if micState == .listening {
      let utterance = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
      if utterance.isEmpty {
        finishVoiceCapture(shouldSubmit: true)
      } else {
        draftText = ""
        cancelVoiceCaptureAndSubmit(utterance: utterance, confidence: 1.0)
      }
      return
    }
    let utterance = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !utterance.isEmpty else { return }
    draftText = ""
    submit(utterance: utterance, confidence: 1.0)
  }

  func toggleVoiceTurn() {
    guard canToggleVoiceTurn else { return }

    if realtimeSession != nil || realtimeSessionProvider != nil {
      toggleRealtimeConversation()
      return
    }

    if micState == .listening {
      finishVoiceCapture(shouldSubmit: false)
      return
    }

    if micState == .speaking {
      Task {
        await speechSynthesizer?.cancel()
        if micState == .speaking {
          micState = .idle
        }
        startVoiceCapture(isAutomatic: false)
      }
      return
    }

    startVoiceCapture(isAutomatic: false)
  }

  func setAutoListenEnabled(_ enabled: Bool) {
    autoListenEnabled = enabled
    guard enabled else {
      cancelSilenceAutoSubmit()
      stopRealtimeListening()
      return
    }
    autoListenSuspendedForRecovery = false
    Task {
      await startAutoListeningIfAppropriate()
    }
  }

  private func toggleRealtimeConversation() {
    switch micState {
    case .idle:
      startRealtimeListening(isAutomatic: false)
    case .speaking:
      Task {
        suppressNextRealtimeIdleEvent = true
        await ensureRealtimeSession()?.interrupt()
        micState = .idle
        startRealtimeListening(isAutomatic: false)
      }
    case .listening, .thinking, .transcribing:
      stopRealtimeListening()
    }
  }

  private func startRealtimeListening(isAutomatic: Bool) {
    guard let session = ensureRealtimeSession(), micState == .idle else { return }
    recordDiagnosticEvent(
      "realtime.capture.requested",
      metadata: ["automatic": String(isAutomatic)]
    )
    if !isAutomatic {
      autoListenSuspendedForRecovery = false
    }
    cancelSilenceAutoSubmit()
    errorMessage = nil
    micState = .listening
    Task {
      do {
        try await session.startListening()
        recordDiagnosticEvent(
          "realtime.capture.started",
          metadata: ["automatic": String(isAutomatic)]
        )
        await refreshMicrophonePermission(promptIfNeeded: false)
      } catch {
        await refreshMicrophonePermission(promptIfNeeded: false)
        recordDiagnosticEvent(
          "realtime.capture.startFailed",
          metadata: [
            "automatic": String(isAutomatic),
            "error": error.localizedDescription
          ]
        )
        errorMessage = error.localizedDescription
        if isAutomatic {
          autoListenSuspendedForRecovery = true
        }
        micState = .idle
      }
    }
  }

  private func stopRealtimeListening() {
    guard let session = realtimeSession else { return }
    Task {
      do {
        try await session.finishListening()
      } catch {
        errorMessage = error.localizedDescription
        await session.interrupt()
      }
      if micState != .speaking {
        micState = .idle
      }
    }
  }

  private func ensureRealtimeSession() -> (any RealtimeReviewSessionControlling)? {
    if let realtimeSession {
      return realtimeSession
    }
    guard let realtimeSessionProvider else {
      return nil
    }
    let session = realtimeSessionProvider()
    realtimeSession = session
    bindRealtimeEvents(session)
    return session
  }

  private func bindRealtimeEvents(_ session: any RealtimeReviewSessionControlling) {
    guard realtimeEventsTask == nil else { return }
    realtimeEventsTask = Task { [weak self, session] in
      for await event in session.events {
        await MainActor.run {
          self?.handleRealtimeEvent(event)
        }
      }
      // Reached when the stream ends or this task is cancelled (deinit cancels it — the
      // deinit itself cannot touch main-actor state). Close the socket and stop the mic so
      // a model replaced on a settings change tears its realtime session down instead of
      // leaving it streaming until the connection times out. close() is idempotent.
      await session.close()
    }
  }

  private func handleRealtimeEvent(_ event: RealtimeReviewSessionEvent) {
    switch event {
    case .state(let state):
      if state == .idle, suppressNextRealtimeIdleEvent {
        suppressNextRealtimeIdleEvent = false
        return
      }
      micState = micState(for: state)
      if state == .idle {
        Task { await startAutoListeningIfAppropriate() }
      }
    case .userTranscript(let transcript, let isFinal):
      if isFinal {
        // Only clear mid-turn. A late final-transcript event arriving after a failed turn's
        // recovery (micState already .idle) must not wipe the draft the recovery restored.
        if micState != .idle {
          draftText = ""
        }
      } else {
        draftText = transcript
      }
    case .assistantTranscript(let transcript, let isFinal):
      guard isFinal, !transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
      lastCommitSummary = nil
    case .snapshot(let updated):
      withAnimation(Self.ledgerSpring) { snapshot = updated }
      lastCommitSummary = nil
      errorMessage = nil
    case .error(let message):
      errorMessage = message
      autoListenSuspendedForRecovery = true
    }
  }

  private func micState(for state: RealtimeReviewVoiceState) -> MicState {
    switch state {
    case .idle:
      .idle
    case .listening:
      .listening
    case .thinking:
      .thinking
    case .speaking:
      .speaking
    }
  }

  private func startVoiceCapture(isAutomatic: Bool) {
    guard let turnController = ensureTurnController(), micState == .idle else { return }
    recordDiagnosticEvent(
      "voice.capture.requested",
      metadata: ["automatic": String(isAutomatic)]
    )
    if !isAutomatic {
      autoListenSuspendedForRecovery = false
    }
    cancelSilenceAutoSubmit()
    micState = .listening
    errorMessage = nil
    Task {
      do {
        try await turnController.start()
        recordDiagnosticEvent(
          "voice.capture.started",
          metadata: ["automatic": String(isAutomatic)]
        )
        await refreshMicrophonePermission(promptIfNeeded: false)
        scheduleSilenceAutoSubmitIfAppropriate()
      } catch {
        await refreshMicrophonePermission(promptIfNeeded: false)
        cancelSilenceAutoSubmit()
        recordDiagnosticEvent(
          "voice.capture.startFailed",
          metadata: [
            "automatic": String(isAutomatic),
            "error": error.localizedDescription
          ]
        )
        errorMessage = error.localizedDescription
        if isAutomatic {
          autoListenSuspendedForRecovery = true
        }
        micState = .idle
      }
    }
  }

  private func refreshMicrophonePermission(promptIfNeeded: Bool) async {
    guard canUseVoice else {
      microphonePermissionStatus = .unavailable
      return
    }
    microphonePermissionStatus = promptIfNeeded
      ? await microphonePermissionRequester()
      : microphonePermissionStatusProvider()
  }

  private func finishVoiceCapture(shouldSubmit: Bool) {
    cancelSilenceAutoSubmit()
    guard let turnController, micState == .listening else { return }
    let fallbackDraft = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
    micState = .transcribing
    Task {
      do {
        let turn = try await turnController.finish()
          _ = try? await backend.recordEvent(
            "voice.capture.finished",
            metadata: [
            "shouldSubmit": String(shouldSubmit),
            "transcriptCharacters": String(turn.transcript.count),
            "confidence": String(format: "%.3f", turn.confidence),
            "corrections": turn.corrections.map(\.auditSummary).joined(separator: ",")
          ]
        )
        let utterance = combinedDraft(with: turn.transcript)
        guard !utterance.isEmpty else {
          await recoverFromVoiceCaptureFailure(
            VoiceCaptureRecoveryError.emptyTranscript,
            fallbackDraft: fallbackDraft,
            shouldSubmitFallback: shouldSubmit
          )
          return
        }
        if shouldSubmit {
          draftText = ""
          do {
            try await submitSynchronously(utterance: utterance, confidence: turn.confidence)
          } catch {
            // A submit failure is NOT a capture failure: the transcript is good, the brain
            // call failed. Route to the submitted-turn recovery so the spoken words land back
            // in the draft box instead of vanishing with a capture-recovery error banner.
            await recoverFromSubmittedTurnFailure(error, utterance: utterance, confidence: turn.confidence)
          }
        } else {
          draftText = utterance
          micState = .idle
          await startAutoListeningIfAppropriate()
        }
      } catch {
        recordDiagnosticEvent(
          "voice.capture.finishFailed",
          metadata: [
            "shouldSubmit": String(shouldSubmit),
            "error": error.localizedDescription
          ]
        )
        await recoverFromVoiceCaptureFailure(
          error,
          fallbackDraft: fallbackDraft,
          shouldSubmitFallback: shouldSubmit
        )
      }
    }
  }

  private func cancelVoiceCaptureAndSubmit(utterance: String, confidence: Double) {
    cancelSilenceAutoSubmit()
    guard let turnController, micState == .listening else {
      submit(utterance: utterance, confidence: confidence)
      return
    }
    autoListenSuspendedForRecovery = false
    errorMessage = nil
    micState = .thinking
    Task {
      await turnController.cancel()
      do {
        try await submitSynchronously(utterance: utterance, confidence: confidence)
      } catch {
        await recoverFromSubmittedTurnFailure(error, utterance: utterance, confidence: confidence)
      }
    }
  }

  private func scheduleSilenceAutoSubmitIfAppropriate() {
    guard autoListenEnabled, let silenceAwareController = turnController as? any TrailingSilenceAwareTurnController else { return }
    silenceAutoSubmitTask = Task { [weak self, silenceAwareController] in
      do {
        try await silenceAwareController.waitForTrailingSilence(Self.trailingSilenceAutoSubmitSeconds)
        guard !Task.isCancelled else { return }
        await MainActor.run {
          self?.recordDiagnosticEvent(
            "voice.silenceAutoSubmit.candidate",
            metadata: [
              "initialSilenceSeconds": String(format: "%.2f", Self.trailingSilenceAutoSubmitSeconds),
              "confirmationSilenceSeconds": String(format: "%.2f", Self.trailingSilenceAutoSubmitConfirmationSeconds)
            ]
          )
        }
        try await Task.sleep(for: Self.trailingSilenceAutoSubmitGrace)
        guard !Task.isCancelled else { return }
        try await silenceAwareController.waitForTrailingSilence(Self.trailingSilenceAutoSubmitConfirmationSeconds)
        guard !Task.isCancelled else { return }
        await MainActor.run {
          self?.recordDiagnosticEvent(
            "voice.silenceAutoSubmit.triggered",
            metadata: ["source": "confirmedTrailingSilence"]
          )
          self?.finishVoiceCapture(shouldSubmit: true)
        }
      } catch is CancellationError {
        return
      } catch {
        return
      }
    }
  }

  private func cancelSilenceAutoSubmit() {
    silenceAutoSubmitTask?.cancel()
    silenceAutoSubmitTask = nil
  }

  private func combinedDraft(with transcript: String) -> String {
    let existing = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
    let spoken = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
    if existing.isEmpty { return spoken }
    if spoken.isEmpty { return existing }
    return "\(existing) \(spoken)"
  }

  private func submit(utterance: String, confidence: Double) {
    autoListenSuspendedForRecovery = false
    errorMessage = nil
    micState = .thinking

    Task {
      do {
        try await submitSynchronously(utterance: utterance, confidence: confidence)
      } catch {
        await recoverFromSubmittedTurnFailure(error, utterance: utterance, confidence: confidence)
      }
    }
  }

  private func submitSynchronously(utterance: String, confidence: Double) async throws {
    micState = .thinking
    let output = try await backend.submitText(utterance, asrConfidence: confidence)
    withAnimation(Self.ledgerSpring) { snapshot = output.snapshot }
    lastCommitSummary = nil
    var spokenReply = output.spokenReply
    if output.requestsCommit {
      do {
        spokenReply = try await performCommitStage(triggerEvent: "voice.commit.requested")
      } catch {
        recordDiagnosticEvent(
          "voice.commit.failed",
          metadata: ["error": error.localizedDescription]
        )
        errorMessage = error.localizedDescription
        micState = .idle
        await startAutoListeningIfAppropriate()
        return
      }
    }
    micState = .speaking
    if let realtimeSession = ensureRealtimeSession() {
      do {
        try await realtimeSession.speak(spokenReply)
      } catch {
        errorMessage = "Realtime playback failed: \(error.localizedDescription)"
        micState = .idle
        await startAutoListeningIfAppropriate()
      }
      return
    } else if let speechSynthesizer {
      do {
        try await speechSynthesizer.speak(spokenReply)
      } catch {
        errorMessage = "Speech playback failed: \(error.localizedDescription)"
      }
    } else {
      try? await Task.sleep(for: .milliseconds(350))
    }
    if micState == .speaking {
      micState = .idle
    }
    await startAutoListeningIfAppropriate()
  }

  private func startAutoListeningIfAppropriate() async {
    guard autoListenEnabled, canUseVoice, micState == .idle else { return }
    guard !autoListenSuspendedForRecovery else { return }
    guard draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
    if realtimeSession != nil || realtimeSessionProvider != nil {
      startRealtimeListening(isAutomatic: true)
      return
    }
    startVoiceCapture(isAutomatic: true)
  }

  private func recoverFromVoiceCaptureFailure(
    _ error: Error,
    fallbackDraft: String,
    shouldSubmitFallback: Bool
  ) async {
    if !fallbackDraft.isEmpty {
      if shouldSubmitFallback {
        draftText = ""
        do {
          try await submitSynchronously(utterance: fallbackDraft, confidence: 1.0)
        } catch {
          await recoverFromSubmittedTurnFailure(error, utterance: fallbackDraft, confidence: 1.0)
        }
      } else {
        draftText = fallbackDraft
        micState = .idle
      }
      return
    }

    autoListenSuspendedForRecovery = true
    micState = .idle
    if isEmptyVoiceTranscriptError(error) {
      await recordRecoveryReply(Self.emptyVoiceRecoveryReply)
    } else {
      errorMessage = error.localizedDescription
    }
  }

  private func recoverFromSubmittedTurnFailure(_ error: Error, utterance: String, confidence: Double) async {
    autoListenSuspendedForRecovery = true
    micState = .idle
    // Keep the failed turn's words in the draft box so recovery is one send click, not a
    // re-speak. The recovery turn below still records the utterance for the audit trail.
    if draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      draftText = utterance
    }
    recordDiagnosticEvent(
      "turn.submitRecovered",
      metadata: [
        "utteranceCharacters": String(utterance.count),
        "confidence": String(format: "%.3f", confidence),
        "error": error.localizedDescription
      ]
    )
    if isMalformedCoachOutputError(error) {
      let recordedRecovery = await recordRecoveryReply(
        Self.malformedTurnRecoveryReply,
        userUtterance: utterance,
        asrConfidence: confidence
      )
      if recordedRecovery {
        errorMessage = nil
      } else {
        errorMessage = error.localizedDescription
      }
      return
    }

    let reply = providerFailureRecoveryReply(for: error)
    _ = await recordRecoveryReply(
      reply,
      userUtterance: utterance,
      asrConfidence: confidence
    )
    errorMessage = userFacingProviderError(for: error)
  }

  private func userFacingProviderError(for error: Error) -> String {
    if let traceError = error as? ProviderCallTraceError {
      let provider = traceError.trace.providerID
      let model = traceError.trace.modelID ?? "unknown model"
      let errorClass = traceError.trace.errorClass ?? "providerError"
      let status = traceError.trace.statusCode.map { " HTTP \($0)" } ?? ""
      return "\(provider) \(model) failed with \(errorClass)\(status)."
    }
    return error.localizedDescription
  }

  private func providerFailureRecoveryReply(for error: Error) -> String {
    if let traceError = error as? ProviderCallTraceError {
      let provider = traceError.trace.providerID
      let model = traceError.trace.modelID ?? "unknown model"
      let lane = traceError.trace.lane.rawValue
      let errorClass = traceError.trace.errorClass ?? "providerError"
      let status = traceError.trace.statusCode.map { " HTTP \($0)" } ?? ""
      return "\(provider) \(model) failed during \(lane) with \(errorClass)\(status). No changes were staged. Your words are kept in the draft box — send again, or switch the runtime profile."
    }
    if let credentialError = error as? CredentialStoreError {
      return "\(credentialError.localizedDescription) No changes were staged. Fix the credential or switch runtime profile before continuing."
    }
    if let codexError = error as? CodexAppServerBrainError {
      switch codexError {
      case .timedOut:
        return "Codex App Server timed out before returning a turn. No changes were staged. Retry after increasing the timeout or switch runtime profile."
      default:
        return "\(codexError.localizedDescription) No changes were staged. Retry, or switch runtime profile before continuing."
      }
    }
    return "\(error.localizedDescription) No changes were staged. Retry, or switch runtime profile before continuing."
  }

  private func isMalformedCoachOutputError(_ error: Error) -> Bool {
    if error is SubmitTurnResultTextDecodingError {
      return true
    }
    if let traceError = error as? ProviderCallTraceError, traceError.trace.errorClass == "invalidJSON" {
      return true
    }
    if let openRouterError = error as? OpenRouterCoachBrainError {
      switch openRouterError {
      case .missingMessageContent:
        return true
      default:
        return false
      }
    }
    if let codexError = error as? CodexAppServerBrainError {
      switch codexError {
      case .invalidOutputText, .invalidResponse:
        return true
      default:
        return false
      }
    }
    return false
  }

  @discardableResult
  private func recordRecoveryReply(
    _ reply: String,
    userUtterance: String = "",
    asrConfidence: Double = 0
  ) async -> Bool {
    do {
      snapshot = try await backend.recordRecoveryTurn(
        userUtterance: userUtterance,
        asrConfidence: asrConfidence,
        assistantReply: reply
      )
      errorMessage = nil
      return true
    } catch {
      errorMessage = error.localizedDescription
      return false
    }
  }

  private func isEmptyVoiceTranscriptError(_ error: Error) -> Bool {
    if error is VoiceCaptureRecoveryError {
      return true
    }
    if let parakeetError = error as? LocalParakeetCppTranscriberError,
       case .emptyTranscript = parakeetError {
      return true
    }
    return false
  }

  private func ensureTurnController() -> (any TurnController)? {
    if let turnController {
      return turnController
    }
    guard let turnControllerProvider else {
      return nil
    }
    let controller = turnControllerProvider()
    turnController = controller
    return controller
  }

  func retract(_ stagedRef: String) {
    Task {
      do {
        let updated = try await backend.retract(stagedRef)
        withAnimation(Self.ledgerSpring) { snapshot = updated }
      } catch {
        errorMessage = error.localizedDescription
      }
    }
  }

  /// Apply a single-field correction the user made by editing a staged row in the rail.
  func editStaged(_ stagedRef: String, _ edit: StagedOperationEdit) {
    Task {
      do {
        let updated = try await backend.editStagedOperation(stagedRef, edit)
        withAnimation(Self.ledgerSpring) { snapshot = updated }
      } catch {
        errorMessage = error.localizedDescription
      }
    }
  }

  /// Re-speak the coach's most recent line (no-op in text-only mode).
  func repeatLastSpokenLine() {
    let line = snapshot.transcript.last?.assistantReply ?? latestCoachLine
    if let realtimeSession = ensureRealtimeSession() {
      Task {
        suppressNextRealtimeIdleEvent = true
        await realtimeSession.interrupt()
        micState = .speaking
        try? await realtimeSession.speak(line)
      }
      return
    }
    guard let speechSynthesizer else { return }
    Task {
      await speechSynthesizer.cancel()
      micState = .speaking
      try? await speechSynthesizer.speak(line)
      if micState == .speaking { micState = .idle }
    }
  }

  /// Prompt for microphone access (used by the denied/not-determined HUD state).
  func promptMicrophonePermission() {
    Task { await refreshMicrophonePermission(promptIfNeeded: true) }
  }

  func undoLatestEdit() {
    guard let latestRef = snapshot.stagedOperations.last?.ref else { return }
    retract(latestRef)
  }

  func undoAllEdits() {
    let refs = snapshot.stagedOperations.map(\.ref).reversed()
    guard !refs.isEmpty else { return }
    Task {
      do {
        for ref in refs {
          let updated = try await backend.retract(ref)
          withAnimation(Self.ledgerSpring) { snapshot = updated }
        }
      } catch {
        errorMessage = error.localizedDescription
      }
    }
  }

  var isCommitting: Bool { commitPhase == .committing }

  func dismissCommitResult() {
    if commitPhase != .committing { commitPhase = .idle }
  }

  func commitStage() {
    guard canFinishReview, commitPhase != .committing else { return }
    micState = .thinking
    Task {
      do {
        _ = try await performCommitStage(triggerEvent: "ui.commit.requested")
        micState = .idle
      } catch {
        recordDiagnosticEvent(
          "ui.commit.failed",
          metadata: ["error": error.localizedDescription]
        )
        errorMessage = error.localizedDescription
        micState = .idle
      }
    }
  }

  func openAuditLog() {
    guard let auditURL else {
      errorMessage = "Audit file is not available for this session."
      return
    }

    if FileManager.default.fileExists(atPath: auditURL.path) {
      NSWorkspace.shared.open(auditURL)
    } else {
      NSWorkspace.shared.open(auditURL.deletingLastPathComponent())
    }
  }

  @discardableResult
  private func performCommitStage(triggerEvent: String) async throws -> String {
    recordDiagnosticEvent(triggerEvent)
    commitPhase = .committing
    let activeBefore = snapshot.stagedOperations.filter(\.isActive).count
    do {
      let output = try await backend.commitStage()
      withAnimation(Self.ledgerSpring) { snapshot = output.snapshot }
      let count = output.appliedOperations.count
      let failed = output.snapshot.stagedOperations.filter { $0.state == .failed }.count
      let reviewedCount = output.reviewBookkeepingOperations.count
      let reviewSummary = reviewedCount == 0
        ? ""
        : "; marked \(reviewedCount) project\(reviewedCount == 1 ? "" : "s") reviewed"
      let summary = "Committed \(count) staged change\(count == 1 ? "" : "s")\(reviewSummary)."
      lastCommitSummary = summary
      let applied = count > 0 ? count : max(0, activeBefore - failed)
      commitPhase = failed > 0
        ? .partial(applied: applied, failed: failed)
        : .succeeded(applied: applied, reviewed: reviewedCount)
      return summary
    } catch {
      commitPhase = .failed(error.localizedDescription)
      throw error
    }
  }

  static func prototype(useLocalVoice: Bool = false) -> ReviewCanvasModel {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      let reply: String
      let ops: [OperationProposal]
      let lowercased = context.utterance.lowercased()
      let flowSignal: FlowSignal
      if lowercased.contains("next project") || lowercased.contains("move on") || lowercased.contains("current") {
        ops = []
        flowSignal = .advance
        reply = "Moving on. Let's check the next project."
      } else if lowercased.contains("project title") || lowercased.contains("rename project") {
        ops = [
          OperationProposal(
            op: .updateProjectTitle,
            targetRef: context.focus.project?.ref,
            title: context.utterance,
            text: nil,
            date: nil,
            status: nil,
            needsConfirmation: false,
            confidence: 0.9
          )
        ]
        flowSignal = .stay
        reply = "Staged the project title update. What else should we decide here?"
      } else if lowercased.contains("instead") || lowercased.contains("replace") || lowercased.contains("rename") {
        ops = [
          OperationProposal(
            op: .updateTaskTitle,
            targetRef: context.focus.tasks.first?.ref,
            title: context.utterance,
            text: nil,
            date: nil,
            status: nil,
            needsConfirmation: false,
            confidence: 0.9
          )
        ]
        flowSignal = .stay
        reply = "Staged the title update. What should we check next?"
      } else if lowercased.contains("tag ") || lowercased.contains("context ") {
        ops = [
          OperationProposal(
            op: .applyTags,
            targetRef: context.focus.tasks.first?.ref,
            tags: ["Computer"],
            confidence: 0.9
          )
        ]
        flowSignal = .stay
        reply = "Staged the tag update. What should we check next?"
      } else if lowercased.contains("manon") || lowercased.contains("contractor's number") {
        ops = [
          OperationProposal(
            op: .createNextAction,
            targetRef: context.focus.project?.ref,
            title: context.utterance,
            text: nil,
            date: nil,
            status: nil,
            needsConfirmation: false,
            confidence: 0.9
          )
        ]
        flowSignal = .stay
        reply = "Staged that. What else should we decide here?"
      } else if lowercased.contains("get rid") || lowercased.contains("remove") || lowercased.contains("delete") || lowercased.contains("drop") {
        ops = [
          OperationProposal(
            op: .dropTask,
            targetRef: context.focus.tasks.first?.ref,
            title: nil,
            text: nil,
            date: nil,
            status: nil,
            needsConfirmation: true,
            confidence: 0.9
          )
        ]
        flowSignal = .stay
        reply = "Ready to drop that task."
      } else if context.utterance.localizedCaseInsensitiveContains("done") {
        ops = [
          OperationProposal(
            op: .markTaskDone,
            targetRef: context.focus.tasks.first?.ref,
            title: nil,
            text: nil,
            date: nil,
            status: nil,
            needsConfirmation: false,
            confidence: 0.9
          )
        ]
        flowSignal = .stay
        reply = "Staged that. Anything else here?"
      } else if context.utterance.localizedCaseInsensitiveContains("next") {
        ops = [
          OperationProposal(
            op: .createNextAction,
            targetRef: context.focus.project?.ref,
            title: context.utterance,
            text: nil,
            date: nil,
            status: nil,
            needsConfirmation: false,
            confidence: 0.86
          )
        ]
        flowSignal = .stay
        reply = "Staged that. Does this project feel current?"
      } else {
        ops = []
        flowSignal = .stay
        reply = "Got it. What is the next physical action?"
      }
      return SubmitTurnResult(
        operations: ops,
        flowSignal: flowSignal,
        spokenReply: reply,
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    let turnControllerProvider: (() -> (any TurnController))? = useLocalVoice
      ? { PushToTalkTurnController(transcriber: LocalParakeetCppTranscriber(configuration: .pithDefault)) }
      : nil

    return ReviewCanvasModel(
      engine: engine,
      commitCoordinator: CommitCoordinator(applier: PreviewOperationApplier()),
      snapshot: session.snapshot,
      turnControllerProvider: turnControllerProvider,
      speechSynthesizer: useLocalVoice ? AppleSpeechSynthesizer() : nil,
      autoListenEnabled: useLocalVoice
    )
  }

  static func preview() -> ReviewCanvasModel {
    prototype()
  }

  static func codexAppServerPrototype(useLocalVoice: Bool = true) -> ReviewCanvasModel {
    backendPrototype(profileID: RuntimeProfile.devCodex.id, useLocalVoice: useLocalVoice, allowsDevelopmentProfiles: true)
  }

  static func backendPrototype(settings: AppSettings) -> ReviewCanvasModel {
    backendPrototype(
      profileID: settings.runtimeProfileID,
      useLocalVoice: settings.usesLocalVoice,
      allowsDevelopmentProfiles: settings.allowsDevelopmentProfiles,
      openRouterSpokenModelID: settings.openRouterSpokenModelID,
      openRouterEditModelID: settings.openRouterEditModelID,
      openRouterEditRequestPolicy: settings.openRouterEditRequestPolicy,
      openRouterEditSupportedParameters: settings.openRouterEditSupportedParameters
    )
  }

  static func backendPrototype(
    profileID: String? = nil,
    useLocalVoice: Bool = true,
    allowsDevelopmentProfiles: Bool = ProcessInfo.processInfo.environment["PITH_ENABLE_DEV_PROFILES"] == "1",
    openRouterSpokenModelID: String? = nil,
    openRouterEditModelID: String? = nil,
    openRouterEditRequestPolicy: OpenRouterRequestPolicy? = nil,
    openRouterEditSupportedParameters: Set<String>? = nil
  ) -> ReviewCanvasModel {
    do {
      let runtime = try AppBackendFactory.makeRuntime(
        profileID: profileID,
        useLocalVoice: useLocalVoice,
        allowsDevelopmentProfiles: allowsDevelopmentProfiles,
        openRouterSpokenModelID: openRouterSpokenModelID,
        openRouterEditModelID: openRouterEditModelID,
        openRouterEditRequestPolicy: openRouterEditRequestPolicy,
        openRouterEditSupportedParameters: openRouterEditSupportedParameters
      )
      return ReviewCanvasModel(
        backend: runtime.backend,
        snapshot: runtime.snapshot,
        turnControllerProvider: runtime.turnControllerProvider,
        realtimeSessionProvider: runtime.realtimeSessionProvider,
        speechSynthesizer: runtime.speechSynthesizer,
        reviewDataLoader: runtime.reviewDataLoader,
        microphonePermissionStatusProvider: runtime.microphonePermissionStatusProvider,
        microphonePermissionRequester: runtime.microphonePermissionRequester,
        auditURL: runtime.auditURL,
        autoListenEnabled: useLocalVoice && (runtime.turnControllerProvider != nil || runtime.realtimeSessionProvider != nil)
      )
    } catch {
      let session = ReviewSession(stage: .projectWalk, focusObjects: [])
      let backend = StartupBlockedReviewBackend(
        snapshot: session.snapshot,
        profile: startupProfile(profileID: profileID, allowsDevelopmentProfiles: allowsDevelopmentProfiles),
        error: error
      )
      let model = ReviewCanvasModel(
        backend: backend,
        snapshot: session.snapshot,
        autoListenEnabled: false
      )
      model.dataSourceLabel = "Startup blocked"
      model.dataSourceStatus = .blocked
      model.errorMessage = error.localizedDescription
      return model
    }
  }

  private static func initialDataSourceLabel(profile: RuntimeProfile, hasReviewDataLoader: Bool) -> String {
    if profile.id == RuntimeProfile.fixtureOffline.id {
      return "Practice data"
    }
    return hasReviewDataLoader ? "Real data pending" : "No data loader"
  }

  private static func startupProfile(profileID: String?, allowsDevelopmentProfiles: Bool) -> RuntimeProfile {
    (try? ProviderRegistry(allowsDevelopmentProfiles: allowsDevelopmentProfiles).profile(id: profileID))
      ?? .fixtureOffline
  }

  private static let seededKickoffUtterance = """
  Guide me through my weekly review. Start the session as the coach: orient me to the current focus, ask exactly one useful first question, and do not stage any operations yet.
  """

  /// Spring used when the page/ledger mutates so edits animate in instead of popping.
  static let ledgerSpring = Animation.spring(response: 0.42, dampingFraction: 0.82)

  private static let trailingSilenceAutoSubmitSeconds: TimeInterval = 5
  private static let trailingSilenceAutoSubmitConfirmationSeconds: TimeInterval = 1.25
  private static let trailingSilenceAutoSubmitGrace: Duration = .milliseconds(650)
  private static let emptyVoiceRecoveryReply = "I didn’t catch usable speech, so I didn’t send a turn. The last question still stands; type the answer or press Listen again."
  private static let malformedTurnRecoveryReply = "I lost that coach response, but no changes were staged. Your words are kept in the draft box — send them again or rephrase."

  private func recordDiagnosticEvent(_ name: String, metadata: [String: String] = [:]) {
    Task {
      _ = try? await backend.recordEvent(name, metadata: metadata)
    }
  }
}

private enum VoiceCaptureRecoveryError: LocalizedError {
  case emptyTranscript

  var errorDescription: String? {
    switch self {
    case .emptyTranscript:
      "Voice transcription returned an empty transcript."
    }
  }
}

private struct PreviewOperationApplier: OperationApplier {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    AppliedOperation(stagedRef: operation.ref, sink: "Preview", externalID: operation.targetID, verified: true)
  }
}

private actor StartupBlockedReviewBackend: ReviewBackend {
  nonisolated let profile: RuntimeProfile
  nonisolated let sessionID = UUID()
  nonisolated let auditURL: URL? = nil

  private let snapshot: ReviewSnapshot
  private let errorDescription: String

  init(snapshot: ReviewSnapshot, profile: RuntimeProfile, error: Error) {
    self.snapshot = snapshot
    self.profile = profile
    errorDescription = error.localizedDescription
  }

  func recordEvent(_ name: String, metadata: [String: String]) async throws -> ReviewSnapshot {
    snapshot
  }

  func seedConversation(_ seedUtterance: String) async throws -> EngineOutput {
    throw startupError
  }

  func submitText(_ utterance: String, asrConfidence: Double) async throws -> EngineOutput {
    throw startupError
  }

  func replaceReviewData(
    focusObjects: [FocusObject],
    availableTags: [OmniFocusTagSnapshot],
    routingDestinations: [RoutingDestinationSnapshot],
    githubRepositories: [GitHubRepositorySnapshot]
  ) async throws -> ReviewSnapshot {
    throw startupError
  }

  func recordRecoveryTurn(
    userUtterance: String,
    asrConfidence: Double,
    assistantReply: String
  ) async throws -> ReviewSnapshot {
    snapshot
  }

  func retract(_ stagedRef: String) async throws -> ReviewSnapshot {
    throw startupError
  }

  func editStagedOperation(_ stagedRef: String, _ edit: StagedOperationEdit) async throws -> ReviewSnapshot {
    throw startupError
  }

  func commitStage() async throws -> CommitStageOutput {
    throw startupError
  }

  private var startupError: StartupBlockedReviewBackendError {
    StartupBlockedReviewBackendError(message: errorDescription)
  }
}

private struct StartupBlockedReviewBackendError: LocalizedError, Sendable {
  var message: String

  var errorDescription: String? {
    "Pith startup is blocked: \(message)"
  }
}
