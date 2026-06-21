import Foundation
import VocalReviewCore
import VocalReviewIntegrations

public struct RealDataDryRun: Sendable {
  public struct TurnResult: Sendable, Equatable {
    public var utterance: String
    public var operations: [OperationKind]
    public var flowSignal: FlowSignal
    public var stagedRefs: [String]
    public var requestsCommit: Bool
    public var focusIndex: Int
    public var focusTotal: Int
    public var reply: String
  }

  public struct Report: Sendable, Equatable {
    public var profileID: String
    public var sessionID: UUID
    public var auditURL: URL?
    public var focusObjectCount: Int
    public var projectCount: Int
    public var inboxItemCount: Int
    public var availableTagCount: Int
    public var routingDestinationCount: Int
    public var githubRepositoryCount: Int
    public var finalStage: ReviewStage
    public var finalSubStep: ReviewSubStep
    public var turnResults: [TurnResult]
    public var stagedReviewMarkCount: Int
    public var activeStagedOperationCount: Int
    public var providerErrorCount: Int
    public var commitStartedCount: Int
    public var commitAppliedEventCount: Int
    public var failures: [String]

    public var passed: Bool {
      failures.isEmpty
    }
  }

  public var profileID: String
  public var maxTurns: Int
  public var declineAtGate: Bool
  public var dataLoadTimeoutSeconds: TimeInterval
  public var progress: (@Sendable (String) -> Void)?

  public init(
    profileID: String = RuntimeProfile.hostedOpenRouter.id,
    maxTurns: Int = 200,
    declineAtGate: Bool = true,
    dataLoadTimeoutSeconds: TimeInterval = 90,
    progress: (@Sendable (String) -> Void)? = nil
  ) {
    self.profileID = profileID
    self.maxTurns = max(1, maxTurns)
    self.declineAtGate = declineAtGate
    self.dataLoadTimeoutSeconds = max(1, dataLoadTimeoutSeconds)
    self.progress = progress
  }

  public func run() async throws -> Report {
    reportProgress("runtime.started")
    let omniFocusClient = OmniFocusAutomationClient(
      runner: AppleEventOmniRunner(
        executionMode: .subprocess,
        timeoutSeconds: dataLoadTimeoutSeconds
      )
    )
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: profileID,
      useLocalVoice: false,
      allowsDevelopmentProfiles: true,
      omniFocusClient: omniFocusClient,
      reviewDataProgressHandler: progress
    )
    reportProgress("runtime.finished profile=\(runtime.profile.id)")
    guard let reviewDataLoader = runtime.reviewDataLoader else {
      throw RealDataDryRunError.reviewDataLoaderUnavailable
    }

    reportProgress("reviewData.started timeoutSeconds=\(Int(dataLoadTimeoutSeconds))")
    let reviewData = try await withTimeout(
      seconds: dataLoadTimeoutSeconds,
      label: "review data load"
    ) {
      try await reviewDataLoader()
    }
    reportProgress("reviewData.finished")
    let focusObjectCount = reviewData.focusObjects.count
    let projectCount = reviewData.focusObjects.filter { $0.kind == .project }.count
    let inboxItemCount = reviewData.focusObjects.filter { $0.kind == .inboxItem }.count
    guard focusObjectCount > 0 else {
      throw RealDataDryRunError.emptyReviewData
    }

    reportProgress("replaceReviewData.started")
    var snapshot = try await runtime.backend.replaceReviewData(
      focusObjects: reviewData.focusObjects,
      availableTags: reviewData.availableTags,
      routingDestinations: reviewData.routingDestinations,
      githubRepositories: reviewData.githubRepositories
    )
    reportProgress("replaceReviewData.finished")
    reportProgress("seed.started")
    let seed = try await runtime.backend.seedConversation("Start my weekly review.")
    snapshot = seed.snapshot
    reportProgress("seed.finished")

