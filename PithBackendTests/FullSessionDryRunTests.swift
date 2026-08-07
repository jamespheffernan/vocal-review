import XCTest
import PithBackend
import PithCore

final class FullSessionDryRunTests: XCTestCase {
  func testFullSessionDryRunReachesCommitGateAndWritesAuditWithoutExternalWrites() async throws {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("FullSessionDryRunTests-\(UUID().uuidString)", isDirectory: true)
    defer {
      try? FileManager.default.removeItem(at: root)
    }

    let report = try await FullSessionDryRun(
      profileID: RuntimeProfile.fixtureOffline.id,
      sessionRootURL: root.appendingPathComponent("Sessions", isDirectory: true),
      auditRootURL: root.appendingPathComponent("Audits", isDirectory: true)
    ).run()

    XCTAssertTrue(report.passed, report.failures.joined(separator: "\n"))
    XCTAssertEqual(report.finalStage, .close)
    XCTAssertGreaterThan(report.appliedOperationCount, 0)
    XCTAssertEqual(report.providerErrorCount, 0)
    XCTAssertEqual(report.preApprovalAppliedEventCount, 0)
    XCTAssertEqual(report.declineAppliedEventCount, 0)
    XCTAssertEqual(report.nonPreviewAppliedEventCount, 0)
    XCTAssertEqual(report.unverifiedCommitEventCount, 0)
    XCTAssertTrue(report.turnResults.contains { $0.requestsCommit })
    XCTAssertTrue(FileManager.default.fileExists(atPath: report.auditURL.path))

    let audit = try String(contentsOf: report.auditURL, encoding: .utf8)
    XCTAssertTrue(audit.contains("## Decision Ledger"))
    XCTAssertTrue(audit.contains("## Provider Profile"))
    XCTAssertTrue(audit.contains("## Provider Trace Summary"))
    XCTAssertTrue(audit.contains("commit.operation.applied"))
    XCTAssertTrue(audit.contains("Profile: `fixture-offline`"))
  }

  func testPendingConfirmationCanReachCommitGateWithoutCallingApplierBeforeCommitApproval() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let applier = RecordingCommitApplier()
    let backend = InProcessReviewBackend(
      session: session,
      brain: FixtureCoachBrain(),
      store: store,
      commitCoordinator: CommitCoordinator(applier: applier),
      profile: .fixtureOffline
    )

    _ = try await backend.seedConversation("Start my weekly review.")

