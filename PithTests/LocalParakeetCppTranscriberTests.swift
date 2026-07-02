import XCTest
@testable import Pith
@testable import PithBackend
@testable import PithCore
@testable import PithIntegrations

final class LocalParakeetCppTranscriberTests: XCTestCase {
  func testDefaultConfigurationUsesAutoImproveRecorderRuntimeAndPreferredVariant() {
    let configuration = LocalParakeetCppConfiguration()

    XCTAssertEqual(configuration.variant, LocalParakeetCppConfiguration.autoImproveRecorderPreferredVariant)
    XCTAssertTrue(configuration.installBaseURL.path.hasSuffix("Library/Application Support/AutoImproveRecorder/ParakeetCpp"))
  }

  func testAutoImproveRecorderModeMapping() {
    XCTAssertEqual(
      LocalParakeetCppConfiguration.variant(forAutoImproveRecorderTranscriptionMode: "localParakeetCppFast"),
      .fast110M
    )
    XCTAssertEqual(
      LocalParakeetCppConfiguration.variant(forAutoImproveRecorderTranscriptionMode: "localParakeetCppRecommended"),
      .recommended06B
    )
    XCTAssertEqual(
      LocalParakeetCppConfiguration.variant(forAutoImproveRecorderTranscriptionMode: nil),
      .fast110M
    )
  }

  func testVariantsMatchInstalledAirModelNames() {
    XCTAssertEqual(LocalParakeetCppVariant.fast110M.modelFilename, "tdt_ctc-110m-q4_k.gguf")
    XCTAssertEqual(LocalParakeetCppVariant.recommended06B.modelFilename, "tdt-0.6b-v2-q4_k.gguf")
    XCTAssertTrue(LocalParakeetCppVariant.fast110M.forceCPU)
    XCTAssertFalse(LocalParakeetCppVariant.recommended06B.forceCPU)
  }

  func testPithDefaultUsesRecommendedParakeetVariant() {
    XCTAssertEqual(LocalParakeetCppConfiguration.pithDefault.variant, .recommended06B)
  }

  @MainActor
  func testLocalVoiceFactoriesEnableAutoListenByDefault() {
    XCTAssertTrue(ReviewCanvasModel.prototype(useLocalVoice: true).autoListenEnabled)
    XCTAssertTrue(ReviewCanvasModel.codexAppServerPrototype(useLocalVoice: true).autoListenEnabled)
    XCTAssertFalse(ReviewCanvasModel.prototype(useLocalVoice: false).autoListenEnabled)
    XCTAssertFalse(ReviewCanvasModel.codexAppServerPrototype(useLocalVoice: false).autoListenEnabled)
  }

  func testDecodeTranscriptAcceptsParakeetJSON() throws {
    let text = try ParakeetCppRunner.decodeTranscript(
      stdout: #"{"ok":true,"text":"Search logs for first coach reply."}"#,
      provider: "parakeet.cpp"
    )

    XCTAssertEqual(text, "Search logs for first coach reply.")
  }

  func testDecodeTranscriptRejectsParakeetErrorJSON() {
    XCTAssertThrowsError(
      try ParakeetCppRunner.decodeTranscript(
        stdout: #"{"ok":false,"error":"missing model"}"#,
        provider: "parakeet.cpp"
      )
    ) { error in
      XCTAssertEqual(
        error as? LocalParakeetCppTranscriberError,
        .processFailed(provider: "parakeet.cpp", status: -1, stderr: "missing model")
      )
    }
  }

  func testSpeechCorrectionDictionaryCorrectsKnownNames() {
    let result = SpeechCorrectionDictionary.pithDefault.apply(to: "Ask Manhal about the installed-app proof.")

    XCTAssertEqual(result.text, "Ask Manon about the installed-app proof.")
    XCTAssertEqual(result.corrections, [SpeechCorrection(original: "Manhal", replacement: "Manon")])
  }

