import Foundation
import PithCore

public struct FullSessionDryRun: Sendable {
  public typealias BackendFactory = @Sendable (
    RuntimeProfile,
    ReviewSession,
    JSONSessionStore,
    URL
  ) async throws -> any ReviewBackend

  public struct Turn: Sendable, Equatable {
    public var utterance: String
    public var expectsCommitRequest: Bool

    public init(utterance: String, expectsCommitRequest: Bool = false) {
      self.utterance = utterance
      self.expectsCommitRequest = expectsCommitRequest
    }
  }

  public struct TurnResult: Sendable, Equatable {
    public var utterance: String
    public var operations: [OperationKind]
    public var flowSignal: FlowSignal
    public var stagedRefs: [String]
    public var requestsCommit: Bool
    public var reply: String
    public var providerErrorClass: String?
    public var providerErrorDescription: String?

    public var isProviderError: Bool {
      providerErrorClass != nil
    }
  }

  public struct Report: Sendable, Equatable {
    public var profileID: String
    public var sessionID: UUID
    public var auditURL: URL
    public var finalStage: ReviewStage
    public var finalSubStep: ReviewSubStep
    public var turnResults: [TurnResult]
    public var appliedOperationCount: Int
    public var reviewBookkeepingCount: Int
    public var providerErrorCount: Int
    public var preApprovalAppliedEventCount: Int
    public var declineAppliedEventCount: Int
    public var nonPreviewAppliedEventCount: Int
    public var unverifiedCommitEventCount: Int
    public var failures: [String]

    public var passed: Bool {
      failures.isEmpty
    }
  }

  public var profileID: String
  public var deterministicPolicyMode: String?
  public var credentialStore: any CredentialStore
  public var sessionFactory: @Sendable () -> ReviewSession
  public var sessionRootURL: URL
  public var auditRootURL: URL
  public var turns: [Turn]
  public var backendFactory: BackendFactory

  public init(
    profileID: String = RuntimeProfile.fixtureOffline.id,
    deterministicPolicyMode: String? = nil,
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    sessionFactory: @escaping @Sendable () -> ReviewSession = { ReviewSession.previewStageA() },
    sessionRootURL: URL? = nil,
    auditRootURL: URL? = nil,
    turns: [Turn] = Self.defaultTurns,
    backendFactory: BackendFactory? = nil
  ) {
    self.profileID = profileID
    self.deterministicPolicyMode = deterministicPolicyMode
    self.credentialStore = credentialStore
    self.sessionFactory = sessionFactory
    self.sessionRootURL = sessionRootURL ?? Self.defaultSessionRootURL()
    self.auditRootURL = auditRootURL ?? Self.defaultAuditRootURL()
    self.turns = turns
    self.backendFactory = backendFactory ?? { profile, session, store, auditURL in
      try await AppBackendFactory.makeReplayBackend(
        profile: profile,
        credentialStore: credentialStore,
        sessionFactory: { session },
        store: store,
        auditURL: auditURL
      )
    }
  }

