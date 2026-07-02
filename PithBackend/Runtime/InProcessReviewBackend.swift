import Foundation
import PithCore

public actor InProcessReviewBackend: ReviewBackend {
  public nonisolated let profile: RuntimeProfile
  public nonisolated let sessionID: UUID
  public nonisolated let auditURL: URL?

  private let engine: ReviewEngine
  private let traceRecorder: ProviderTraceRecorder
  private var commitCoordinator: CommitCoordinator
  private var didRecordProfileSelection = false

  public init(
    session: ReviewSession,
    brain: any CoachBrain,
    store: any SessionStore,
    commitCoordinator: CommitCoordinator,
    profile: RuntimeProfile = .fixtureOffline,
    auditURL: URL? = nil
  ) {
    let traceRecorder = ProviderTraceRecorder()
    self.profile = profile
    self.sessionID = session.id
    self.auditURL = auditURL
    self.traceRecorder = traceRecorder
    self.engine = ReviewEngine(
      session: session,
      brain: Self.tracedBrain(brain, profile: profile, recorder: traceRecorder),
      store: store,
      deterministicPolicyMode: profile.deterministicPolicyMode
    )
    self.commitCoordinator = commitCoordinator
  }

  public init(
    engine: ReviewEngine,
    commitCoordinator: CommitCoordinator,
    sessionID: UUID,
    profile: RuntimeProfile = .fixtureOffline,
    auditURL: URL? = nil
  ) {
    self.profile = profile
    self.sessionID = sessionID
    self.auditURL = auditURL
    self.engine = engine
    self.commitCoordinator = commitCoordinator
    traceRecorder = ProviderTraceRecorder()
  }

  public func recordEvent(_ name: String, metadata: [String: String] = [:]) async throws -> ReviewSnapshot {
    try await engine.recordEvent(name, metadata: metadata)
  }

  public func seedConversation(_ seedUtterance: String) async throws -> EngineOutput {
    try await recordProfileSelectionIfNeeded()
    do {
      let output = try await engine.seedConversation(seedUtterance)
      try await persistProviderTraces(
        defaultTrace: ProviderTrace(
          profileID: profile.id,
          providerID: profile.spokenBrain.providerID,
          component: .submitTurn,
          modelID: profile.spokenBrain.modelID,
          promptVersion: profile.promptVersion,
          schemaVersion: profile.schemaVersion,
          latencyMilliseconds: 0,
          outcome: .success,
          outputCharacters: output.spokenReply.count
        )
      )
      return output
    } catch {
      try await persistProviderTraces()
      throw error
    }
  }

  public func submitText(_ utterance: String, asrConfidence: Double) async throws -> EngineOutput {
    try await recordProfileSelectionIfNeeded()
    do {
      let output = try await engine.submitText(utterance, asrConfidence: asrConfidence)
      try await persistProviderTraces()
      return output
    } catch {
      try await persistProviderTraces()
      throw error
    }
  }

  public func replaceReviewData(
    focusObjects: [FocusObject],
    availableTags: [OmniFocusTagSnapshot],
    routingDestinations: [RoutingDestinationSnapshot] = [],
    githubRepositories: [GitHubRepositorySnapshot] = []
  ) async throws -> ReviewSnapshot {
    try await engine.replaceReviewData(
      focusObjects: focusObjects,
      availableTags: availableTags,
      routingDestinations: routingDestinations,
      githubRepositories: githubRepositories
    )
  }

  public func recordRecoveryTurn(
    userUtterance: String,
    asrConfidence: Double,
    assistantReply: String
  ) async throws -> ReviewSnapshot {
    try await engine.recordRecoveryTurn(
      userUtterance: userUtterance,
      asrConfidence: asrConfidence,
      assistantReply: assistantReply
    )
  }

  public func retract(_ stagedRef: String) async throws -> ReviewSnapshot {
    try await engine.retract(stagedRef)
  }

  public func editStagedOperation(_ stagedRef: String, _ edit: StagedOperationEdit) async throws -> ReviewSnapshot {
    try await engine.editStagedOperation(stagedRef, edit)
  }

  public func commitStage() async throws -> CommitStageOutput {
    try await engine.commitStage(using: commitCoordinator)
  }

  private func recordProfileSelectionIfNeeded() async throws {
    guard !didRecordProfileSelection else { return }
    didRecordProfileSelection = true
    _ = try await engine.recordEvent(
      "backend.profile.selected",
      metadata: [
        "profileID": profile.id,
        "displayName": profile.displayName,
        "developmentOnly": String(profile.developmentOnly),
        "spokenProviderID": profile.spokenBrain.providerID,
        "spokenModelID": profile.spokenBrain.modelID ?? "",
        "editProviderID": profile.editBrain.providerID,
        "editModelID": profile.editBrain.modelID ?? "",
        "transcriptionProviderID": profile.voice.transcriptionProviderID ?? "",
        "synthesisProviderID": profile.voice.synthesisProviderID ?? "",
        "turnModeID": profile.voice.turnModeID ?? "",
        "promptVersion": profile.promptVersion,
        "schemaVersion": profile.schemaVersion,
        "timeoutSeconds": String(format: "%.1f", profile.timeoutSeconds),
        "fallbackPolicy": profile.fallbackPolicy.rawValue,
        "deterministicPolicyMode": profile.deterministicPolicyMode.rawValue
      ]
    )
  }

  private func persistProviderTraces(defaultTrace: ProviderTrace? = nil) async throws {
    var traces = await traceRecorder.drain()
    if traces.isEmpty, let defaultTrace {
      traces = [defaultTrace]
    }
    for trace in traces {
      _ = try await engine.recordEvent("backend.providerTrace", metadata: trace.eventMetadata)
    }
  }

  private static func tracedBrain(
    _ brain: any CoachBrain,
    profile: RuntimeProfile,
    recorder: ProviderTraceRecorder
  ) -> any CoachBrain {
    if let llmBrain = brain as? any LLMBrain {
      return TracingLLMBrain(
        base: llmBrain,
        profile: profile,
        recorder: recorder
      )
    }
    return TracingCoachBrain(
      base: brain,
      profile: profile,
      recorder: recorder
    )
  }
}