  func testSpeechCorrectionDictionaryDoesNotOverCorrectUnrelatedWords() {
    let result = SpeechCorrectionDictionary.pithDefault.apply(to: "Ask Manuel about the installed-app proof.")

    XCTAssertEqual(result.text, "Ask Manuel about the installed-app proof.")
    XCTAssertTrue(result.corrections.isEmpty)
  }

  func testPushToTalkControllerDelegatesTrailingSilenceDetection() async throws {
    let transcriber = FakeSilenceTranscriber()
    let controller = PushToTalkTurnController(transcriber: transcriber)

    try await controller.waitForTrailingSilence(5)
    let waitedSeconds = await transcriber.waitedSeconds

    XCTAssertEqual(waitedSeconds, 5)
  }

  @MainActor
  func testEmptyVoiceTranscriptRecordsRecoveryAndAllowsTypedFollowUp() async throws {
    let model = makeTestModel(
      turnController: FakeTurnController(finishBehavior: .emptyTranscript)
    )

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }
    model.submitDraft()
    try await waitForModel(model) { $0.micState == .idle && !$0.snapshot.transcript.isEmpty }

    XCTAssertTrue(model.canSubmitDraft)
    XCTAssertNil(model.errorMessage)
    XCTAssertEqual(
      model.snapshot.transcript.last?.assistantReply,
      "I didn’t catch usable speech, so I didn’t send a turn. The last question still stands; type the answer or press Listen again."
    )

    model.draftText = "It is still accurate. Move on."
    model.submitDraft()
    try await waitForModel(model) {
      $0.snapshot.transcript.last?.userUtterance == "It is still accurate. Move on."
    }