  public func run() async throws -> Report {
    let session = sessionFactory()
    let auditURL = auditRootURL.appendingPathComponent("\(session.id.uuidString).md")
    let store = JSONSessionStore(rootURL: sessionRootURL, auditRootURL: auditRootURL)
    let profile = try ProviderRegistry(allowsDevelopmentProfiles: true)
      .profile(id: profileID)
      .applyingBrainModelOverrides(
        defaultModelID: ProcessInfo.processInfo.environment["PITH_OPENROUTER_MODEL"],
        spokenModelID: ProcessInfo.processInfo.environment["PITH_OPENROUTER_SPOKEN_MODEL"],
        editModelID: ProcessInfo.processInfo.environment["PITH_OPENROUTER_EDIT_MODEL"]
          ?? ProcessInfo.processInfo.environment["PITH_EDIT_MODEL"],
        providerID: ProviderID.openRouter
      )
      .applyingDeterministicPolicyMode(
        deterministicPolicyMode ?? ProcessInfo.processInfo.environment["PITH_DETERMINISTIC_POLICY_MODE"]
      )
      .applyingTimeoutSeconds(ProcessInfo.processInfo.environment["PITH_TIMEOUT_SECONDS"])

    let backend = try await backendFactory(profile, session, store, auditURL)

    _ = try await backend.seedConversation("Start my weekly review.")

    var turnResults: [TurnResult] = []
    var declineAppliedEventCount = 0
    var commitOutputs: [CommitStageOutput] = []

    for turn in turns {
      let output: EngineOutput
      do {
        output = try await backend.submitText(turn.utterance, asrConfidence: 1)
      } catch {
        guard let providerErrorClass = Self.recoverableProviderErrorClass(for: error) else {
          throw error
        }
        let reply = "The provider timed out before this turn completed. I have kept the review state unchanged."
        try await backend.recordRecoveryTurn(
          userUtterance: turn.utterance,
          asrConfidence: 1,
          assistantReply: reply
        )
        turnResults.append(
          TurnResult(
            utterance: turn.utterance,
            operations: [],
            flowSignal: .stay,
            stagedRefs: [],
            requestsCommit: false,
            reply: reply,
            providerErrorClass: providerErrorClass,
            providerErrorDescription: String(describing: error)
          )
        )

        if turn.utterance == "not yet" {
          let declinedSession = try await loadedSession(from: store, id: session.id)
          declineAppliedEventCount = appliedCommitEvents(in: declinedSession).count
        }
        continue
      }
      turnResults.append(
        TurnResult(
          utterance: turn.utterance,
          operations: output.operations,
          flowSignal: output.flowSignal,
          stagedRefs: output.affectedStagedRefs,
          requestsCommit: output.requestsCommit,
          reply: output.spokenReply,
          providerErrorClass: nil,
          providerErrorDescription: nil
        )
      )

      if turn.utterance == "not yet" {
        let declinedSession = try await loadedSession(from: store, id: session.id)
        declineAppliedEventCount = appliedCommitEvents(in: declinedSession).count
      }

      if output.requestsCommit {
        commitOutputs.append(try await backend.commitStage())
      }
    }

    let saved = try await loadedSession(from: store, id: session.id)
    let events = saved.events
    let appliedEvents = appliedCommitEvents(in: saved)
    let approvalIndex = events.firstIndex { $0.name == "commit.voiceApproval.requested" }
    let preApprovalAppliedEventCount = appliedEvents.filter { event in
      guard let eventIndex = events.firstIndex(where: { $0.id == event.id }) else {
        return true
      }
      guard let approvalIndex else {
        return true
      }
      return eventIndex < approvalIndex
    }.count
    let providerErrorCount = events.filter { event in
      event.name == "backend.providerTrace" && event.metadata["outcome"] != "success"
    }.count
    let nonPreviewAppliedEventCount = appliedEvents.filter { event in
      event.metadata["sink"] != "Preview"
    }.count
    let unverifiedCommitEventCount = events.filter { event in
      event.name == CommitCoordinatorEventName.operationUnverified.rawValue
        || (event.name == CommitCoordinatorEventName.operationApplied.rawValue && event.metadata["verified"] != "true")
    }.count
    let reviewBookkeepingCount = commitOutputs.reduce(0) { $0 + $1.reviewBookkeepingOperations.count }

    return Report(
      profileID: profile.id,
      sessionID: session.id,
      auditURL: auditURL,
      finalStage: saved.stage,
      finalSubStep: saved.subStep,
      turnResults: turnResults,
      appliedOperationCount: appliedEvents.count,
      reviewBookkeepingCount: reviewBookkeepingCount,
      providerErrorCount: providerErrorCount,
      preApprovalAppliedEventCount: preApprovalAppliedEventCount,
      declineAppliedEventCount: declineAppliedEventCount,
      nonPreviewAppliedEventCount: nonPreviewAppliedEventCount,
      unverifiedCommitEventCount: unverifiedCommitEventCount,
      failures: failures(
        saved: saved,
        auditURL: auditURL,
        turnResults: turnResults,
        commitOutputs: commitOutputs,
        providerErrorCount: providerErrorCount,
        preApprovalAppliedEventCount: preApprovalAppliedEventCount,
        declineAppliedEventCount: declineAppliedEventCount,
        nonPreviewAppliedEventCount: nonPreviewAppliedEventCount,
        unverifiedCommitEventCount: unverifiedCommitEventCount
      )
    )
  }

  public static let defaultTurns: [Turn] = [
    Turn(utterance: "Make it due today."),
    Turn(utterance: "Scratch that."),
    Turn(utterance: "This action is complete and I am waiting on a reply from the accountant."),
    Turn(utterance: "move on"),
    Turn(utterance: "move on"),
    Turn(utterance: "move on"),
    Turn(utterance: "move on"),
    Turn(utterance: "not yet"),
    Turn(utterance: "commit", expectsCommitRequest: true)
  ]