    let pending = try await backend.submitText("Put this on the Someday Maybe list.", asrConfidence: 1)
    XCTAssertEqual(pending.operations, [.moveToSomeday])
    XCTAssertEqual(pending.flowSignal, .advance)
    XCTAssertEqual(pending.snapshot.subStep, .confirming)
    XCTAssertEqual(pending.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    let applyCountAfterPending = await applier.applyCount()
    XCTAssertEqual(applyCountAfterPending, 0)

    let confirmed = try await backend.submitText("yes", asrConfidence: 1)
    XCTAssertEqual(confirmed.operations, [.moveToSomeday])
    XCTAssertFalse(confirmed.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    let applyCountAfterConfirmation = await applier.applyCount()
    XCTAssertEqual(applyCountAfterConfirmation, 0)

    var latest = confirmed
    for _ in 0..<10 where latest.snapshot.stage != .stageCommitGate {
      latest = try await backend.submitText("move on", asrConfidence: 1)
      let applyCountAfterAdvance = await applier.applyCount()
      XCTAssertEqual(applyCountAfterAdvance, 0)
    }

    XCTAssertEqual(latest.snapshot.stage, .stageCommitGate)
    let applyCountAtCommitGate = await applier.applyCount()
    XCTAssertEqual(applyCountAtCommitGate, 0)

    let declined = try await backend.submitText("not yet", asrConfidence: 1)
    XCTAssertFalse(declined.requestsCommit)
    let applyCountAfterCommitDecline = await applier.applyCount()
    XCTAssertEqual(applyCountAfterCommitDecline, 0)

    let approved = try await backend.submitText("commit", asrConfidence: 1)
    XCTAssertTrue(approved.requestsCommit)
    let applyCountAfterCommitApprovalUtterance = await applier.applyCount()
    XCTAssertEqual(applyCountAfterCommitApprovalUtterance, 0)

    let commitOutput = try await backend.commitStage()
    let applyCountAfterCommit = await applier.applyCount()
    XCTAssertGreaterThan(applyCountAfterCommit, 0)
    XCTAssertTrue(commitOutput.appliedOperations.allSatisfy { $0.sink == "Preview" })

    let loadedSession = try await store.load(sessionID: session.id)
    let saved = try XCTUnwrap(loadedSession)
    let approvalIndex = try XCTUnwrap(
      saved.events.firstIndex { $0.name == "commit.voiceApproval.requested" }
    )
    let firstApplyIndex = try XCTUnwrap(
      saved.events.firstIndex { $0.name == CommitCoordinatorEventName.operationApplyStarted.rawValue }
    )
    XCTAssertGreaterThan(firstApplyIndex, approvalIndex)
    XCTAssertFalse(
      saved.events.prefix(through: approvalIndex).contains {
        $0.name == CommitCoordinatorEventName.operationApplied.rawValue
          || $0.name == CommitCoordinatorEventName.operationApplyStarted.rawValue
      }
    )
  }

  func testProviderTimeoutRecoveryRecordsTurnAndContinuesDryRun() async throws {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("FullSessionDryRunTests-\(UUID().uuidString)", isDirectory: true)
    defer {
      try? FileManager.default.removeItem(at: root)
    }
    let sessionRoot = root.appendingPathComponent("Sessions", isDirectory: true)
    let auditRoot = root.appendingPathComponent("Audits", isDirectory: true)
    let session = ReviewSession.previewStageA()
    let brain = TurnTwoProviderTimeoutBrain()
    let savedSessionStore = JSONSessionStore(rootURL: sessionRoot, auditRootURL: auditRoot)

    let report = try await FullSessionDryRun(
      profileID: RuntimeProfile.fixtureOffline.id,
      sessionFactory: { session },
      sessionRootURL: sessionRoot,
      auditRootURL: auditRoot,
      turns: [
        FullSessionDryRun.Turn(utterance: "Mark the first coach reply check done."),
        FullSessionDryRun.Turn(utterance: "No, scratch that."),
        FullSessionDryRun.Turn(utterance: "Put Pith installed-app trust repair on hold until spring.")
      ],
      backendFactory: { profile, session, store, auditURL in
        InProcessReviewBackend(
          session: session,
          brain: brain,
          store: store,
          commitCoordinator: CommitCoordinator(applier: RecordingCommitApplier()),
          profile: profile,
          auditURL: auditURL
        )
      }
    ).run()

    XCTAssertEqual(report.turnResults.count, 3)
    let submittedUtterances = await brain.submittedUtterances()
    XCTAssertEqual(submittedUtterances, [
      "Mark the first coach reply check done.",
      "No, scratch that.",
      "Put Pith installed-app trust repair on hold until spring."
    ])
    XCTAssertEqual(report.turnResults[1].providerErrorClass, "providerTimeout")
    XCTAssertTrue(report.turnResults[1].operations.isEmpty)
    XCTAssertEqual(report.providerErrorCount, 1)
    XCTAssertTrue(report.failures.contains("1 provider trace error(s) recorded"))

    let loaded = try await savedSessionStore.load(sessionID: session.id)
    let saved = try XCTUnwrap(loaded)
    XCTAssertTrue(saved.events.contains { event in
      event.name == "backend.providerTrace" && event.metadata["errorClass"] == "providerTimeout"
    })
    XCTAssertTrue(saved.events.contains { $0.name == "turn.recoveryRecorded" })
    XCTAssertEqual(
      saved.stagedOperations.filter { $0.state != .retracted }.map(\.kind),
      [OperationKind.markTaskDone, .setProjectStatus, .setDeferDate]
    )
    XCTAssertEqual(report.turnResults[2].operations, [OperationKind.setProjectStatus, .setDeferDate])
    XCTAssertEqual(Set(report.turnResults[2].stagedRefs), Set(["S2", "S3"]))
  }
}

private actor RecordingCommitApplier: OperationApplier {
  private var applied: [StagedOperation] = []

  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    applied.append(operation)
    return AppliedOperation(
      stagedRef: operation.ref,
      sink: "Preview",
      externalID: operation.targetID ?? "preview-\(operation.ref)",
      verified: true
    )
  }

  func applyCount() -> Int {
    applied.count
  }
}

private actor TurnTwoProviderTimeoutBrain: LLMBrain {
  private var utterances: [String] = []

  func submittedUtterances() -> [String] {
    utterances
  }

  func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    utterances.append(context.utterance)
    switch utterances.count {
    case 1:
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Marked the first coach reply check done.",
        clarifyingQuestion: nil
      )
    case 2:
      throw ProviderTimeoutError(seconds: 90)
    default:
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: context.focus.project?.ref,
            status: .onHold,
            confidence: 0.9
          ),
          OperationProposal(
            op: .setDeferDate,
            targetRef: context.focus.project?.ref,
            date: Date(timeIntervalSince1970: 1_802_563_200),
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Put the project on hold until spring.",
        clarifyingQuestion: nil
      )
    }
  }
}
