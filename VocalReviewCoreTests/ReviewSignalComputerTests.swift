import XCTest
@testable import VocalReviewCore

final class ReviewSignalComputerTests: XCTestCase {
  func testContextCarriesReviewDateDayAndSignalLines() throws {
    let date = Date(timeIntervalSince1970: 1_781_289_600)
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReviewSession.previewStageA().snapshot.focus,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "Search logs for first coach reply",
      asrConfidence: 1,
      reviewDate: date,
      reviewDay: "Saturday",
      signals: [ReviewSignal(kind: .sharedContext, text: "2 projects have Phone actions.")]
    )

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(
      TurnContextEnvelope.self,
      from: encoder.encode(context)
    )

    XCTAssertEqual(decoded.reviewDate, date)
    XCTAssertEqual(decoded.reviewDay, "Saturday")
    XCTAssertEqual(decoded.signalLines, ["SIGNAL: 2 projects have Phone actions."])
  }

  func testSignalComputerFindsSharedContextAndAggregateShape() {
    let session = ReviewSession.previewStageA()

    let signals = ReviewSignalComputer.signals(for: session)

    XCTAssertTrue(signals.contains { $0.kind == .aggregate && $0.text.contains("active") })
    XCTAssertTrue(signals.contains { $0.kind == .sharedContext && $0.text.contains("Computer") })
  }

  func testRecurringSignalsSeparateTemplateAgeFromActiveInstanceAge() {
    let oldTemplate = Date(timeIntervalSinceNow: -120 * 24 * 60 * 60)
    let oldInstance = Date(timeIntervalSinceNow: -10 * 24 * 60 * 60)
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(
          ProjectSnapshot(
            id: "p_recurring",
            name: "Medication",
            remainingTaskCount: 2,
            tasks: [
              TaskSnapshot(
                id: "t_template",
                name: "Pack pills",
                added: oldTemplate,
                recurrenceRule: "every day",
                recurrenceTemplateDate: oldTemplate
              ),
              TaskSnapshot(
                id: "t_instance",
                name: "Check repeat prescription status",
                added: oldTemplate,
                recurrenceRule: "every month",
                recurrenceTemplateDate: oldTemplate,
                recurrenceInstanceDate: oldInstance
              )
            ]
          )
        )
      ]
    )

    let signals = ReviewSignalComputer.signals(for: session)

    XCTAssertTrue(signals.contains {
      $0.kind == .recurringActionFreshness
        && $0.text.contains("old template")
        && $0.text.contains("do not call it stale")
    })
    XCTAssertTrue(signals.contains {
      $0.kind == .recurringActionFreshness
        && $0.text.contains("old active instance")
        && $0.text.contains("stuck action")
    })
  }

  func testSignalComputerFlagsLikelyTwoMinuteActions() {
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(
          ProjectSnapshot(
            id: "p_quick",
            name: "Home",
            remainingTaskCount: 1,
            tasks: [
              TaskSnapshot(id: "t_quick", name: "Put bins out")
            ]
          )
        )
      ]
    )

    let signals = ReviewSignalComputer.signals(for: session)

    XCTAssertTrue(signals.contains {
      $0.kind == .twoMinuteAction
        && $0.text.contains("Put bins out")
        && $0.text.contains("do it now")
    })
  }

  func testRelativeDateResolverMapsFridayAgainstReviewDate() throws {
    let reference = try XCTUnwrap(Self.date("2026-06-06"))
    let resolved = try XCTUnwrap(RelativeDateResolver.resolveDate(in: "make it due Friday", referenceDate: reference))

    XCTAssertEqual(Self.isoDay(resolved), "2026-06-12")
  }

  func testRelativeDateResolverMapsNextSpringAfterSummer() throws {
    let reference = try XCTUnwrap(Self.date("2026-06-06"))
    let resolved = try XCTUnwrap(RelativeDateResolver.resolveDate(in: "put this on hold until spring", referenceDate: reference))

    XCTAssertEqual(Self.isoDay(resolved), "2027-03-01")
  }

  private static func date(_ value: String) -> Date? {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.date(from: value)
  }

  private static func isoDay(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
  }
}