    var turnResults: [TurnResult] = []
    while snapshot.stage != .stageCommitGate && snapshot.stage != .close && turnResults.count < maxTurns {
      reportProgress("turn.started index=\(turnResults.count + 1) utterance=move on")
      let output = try await runtime.backend.submitText("move on", asrConfidence: 1)
      snapshot = output.snapshot
      turnResults.append(
        TurnResult(
          utterance: "move on",
          operations: output.operations,
          flowSignal: output.flowSignal,
          stagedRefs: output.affectedStagedRefs,
          requestsCommit: output.requestsCommit,
          focusIndex: snapshot.progress.index,
          focusTotal: snapshot.progress.total,
          reply: output.spokenReply
        )
      )
      reportProgress("turn.finished index=\(turnResults.count) stage=\(snapshot.stage.rawValue) progress=\(snapshot.progress.index)/\(snapshot.progress.total)")
    }

    if snapshot.stage == .stageCommitGate && declineAtGate {
      reportProgress("commitGateDecline.started")
      let decline = try await runtime.backend.submitText("not yet", asrConfidence: 1)
      snapshot = decline.snapshot
      turnResults.append(
        TurnResult(
          utterance: "not yet",
          operations: decline.operations,
          flowSignal: decline.flowSignal,
          stagedRefs: decline.affectedStagedRefs,
          requestsCommit: decline.requestsCommit,
          focusIndex: snapshot.progress.index,
          focusTotal: snapshot.progress.total,
          reply: decline.spokenReply
        )
      )
      reportProgress("commitGateDecline.finished")
    }

    reportProgress("sessionReload.started")
    let saved = try await loadedSession(id: runtime.backend.sessionID)
    reportProgress("sessionReload.finished")
    let events = saved.events
    let providerErrorCount = events.filter { event in
      event.name == "backend.providerTrace" && event.metadata["outcome"] != "success"
    }.count
    let commitStartedCount = events.filter { $0.name == "commit.started" }.count
    let commitAppliedEventCount = events.filter {
      $0.name == CommitCoordinatorEventName.operationApplied.rawValue
    }.count
    let stagedReviewMarkCount = saved.stagedOperations.filter {
      $0.kind == .markProjectReviewed && $0.state == .staged
    }.count
    let activeStagedOperationCount = saved.stagedOperations.filter(\.isActive).count