    XCTAssertEqual(model.snapshot.transcript.last?.assistantReply, "Handled: It is still accurate. Move on.")
  }

  @MainActor
  func testTypedSubmitWhileListeningCancelsVoiceAndSendsTypedTurn() async throws {
    let controller = FakeTurnController(finishBehavior: .success("Ignored voice"))
    let model = makeTestModel(turnController: controller)

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }
    model.draftText = "Typed instead"
    model.submitDraft()
    try await waitForModel(model) {
      $0.snapshot.transcript.last?.userUtterance == "Typed instead"
    }
    let cancelCount = await controller.cancelCount
    let finishCount = await controller.finishCount

    XCTAssertEqual(cancelCount, 1)
    XCTAssertEqual(finishCount, 0)
    XCTAssertEqual(model.snapshot.transcript.last?.assistantReply, "Handled: Typed instead")
  }

  @MainActor
  func testVoiceSubmitShowsThinkingAfterTranscriptWhileCoachRuns() async throws {
    let controller = FakeTurnController(finishBehavior: .success("I will buy them"))
    let brain = FakeLLMBrain { context in
      try await Task.sleep(for: .milliseconds(400))
      return SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Handled: \(context.utterance)",
        clarifyingQuestion: nil
      )
    }
    let model = makeTestModel(turnController: controller, brain: brain)

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }
    model.submitDraft()
    try await waitForModel(model, timeout: 1) { $0.micState == .thinking }
    try await waitForModel(model, timeout: 2) {
      $0.micState == .idle && $0.snapshot.transcript.last?.userUtterance == "I will buy them"
    }

    XCTAssertEqual(model.snapshot.transcript.last?.assistantReply, "Handled: I will buy them")
  }

  @MainActor
  func testVoiceCaptureRecordsSpeechCorrectionsInAuditEvent() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Handled: \(context.utterance)",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    let controller = FakeTurnController(
      finishBehavior: .successTurn(
        SpeechTurn(
          transcript: "Ask Manon about the quote",
          confidence: 0.86,
          corrections: [SpeechCorrection(original: "Manhal", replacement: "Manon")]
        )
      )
    )
    let model = ReviewCanvasModel(
      engine: engine,
      commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
      snapshot: session.snapshot,
      turnController: controller,
      autoListenEnabled: false
    )

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }
    model.submitDraft()
    try await waitForModel(model) {
      $0.snapshot.transcript.last?.userUtterance == "Ask Manon about the quote"
    }
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertTrue(loaded?.events.contains {
      $0.name == "voice.capture.finished" && $0.metadata["corrections"] == "Manhal->Manon"
    } == true)
  }

  @MainActor
  func testAutoListenConfirmsTrailingSilenceBeforeSubmitting() async throws {
    let controller = ConfirmingSilenceTurnController()
    let model = makeTestModel(turnController: controller)

    model.setAutoListenEnabled(true)
    try await waitForModel(model, timeout: 3) {
      $0.snapshot.transcript.last?.userUtterance == "Done"
    }
    model.setAutoListenEnabled(false)
    let waitedSeconds = await controller.waitedSeconds

    XCTAssertGreaterThanOrEqual(waitedSeconds.count, 2)
    XCTAssertEqual(waitedSeconds[0], 5, accuracy: 0.001)
    XCTAssertEqual(waitedSeconds[1], 1.25, accuracy: 0.001)
  }

  @MainActor
  func testVoiceToggleStartsLazyTurnControllerProvider() async throws {
    let controller = FakeTurnController(finishBehavior: .success("Done"))
    let model = makeTestModel(turnControllerProvider: { controller })

    XCTAssertTrue(model.canUseVoice)
    XCTAssertTrue(model.canToggleVoiceTurn)

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }
  }

  @MainActor
  func testEnablingAutoListenStartsListeningFromIdle() async throws {
    let controller = FakeTurnController(finishBehavior: .success("Done"))
    let model = makeTestModel(turnControllerProvider: { controller })

    model.setAutoListenEnabled(true)
    try await waitForModel(model) { $0.micState == .listening }
    try await waitForTurnControllerStart(controller)

    let startCount = await controller.startCount
    XCTAssertEqual(startCount, 1)
  }

  @MainActor
  func testStartSessionSeedsCoachBeforeSlowAutoListenStarts() async throws {
    let controller = SlowStartTurnController()
    let permissionProbe = PermissionProbe()
    let model = makeTestModel(
      turnControllerProvider: { controller },
      microphonePermissionStatusProvider: { .notDetermined },
      microphonePermissionRequester: { await permissionProbe.request() },
      autoListenEnabled: true
    )

    await model.startSessionIfNeeded()

    XCTAssertEqual(model.snapshot.transcript.count, 1)
    XCTAssertEqual(
      model.snapshot.transcript.last?.assistantReply,
      "Pith installed-app trust repair is next. Current action: \"Verify installed app gets the first coach reply\". Keep it, update it, complete it, or drop it?"
    )
    let requestCount = await permissionProbe.requestCount()
    XCTAssertEqual(requestCount, 0)
  }

  @MainActor
  func testVoiceToggleInterruptsSpeechAndStartsListening() async throws {
    let controller = FakeTurnController(finishBehavior: .success("Done"))
    let synthesizer = FakeSpeechSynthesizer()
    let model = makeTestModel(
      turnControllerProvider: { controller },
      speechSynthesizer: synthesizer
    )
    model.micState = .speaking

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }

    let cancelCount = await synthesizer.cancelCount
    XCTAssertEqual(cancelCount, 1)
  }

  @MainActor
  func testRealtimeVoiceToggleStartsRealtimeSession() async throws {
    let realtimeSession = FakeRealtimeReviewSession()
    let model = makeRealtimeTestModel(realtimeSession: realtimeSession)

    XCTAssertTrue(model.canUseVoice)
    XCTAssertTrue(model.canToggleVoiceTurn)

    model.toggleVoiceTurn()
    try await waitForModel(model) { $0.micState == .listening }
    try await waitForRealtimeStart(realtimeSession)

    let startCount = await realtimeSession.startListeningCount
    XCTAssertEqual(startCount, 1)
  }

  @MainActor
  func testRealtimeSnapshotEventUpdatesModelWithoutLocalSpeech() async throws {
    let realtimeSession = FakeRealtimeReviewSession()
    let model = makeRealtimeTestModel(realtimeSession: realtimeSession)
    let session = ReviewSession.previewStageA()

    await realtimeSession.emit(.snapshot(session.snapshot))
    try await waitForModel(model) { $0.snapshot.stage == session.snapshot.stage }

    await realtimeSession.emit(.state(.speaking))
    try await waitForModel(model) { $0.micState == .speaking }
    await realtimeSession.emit(.state(.listening))
    try await waitForModel(model) { $0.micState == .listening }
  }

  @MainActor
  func testRealtimeStartSessionWaitsForSpeechDoneBeforeAutoListening() async throws {
    let realtimeSession = FakeRealtimeReviewSession()
    let model = makeRealtimeTestModel(
      realtimeSession: realtimeSession,
      autoListenEnabled: true
    )

    await model.startSessionIfNeeded()

    XCTAssertEqual(model.micState, .speaking)
    let startCountBeforeSpeechDone = await realtimeSession.startListeningCount
    XCTAssertEqual(startCountBeforeSpeechDone, 0)
    let spokenTexts = await realtimeSession.textsSpoken()
    XCTAssertEqual(
      spokenTexts,
      [
        "Pith installed-app trust repair is next. Current action: \"Verify installed app gets the first coach reply\". Keep it, update it, complete it, or drop it?"
      ]
    )

    await realtimeSession.emit(.state(.idle))
    try await waitForRealtimeStart(realtimeSession, expectedCount: 1)

    XCTAssertEqual(model.micState, .listening)
  }

  @MainActor
  func testRealtimeManualStopDoesNotRestartAutoListen() async throws {
    let realtimeSession = FakeRealtimeReviewSession()
    let model = makeRealtimeTestModel(
      realtimeSession: realtimeSession,
      autoListenEnabled: true
    )

    model.toggleVoiceTurn()
    try await waitForRealtimeStart(realtimeSession, expectedCount: 1)

    model.toggleVoiceTurn()
    try await waitForRealtimeFinish(realtimeSession, expectedCount: 1)
    try await waitForModel(model) { $0.micState == .idle }
    try await Task.sleep(for: .milliseconds(100))

    let startCount = await realtimeSession.startListeningCount
    XCTAssertEqual(startCount, 1)
  }

  @MainActor
  func testRealtimeTypedSubmitWhileListeningWaitsForSpeechDoneBeforeAutoRestart() async throws {
    let realtimeSession = FakeRealtimeReviewSession()
    let model = makeRealtimeTestModel(
      realtimeSession: realtimeSession,
      autoListenEnabled: true
    )

    model.toggleVoiceTurn()
    try await waitForRealtimeStart(realtimeSession, expectedCount: 1)

    model.draftText = "Typed realtime answer"
    model.submitDraft()
    try await waitForRealtimeFinish(realtimeSession, expectedCount: 1)
    try await waitForModel(model) {
      $0.micState == .speaking
        && $0.snapshot.transcript.last?.userUtterance == "Typed realtime answer"
    }

    let startCountBeforeSpeechDone = await realtimeSession.startListeningCount
    XCTAssertEqual(startCountBeforeSpeechDone, 1)
    let spokenTexts = await realtimeSession.textsSpoken()
    XCTAssertEqual(spokenTexts.last, "Handled: Typed realtime answer")

    await realtimeSession.emit(.state(.idle))
    try await waitForRealtimeStart(realtimeSession, expectedCount: 2)
  }

  @MainActor
  func testMalformedCoachOutputRecordsRecoveryWithoutStickyError() async throws {
    let model = makeMalformedCoachOutputModel()

    model.draftText = "ive been struggling with this one -- any advice?"
    model.submitDraft()
    try await waitForModel(model) {
      $0.micState == .idle && $0.snapshot.transcript.last?.userUtterance == "ive been struggling with this one -- any advice?"
    }

    XCTAssertTrue(model.canSubmitDraft)
    XCTAssertNil(model.errorMessage)
    XCTAssertEqual(
      model.snapshot.transcript.last?.assistantReply,
      "I lost that coach response, but no changes were staged. Your words are kept in the draft box — send them again or rephrase."
    )
    XCTAssertEqual(model.draftText, "ive been struggling with this one -- any advice?")
  }

  @MainActor
  func testInboxOnlyStartSessionSeedsQuestionWithoutBrainCall() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Clarify hotel receipt")
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw ModelStartupTestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    let model = ReviewCanvasModel(
      engine: engine,
      commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
      snapshot: session.snapshot,
      reviewDataLoader: {
        (focusObjects: [.inboxItem(inboxTask)], availableTags: [], routingDestinations: [], githubRepositories: [])
      },
      autoListenEnabled: false
    )

    await model.startSessionIfNeeded()

    XCTAssertEqual(model.micState, .idle)
    XCTAssertNil(model.errorMessage)
    XCTAssertNil(model.snapshot.focus.project)
    XCTAssertEqual(model.snapshot.focus.tasks.first?.name, "Clarify hotel receipt")
    XCTAssertEqual(
      model.snapshot.transcript.last?.assistantReply,
      "1 item. Let's clear it. Clarify hotel receipt. Anything to do, or just reference?"
    )
    XCTAssertTrue(model.canSubmitDraft)
  }

  @MainActor
  func testRealReviewDataLoadFailureBlocksSessionSeed() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw ModelStartupTestError.unexpectedBrainCall
    }
    let backend = InProcessReviewBackend(
      session: session,
      brain: brain,
      store: store,
      commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
      profile: .hostedOpenRouter
    )
    let model = ReviewCanvasModel(
      backend: backend,
      snapshot: session.snapshot,
      reviewDataLoader: {
        throw ReviewDataLoadTestError.omniFocusUnavailable
      },
      autoListenEnabled: false
    )

    await model.startSessionIfNeeded()

    XCTAssertEqual(model.micState, .idle)
    XCTAssertEqual(model.dataSourceLabel, "Data blocked")
    XCTAssertTrue(model.snapshot.transcript.isEmpty)
    XCTAssertTrue(model.errorMessage?.contains("The real-review session did not start.") == true)
  }

  @MainActor
  func testProviderFailureRecordsSpecificRecoveryTurn() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let trace = ProviderCallTrace(
      providerID: "openrouter",
      modelID: "openai/gpt-5.5",
      lane: .editExtraction,
      requestPolicyID: "strict-medium-reasoning",
      outcome: .failure,
      statusCode: 404,
      errorClass: "routing404",
      responseExcerpt: "No endpoints found"
    )
    let brain = FakeLLMBrain { _ in
      throw ProviderCallTraceError(trace: trace, underlyingDescription: "No endpoints found")
    }
    let backend = InProcessReviewBackend(
      session: session,
      brain: brain,
      store: store,
      commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
      profile: .hostedOpenRouter
    )
    let model = ReviewCanvasModel(
      backend: backend,
      snapshot: session.snapshot,
      autoListenEnabled: false
    )

    let utterance = "I need to change this through the model."
    model.draftText = utterance
    model.submitDraft()
    try await waitForModel(model) {
      $0.micState == .idle && $0.snapshot.transcript.last?.userUtterance == utterance
    }

    XCTAssertEqual(
      model.snapshot.transcript.last?.assistantReply,
      "openrouter openai/gpt-5.5 failed during editExtraction with routing404 HTTP 404. No changes were staged. Your words are kept in the draft box — send again, or switch the runtime profile."
    )
    XCTAssertEqual(model.errorMessage, "openrouter openai/gpt-5.5 failed with routing404 HTTP 404.")
    XCTAssertEqual(model.draftText, utterance)
  }

  @MainActor
  func testCommitGateVoiceApprovalRunsVerifiedCommitAndSpeaksResult() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan computer use tasks")
    let staged = StagedOperation(
      ref: "S1",
      kind: .processInboxItem,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan computer use tasks",
      targetKind: .task,
      summary: "Make the list in Codex",
      needsConfirmation: false
    )
    let session = ReviewSession(
      stage: .stageCommitGate,
      subStep: .committing,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [staged]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw ModelStartupTestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    let applier = RecordingTestApplier()
    let synthesizer = FakeSpeechSynthesizer()
    let model = ReviewCanvasModel(
      engine: engine,
      commitCoordinator: CommitCoordinator(applier: applier),
      snapshot: session.snapshot,
      speechSynthesizer: synthesizer,
      autoListenEnabled: false
    )

    model.draftText = "Uh yeah, it looks good."
    model.submitDraft()

    try await waitForModel(model) {
      $0.micState == .idle && $0.snapshot.stage == .close
    }

    XCTAssertTrue(model.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(model.lastCommitSummary, "Committed 1 staged change.")
    XCTAssertEqual(model.latestCoachLine, "Committed 1 staged change.")
    let appliedRefs = await applier.appliedRefs()
    let spokenTexts = await synthesizer.spokenTexts()
    XCTAssertEqual(appliedRefs, ["S1"])
    XCTAssertEqual(spokenTexts, ["Committed 1 staged change."])
  }
}