private struct TracingLLMBrain: LLMBrain {
  let base: any LLMBrain
  let profile: RuntimeProfile
  let recorder: ProviderTraceRecorder

  func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    let start = Date()
    do {
      let result = try await withProviderTimeout(seconds: profile.timeoutSeconds) {
        try await base.submitTurn(context)
      }
      if result.providerCallTraces.isEmpty {
        await record(
          component: .submitTurn,
          start: start,
          outcome: .success,
          outputCharacters: result.spokenReply.count,
          error: nil
        )
      } else {
        await record(result.providerCallTraces)
      }
      return result
    } catch {
      if await recordTraceErrorIfPresent(error) == false {
        await record(
          component: .submitTurn,
          start: start,
          outcome: .failure,
          outputCharacters: nil,
          error: error
        )
      }
      throw error
    }
  }

  private func record(_ traces: [ProviderCallTrace]) async {
    for trace in traces {
      await recorder.record(
        ProviderTrace(
          providerCallTrace: trace,
          profile: profile,
          fallbackComponent: .submitTurn
        )
      )
    }
  }

  private func recordTraceErrorIfPresent(_ error: Error) async -> Bool {
    guard let traceError = error as? ProviderCallTraceError else {
      return false
    }
    for priorTrace in traceError.priorTraces {
      await recorder.record(
        ProviderTrace(
          providerCallTrace: priorTrace,
          profile: profile,
          fallbackComponent: .submitTurn
        )
      )
    }
    await recorder.record(
      ProviderTrace(
        providerCallTrace: traceError.trace,
        profile: profile,
        fallbackComponent: .submitTurn,
        errorDescription: traceError.underlyingDescription
      )
    )
    return true
  }

  private func record(
    component: ProviderTraceComponent,
    start: Date,
    outcome: ProviderTraceOutcome,
    outputCharacters: Int?,
    error: Error?
  ) async {
    await recorder.record(
      ProviderTrace(
        profileID: profile.id,
        providerID: profile.spokenBrain.providerID,
        component: component,
        modelID: profile.spokenBrain.modelID,
        promptVersion: profile.promptVersion,
        schemaVersion: profile.schemaVersion,
        errorClass: providerErrorClass(for: error),
        latencyMilliseconds: Date().timeIntervalSince(start) * 1000,
        outcome: outcome,
        outputCharacters: outputCharacters,
        errorDescription: error.map { String(describing: $0) }
      )
    )
  }
}

private struct TracingCoachBrain: CoachBrain {
  let base: any CoachBrain
  let profile: RuntimeProfile
  let recorder: ProviderTraceRecorder

  func makeSpokenTurn(_ context: TurnContextEnvelope) async throws -> SpokenCoachTurn {
    let start = Date()
    do {
      let turn = try await withProviderTimeout(seconds: profile.timeoutSeconds) {
        try await base.makeSpokenTurn(context)
      }
      if turn.providerCallTraces.isEmpty {
        await record(
          component: .spokenTurn,
          componentProfile: profile.spokenBrain,
          start: start,
          outcome: .success,
          outputCharacters: turn.spokenReply.count,
          error: nil
        )
      } else {
        await record(turn.providerCallTraces, fallbackComponent: .spokenTurn)
      }
      return turn
    } catch {
      if await recordTraceErrorIfPresent(error, fallbackComponent: .spokenTurn) == false {
        await record(
          component: .spokenTurn,
          componentProfile: profile.spokenBrain,
          start: start,
          outcome: .failure,
          outputCharacters: nil,
          error: error
        )
      }
      throw error
    }
  }

