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