private actor FakeSilenceTranscriber: SpeechTranscriber, TrailingSilenceDetecting {
  private(set) var waitedSeconds: TimeInterval?

  func start() async throws {}

  func stop() async throws -> SpeechTurn {
    SpeechTurn(transcript: "Done", confidence: 1)
  }

  func cancel() async {}

  func waitForTrailingSilence(_ seconds: TimeInterval) async throws {
    waitedSeconds = seconds
  }
}

private actor FakeTurnController: TurnController {
  enum FinishBehavior: Sendable {
    case emptyTranscript
    case success(String)
    case successTurn(SpeechTurn)
  }

  private let finishBehavior: FinishBehavior
  private(set) var cancelCount = 0
  private(set) var finishCount = 0
  private(set) var startCount = 0

  init(finishBehavior: FinishBehavior) {
    self.finishBehavior = finishBehavior
  }

  func start() async throws {
    startCount += 1
  }

  func finish() async throws -> SpeechTurn {
    finishCount += 1
    switch finishBehavior {
    case .emptyTranscript:
      throw LocalParakeetCppTranscriberError.emptyTranscript("parakeet.cpp 110M Q4_K")
    case .success(let transcript):
      return SpeechTurn(transcript: transcript, confidence: 0.86)
    case .successTurn(let turn):
      return turn
    }
  }

  func cancel() async {
    cancelCount += 1
  }
}