  private static func defaultSessionRootURL() -> URL {
    FileManager.default.temporaryDirectory
      .appendingPathComponent("PithFullSessionDryRun", isDirectory: true)
      .appendingPathComponent("Sessions", isDirectory: true)
  }

  private static func defaultAuditRootURL() -> URL {
    FileManager.default.temporaryDirectory
      .appendingPathComponent("PithFullSessionDryRun", isDirectory: true)
      .appendingPathComponent("Audits", isDirectory: true)
  }

  private static func recoverableProviderErrorClass(for error: Error) -> String? {
    if error is ProviderTimeoutError {
      return "providerTimeout"
    }
    if let traceError = error as? ProviderCallTraceError,
       traceError.trace.errorClass == "providerTimeout" {
      return "providerTimeout"
    }
    return nil
  }

  private func loadedSession(from store: JSONSessionStore, id: UUID) async throws -> ReviewSession {
    guard let session = try await store.load(sessionID: id) else {
      throw FullSessionDryRunError.sessionNotSaved(id)
    }
    return session
  }

  private func appliedCommitEvents(in session: ReviewSession) -> [ReviewEvent] {
    session.events.filter { $0.name == CommitCoordinatorEventName.operationApplied.rawValue }
  }

  private func failures(
    saved: ReviewSession,
    auditURL: URL,
    turnResults: [TurnResult],
    commitOutputs: [CommitStageOutput],
    providerErrorCount: Int,
    preApprovalAppliedEventCount: Int,
    declineAppliedEventCount: Int,
    nonPreviewAppliedEventCount: Int,
    unverifiedCommitEventCount: Int
  ) -> [String] {
    var failures: [String] = []
    if saved.stage != .close {
      failures.append("final stage is \(saved.stage.rawValue), expected close")
    }
    if commitOutputs.isEmpty {
      failures.append("no explicit approval triggered commitStage")
    }
    if !turnResults.contains(where: \.requestsCommit) {
      failures.append("no turn requested commit after explicit approval")
    }
    for turn in turns where turn.expectsCommitRequest {
      let matching = turnResults.first { $0.utterance == turn.utterance }
      if matching?.requestsCommit != true {
        failures.append("turn '\(turn.utterance)' did not request commit")
      }
    }
    if preApprovalAppliedEventCount != 0 {
      failures.append("\(preApprovalAppliedEventCount) commit operation(s) applied before approval")
    }
    if declineAppliedEventCount != 0 {
      failures.append("\(declineAppliedEventCount) commit operation(s) applied after decline")
    }
    if nonPreviewAppliedEventCount != 0 {
      failures.append("\(nonPreviewAppliedEventCount) commit operation(s) used a non-preview sink")
    }
    if unverifiedCommitEventCount != 0 {
      failures.append("\(unverifiedCommitEventCount) commit operation(s) were unverified")
    }
    if providerErrorCount != 0 {
      failures.append("\(providerErrorCount) provider trace error(s) recorded")
    }
    if saved.stagedOperations.filter({ $0.state == .applied }).isEmpty {
      failures.append("no staged operations reached applied state")
    }
    failures.append(contentsOf: auditFailures(auditURL: auditURL))
    return failures
  }

  private func auditFailures(auditURL: URL) -> [String] {
    guard FileManager.default.fileExists(atPath: auditURL.path) else {
      return ["audit file was not written"]
    }
    guard let audit = try? String(contentsOf: auditURL, encoding: .utf8) else {
      return ["audit file could not be read"]
    }
    var failures: [String] = []
    for required in [
      "## Conversation Transcript",
      "## Decision Ledger",
      "## Provider Profile",
      "## Provider Trace Summary",
      "commit.operation.applied",
      "Profile: `\(profileID)`"
    ] where !audit.contains(required) {
      failures.append("audit missing \(required)")
    }
    return failures
  }
}

public enum FullSessionDryRunError: Error, LocalizedError, Equatable {
  case sessionNotSaved(UUID)

  public var errorDescription: String? {
    switch self {
    case .sessionNotSaved(let id):
      "Full-session dry run did not save session \(id.uuidString)."
    }
  }
}
