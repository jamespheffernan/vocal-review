import XCTest
import VocalReviewCore
@testable import VocalReviewIntegrations

final class ObsidianRouterTests: XCTestCase {
  func testKitchenLuxFolderRoutesToKitchenLuxScope() {
    let project = ProjectSnapshot(
      id: "p1",
      name: "Build transactional emails",
      folder: "KitchenLux",
      remainingTaskCount: 1
    )

    XCTAssertEqual(ObsidianRouter.somedayScope(for: project), .kitchenLux)
  }

  func testDefaultRoutesToGeneralScope() {
    let project = ProjectSnapshot(
      id: "p1",
      name: "Fix garden gate",
      folder: "Home",
      remainingTaskCount: 1
    )

    XCTAssertEqual(ObsidianRouter.somedayScope(for: project), .general)
  }
}

final class OmniFocusReviewQueueTests: XCTestCase {
  func testFutureNextReviewIsExcludedFromReviewQueue() {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let project = ProjectSnapshot(
      id: "p1",
      name: "Review your tactics guidebook with an eye on partnering with Josh Daly",
      status: .active,
      remainingTaskCount: 1,
      nextReview: now.addingTimeInterval(7 * 24 * 60 * 60)
    )

    XCTAssertFalse(OmniFocusAutomationClient.isDueForReview(project, now: now))
  }

  func testFractionalSecondFutureReviewDateParsesAndIsExcluded() throws {
    let parsedDate = try XCTUnwrap(
      OmniFocusAutomationClient.parseOmniFocusDate("2026-06-10T23:00:00.000Z")
    )
    let now = try XCTUnwrap(OmniFocusAutomationClient.parseOmniFocusDate("2026-06-04T14:00:00.000Z"))
    let project = ProjectSnapshot(
      id: "p1",
      name: "Review your tactics guidebook with an eye on partnering with Josh Daly",
      status: .active,
      remainingTaskCount: 1,
      nextReview: parsedDate
    )

    XCTAssertFalse(OmniFocusAutomationClient.isDueForReview(project, now: now))
  }

  func testPastNextReviewIsIncludedInReviewQueue() {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let project = ProjectSnapshot(
      id: "p1",
      name: "Due project",
      status: .active,
      remainingTaskCount: 1,
      nextReview: now.addingTimeInterval(-60)
    )

    XCTAssertTrue(OmniFocusAutomationClient.isDueForReview(project, now: now))
  }

  func testMissingNextReviewIsIncludedInReviewQueue() {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let project = ProjectSnapshot(
      id: "p1",
      name: "Unscheduled review project",
      status: .active,
      remainingTaskCount: 1,
      nextReview: nil
    )

    XCTAssertTrue(OmniFocusAutomationClient.isDueForReview(project, now: now))
  }
}