private actor ConfirmingSilenceTurnController: TrailingSilenceAwareTurnController {
  private(set) var waitedSeconds: [TimeInterval] = []
  private(set) var startCount = 0
  private(set) var finishCount = 0

  func start() async throws {
    startCount += 1
  }

  func finish() async throws -> SpeechTurn {
    finishCount += 1
    return SpeechTurn(transcript: "Done", confidence: 0.86)
  }

  func cancel() async {}

  func waitForTrailingSilence(_ seconds: TimeInterval) async throws {
    waitedSeconds.append(seconds)
  }
}

private actor SlowStartTurnController: TurnController {
  func start() async throws {
    try await Task.sleep(for: .seconds(5))
  }

  func finish() async throws -> SpeechTurn {
    SpeechTurn(transcript: "Done", confidence: 1)
  }

  func cancel() async {}
}

private actor PermissionProbe {
  private var requests = 0

  func request() async -> MicrophonePermissionStatus {
    requests += 1
    try? await Task.sleep(for: .seconds(5))
    return .denied
  }

  func requestCount() -> Int {
    requests
  }
}

private actor FakeSpeechSynthesizer: SpeechSynthesizing {
  private(set) var cancelCount = 0
  private var texts: [String] = []

  func speak(_ text: String) async throws {
    texts.append(text)
  }

  func cancel() async {
    cancelCount += 1
  }

  func spokenTexts() -> [String] {
    texts
  }
}