    return Report(
      profileID: runtime.profile.id,
      sessionID: runtime.backend.sessionID,
      auditURL: runtime.auditURL,
      focusObjectCount: focusObjectCount,
      projectCount: projectCount,
      inboxItemCount: inboxItemCount,
      availableTagCount: reviewData.availableTags.count,
      routingDestinationCount: reviewData.routingDestinations.count,
      githubRepositoryCount: reviewData.githubRepositories.count,
      finalStage: saved.stage,
      finalSubStep: saved.subStep,
      turnResults: turnResults,
      stagedReviewMarkCount: stagedReviewMarkCount,
      activeStagedOperationCount: activeStagedOperationCount,
      providerErrorCount: providerErrorCount,
      commitStartedCount: commitStartedCount,
      commitAppliedEventCount: commitAppliedEventCount,
      failures: failures(
        saved: saved,
        runtime: runtime,
        focusObjectCount: focusObjectCount,
        projectCount: projectCount,
        turnResults: turnResults,
        stagedReviewMarkCount: stagedReviewMarkCount,
        providerErrorCount: providerErrorCount,
        commitStartedCount: commitStartedCount,
        commitAppliedEventCount: commitAppliedEventCount
      )
    )
  }

  private func reportProgress(_ message: String) {
    progress?(message)
  }

  private func withTimeout<T: Sendable>(
    seconds: TimeInterval,
    label: String,
    operation: @escaping @Sendable () async throws -> T
  ) async throws -> T {
    let box = TimeoutResultBox<T>()
    let task = Task.detached {
      do {
        let value = try await operation()
        await box.store(.success(value))
      } catch {
        await box.store(.failure(error))
      }
    }
    let deadline = Date().addingTimeInterval(seconds)
    while true {
      if let result = await box.result() {
        task.cancel()
        return try result.get()
      }
      if Date() >= deadline {
        task.cancel()
        throw RealDataDryRunError.timedOut(label, seconds)
      }
      try await Task.sleep(nanoseconds: 200_000_000)
    }
  }

  private func loadedSession(id: UUID) async throws -> ReviewSession {
    let store = JSONSessionStore(rootURL: JSONSessionStore.defaultRootURL)
    guard let session = try await store.load(sessionID: id) else {
      throw RealDataDryRunError.sessionNotSaved(id)
    }
    return session
  }

  private func failures(
    saved: ReviewSession,
    runtime: AppBackendRuntime,
    focusObjectCount: Int,
    projectCount: Int,
    turnResults: [TurnResult],
    stagedReviewMarkCount: Int,
    providerErrorCount: Int,
    commitStartedCount: Int,
    commitAppliedEventCount: Int
  ) -> [String] {
    var failures: [String] = []
    if focusObjectCount == 0 {
      failures.append("real review data was empty")
    }
    if saved.stage != .stageCommitGate {
      failures.append("final stage is \(saved.stage.rawValue), expected stageCommitGate")
    }
    if declineAtGate, saved.subStep != .awaitingDecision {
      failures.append("final sub-step is \(saved.subStep.rawValue), expected awaitingDecision after decline")
    }
    if turnResults.count > maxTurns {
      failures.append("turn count exceeded maxTurns")
    }
    if turnResults.filter({ $0.utterance == "move on" }).count < focusObjectCount {
      failures.append("did not advance through every loaded focus object")
    }
    if stagedReviewMarkCount != projectCount {
      failures.append("staged \(stagedReviewMarkCount) review marks for \(projectCount) projects")
    }
    if providerErrorCount != 0 {
      failures.append("\(providerErrorCount) provider trace error(s) recorded")
    }
    if commitStartedCount != 0 {
      failures.append("\(commitStartedCount) commit attempt(s) started")
    }
    if commitAppliedEventCount != 0 {
      failures.append("\(commitAppliedEventCount) commit operation(s) applied before explicit commit")
    }
    failures.append(contentsOf: auditFailures(runtime: runtime))
    return failures
  }

  private func auditFailures(runtime: AppBackendRuntime) -> [String] {
    guard let auditURL = runtime.auditURL else {
      return ["audit URL is missing"]
    }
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
      "reviewData.replaced",
      "commit.voiceApproval.declined",
      "Profile: `\(runtime.profile.id)`"
    ] where !audit.contains(required) {
      failures.append("audit missing \(required)")
    }
    if audit.contains("commit.operation.applied") {
      failures.append("audit contains commit.operation.applied before explicit commit")
    }
    return failures
  }
}

public enum RealDataDryRunError: Error, LocalizedError, Equatable {
  case reviewDataLoaderUnavailable
  case emptyReviewData
  case sessionNotSaved(UUID)
  case timedOut(String, TimeInterval)

  public var errorDescription: String? {
    switch self {
    case .reviewDataLoaderUnavailable:
      "Real-data dry run could not access the app review-data loader."
    case .emptyReviewData:
      "Real-data dry run loaded no OmniFocus review items."
    case .sessionNotSaved(let id):
      "Real-data dry run did not save session \(id.uuidString)."
    case .timedOut(let label, let seconds):
      "Real-data dry run timed out during \(label) after \(Int(seconds)) seconds."
    }
  }
}

private actor TimeoutResultBox<T: Sendable> {
  private var storedResult: Result<T, Error>?

  func store(_ result: Result<T, Error>) {
    guard storedResult == nil else { return }
    storedResult = result
  }

  func result() -> Result<T, Error>? {
    storedResult
  }
}