  func extractEdits(_ context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) async throws -> EditExtractionResult {
    let start = Date()
    do {
      let edits = try await withProviderTimeout(seconds: profile.timeoutSeconds) {
        try await base.extractEdits(context, spokenTurn: spokenTurn)
      }
      if edits.providerCallTraces.isEmpty {
        await record(
          component: .editExtraction,
          componentProfile: profile.editBrain,
          start: start,
          outcome: .success,
          outputCharacters: edits.operations.count,
          error: nil
        )
      } else {
        await record(edits.providerCallTraces, fallbackComponent: .editExtraction)
      }
      return edits
    } catch {
      if await recordTraceErrorIfPresent(error, fallbackComponent: .editExtraction) == false {
        await record(
          component: .editExtraction,
          componentProfile: profile.editBrain,
          start: start,
          outcome: .failure,
          outputCharacters: nil,
          error: error
        )
      }
      throw error
    }
  }

  private func record(_ traces: [ProviderCallTrace], fallbackComponent: ProviderTraceComponent) async {
    for trace in traces {
      await recorder.record(
        ProviderTrace(
          providerCallTrace: trace,
          profile: profile,
          fallbackComponent: fallbackComponent
        )
      )
    }
  }

  private func recordTraceErrorIfPresent(_ error: Error, fallbackComponent: ProviderTraceComponent) async -> Bool {
    guard let traceError = error as? ProviderCallTraceError else {
      return false
    }
    await recorder.record(
      ProviderTrace(
        providerCallTrace: traceError.trace,
        profile: profile,
        fallbackComponent: fallbackComponent,
        errorDescription: traceError.underlyingDescription
      )
    )
    return true
  }

  private func record(
    component: ProviderTraceComponent,
    componentProfile: BrainRuntimeComponent,
    start: Date,
    outcome: ProviderTraceOutcome,
    outputCharacters: Int?,
    error: Error?
  ) async {
    await recorder.record(
      ProviderTrace(
        profileID: profile.id,
        providerID: componentProfile.providerID,
        component: component,
        modelID: componentProfile.modelID,
        promptVersion: profile.promptVersion,
        schemaVersion: profile.schemaVersion,
        errorClass: providerErrorClass(for: error),
        latencyMilliseconds: Date().timeIntervalSince(start) * 1000,
        outcome: outcome,
        outputCharacters: outputCharacters,
        errorDescription: error.map { String(describing: $0) }
      )
    )
  }
}

private func withProviderTimeout<T: Sendable>(
  seconds: Double,
  operation: @escaping @Sendable () async throws -> T
) async throws -> T {
  guard seconds > 0 else {
    return try await operation()
  }

  let timeoutNanoseconds = UInt64((seconds * 1_000_000_000).rounded(.up))
  return try await withThrowingTaskGroup(of: T.self) { group in
    group.addTask {
      try await operation()
    }
    group.addTask {
      try await Task.sleep(nanoseconds: timeoutNanoseconds)
      throw ProviderTimeoutError(seconds: seconds)
    }

    guard let result = try await group.next() else {
      throw ProviderTimeoutError(seconds: seconds)
    }
    group.cancelAll()
    return result
  }
}

private extension ProviderTrace {
  init(
    providerCallTrace trace: ProviderCallTrace,
    profile: RuntimeProfile,
    fallbackComponent: ProviderTraceComponent,
    errorDescription: String? = nil
  ) {
    self.init(
      profileID: profile.id,
      providerID: trace.providerID,
      component: ProviderTraceComponent(lane: trace.lane) ?? fallbackComponent,
      modelID: trace.modelID,
      promptVersion: profile.promptVersion,
      schemaVersion: profile.schemaVersion,
      requestPolicyID: trace.requestPolicyID,
      statusCode: trace.statusCode,
      errorClass: trace.errorClass,
      latencyMilliseconds: trace.latencyMilliseconds ?? 0,
      outcome: ProviderTraceOutcome(callOutcome: trace.outcome),
      outputCharacters: trace.outputCharacters,
      responseExcerpt: trace.responseExcerpt,
      errorDescription: errorDescription
    )
  }
}

private extension ProviderTraceComponent {
  init?(lane: ProviderCallLane) {
    switch lane {
    case .submitTurn:
      self = .submitTurn
    case .spokenTurn:
      self = .spokenTurn
    case .editExtraction:
      self = .editExtraction
    case .unknown:
      return nil
    }
  }
}

private extension ProviderTraceOutcome {
  init(callOutcome: ProviderCallOutcome) {
    switch callOutcome {
    case .success:
      self = .success
    case .failure:
      self = .failure
    }
  }
}

private func providerErrorClass(for error: Error?) -> String? {
  guard let error else {
    return nil
  }
  if error is ProviderTimeoutError {
    return "providerTimeout"
  }
  if let traceError = error as? ProviderCallTraceError {
    return traceError.trace.errorClass
  }
  return nil
}

public struct ProviderTimeoutError: Error, Equatable, CustomStringConvertible, Sendable {
  public var seconds: Double

  public init(seconds: Double) {
    self.seconds = seconds
  }

  public var description: String {
    "providerTimeout(seconds: \(seconds))"
  }
}