private actor FakeRealtimeReviewSession: RealtimeReviewSessionControlling {
  nonisolated let events: AsyncStream<RealtimeReviewSessionEvent>
  private let continuation: AsyncStream<RealtimeReviewSessionEvent>.Continuation
  private(set) var startListeningCount = 0
  private(set) var finishListeningCount = 0
  private(set) var interruptCount = 0
  private var spokenTexts: [String] = []

  init() {
    let pair = AsyncStream<RealtimeReviewSessionEvent>.makeStream()
    events = pair.stream
    continuation = pair.continuation
  }

  func connect() async throws {}

  func speak(_ text: String) async throws {
    spokenTexts.append(text)
    continuation.yield(.state(.speaking))
  }

  func startListening() async throws {
    startListeningCount += 1
    continuation.yield(.state(.listening))
  }

  func finishListening() async throws {
    finishListeningCount += 1
  }

  func interrupt() async {
    interruptCount += 1
    continuation.yield(.state(.idle))
  }

  func close() async {
    continuation.yield(.state(.idle))
  }

  func emit(_ event: RealtimeReviewSessionEvent) {
    continuation.yield(event)
  }

  func textsSpoken() -> [String] {
    spokenTexts
  }
}

@MainActor
private func makeTestModel(turnController: any TurnController) -> ReviewCanvasModel {
  let brain = FakeLLMBrain { context in
    SubmitTurnResult(
      operations: [],
      flowSignal: .stay,
      spokenReply: "Handled: \(context.utterance)",
      clarifyingQuestion: nil
    )
  }
  return makeTestModel(turnController: turnController, brain: brain)
}

