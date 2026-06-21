import XCTest
import VocalReviewBackend
import VocalReviewCore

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
}