@MainActor
private func makeTestModel(turnController: any TurnController, brain: any CoachBrain) -> ReviewCanvasModel {
  let session = ReviewSession.previewStageA()
  let store = InMemorySessionStore(session: session)
  let engine = ReviewEngine(session: session, brain: brain, store: store)
  return ReviewCanvasModel(
    engine: engine,
    commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
    snapshot: session.snapshot,
    turnController: turnController,
    autoListenEnabled: false
  )
}

@MainActor
private func makeTestModel(
  turnControllerProvider: @escaping () -> any TurnController,
  speechSynthesizer: (any SpeechSynthesizing)? = nil,
  microphonePermissionStatusProvider: @escaping @Sendable () -> MicrophonePermissionStatus = { .authorized },
  microphonePermissionRequester: @escaping @Sendable () async -> MicrophonePermissionStatus = { .authorized },
  autoListenEnabled: Bool = false
) -> ReviewCanvasModel {
  let session = ReviewSession.previewStageA()
  let store = InMemorySessionStore(session: session)
  let brain = FakeLLMBrain { context in
    SubmitTurnResult(
      operations: [],
      flowSignal: .stay,
      spokenReply: "Handled: \(context.utterance)",
      clarifyingQuestion: nil
    )
  }
  let engine = ReviewEngine(session: session, brain: brain, store: store)
  return ReviewCanvasModel(
    engine: engine,
    commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
    snapshot: session.snapshot,
    turnControllerProvider: turnControllerProvider,
    speechSynthesizer: speechSynthesizer,
    microphonePermissionStatusProvider: microphonePermissionStatusProvider,
    microphonePermissionRequester: microphonePermissionRequester,
    autoListenEnabled: autoListenEnabled
  )
}

@MainActor
private func makeRealtimeTestModel(
  realtimeSession: any RealtimeReviewSessionControlling,
  autoListenEnabled: Bool = false
) -> ReviewCanvasModel {
  let session = ReviewSession.previewStageA()
  let store = InMemorySessionStore(session: session)
  let engine = ReviewEngine(
    session: session,
    brain: FakeLLMBrain { context in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Handled: \(context.utterance)",
        clarifyingQuestion: nil
      )
    },
    store: store
  )
  return ReviewCanvasModel(
    engine: engine,
    commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
    snapshot: session.snapshot,
    realtimeSession: realtimeSession,
    microphonePermissionStatusProvider: { .authorized },
    microphonePermissionRequester: { .authorized },
    autoListenEnabled: autoListenEnabled
  )
}

@MainActor
private func makeMalformedCoachOutputModel() -> ReviewCanvasModel {
  let session = ReviewSession.previewStageA()
  let store = InMemorySessionStore(session: session)
  let brain = FakeLLMBrain { _ in
    throw SubmitTurnResultTextDecodingError.invalidSubmitTurnJSON
  }
  let engine = ReviewEngine(session: session, brain: brain, store: store)
  return ReviewCanvasModel(
    engine: engine,
    commitCoordinator: CommitCoordinator(applier: PreviewTestApplier()),
    snapshot: session.snapshot,
    turnController: nil,
    autoListenEnabled: false
  )
}

@MainActor
private func waitForModel(
  _ model: ReviewCanvasModel,
  timeout: TimeInterval = 2,
  predicate: @escaping @MainActor (ReviewCanvasModel) -> Bool
) async throws {
  let deadline = Date().addingTimeInterval(timeout)
  while Date() < deadline {
    if predicate(model) {
      return
    }
    try await Task.sleep(for: .milliseconds(25))
  }
  XCTFail("Timed out waiting for model state.")
}

private func waitForTurnControllerStart(
  _ controller: FakeTurnController,
  timeout: TimeInterval = 2
) async throws {
  let deadline = Date().addingTimeInterval(timeout)
  while Date() < deadline {
    let startCount = await controller.startCount
    if startCount > 0 {
      return
    }
    try await Task.sleep(for: .milliseconds(25))
  }
  XCTFail("Timed out waiting for voice controller start.")
}

private func waitForRealtimeStart(
  _ session: FakeRealtimeReviewSession,
  expectedCount: Int = 1,
  timeout: TimeInterval = 2
) async throws {
  let deadline = Date().addingTimeInterval(timeout)
  while Date() < deadline {
    let startCount = await session.startListeningCount
    if startCount >= expectedCount {
      return
    }
    try await Task.sleep(for: .milliseconds(25))
  }
  XCTFail("Timed out waiting for realtime session start.")
}

private func waitForRealtimeFinish(
  _ session: FakeRealtimeReviewSession,
  expectedCount: Int = 1,
  timeout: TimeInterval = 2
) async throws {
  let deadline = Date().addingTimeInterval(timeout)
  while Date() < deadline {
    let finishCount = await session.finishListeningCount
    if finishCount >= expectedCount {
      return
    }
    try await Task.sleep(for: .milliseconds(25))
  }
  XCTFail("Timed out waiting for realtime session finish.")
}

private struct PreviewTestApplier: OperationApplier {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    AppliedOperation(stagedRef: operation.ref, sink: "Test", externalID: operation.targetID, verified: true)
  }
}

private actor RecordingTestApplier: OperationApplier {
  private var refs: [String] = []

  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    refs.append(operation.ref)
    return AppliedOperation(stagedRef: operation.ref, sink: "Test", externalID: operation.targetID, verified: true)
  }

  func appliedRefs() -> [String] {
    refs
  }
}

private enum ModelStartupTestError: Error {
  case unexpectedBrainCall
}

private enum ReviewDataLoadTestError: LocalizedError {
  case omniFocusUnavailable

  var errorDescription: String? {
    "OmniFocus unavailable"
  }
}
