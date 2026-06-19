import XCTest
@testable import VocalReviewCore

final class ReviewSessionPracticeTests: XCTestCase {
  func testPracticeSessionContainsMultipleProjectsForTransitions() {
    let session = ReviewSession.previewStageA()

    XCTAssertEqual(session.focusObjects.count, 4)
    XCTAssertEqual(session.snapshot.progress.total, 4)
    XCTAssertEqual(session.snapshot.focus.project?.name, "Vocal Review installed-app trust repair")
    XCTAssertEqual(
      session.focusObjects.compactMap(\.project?.folder),
      ["Vocal Review", "Turf Review", "Career Development", "FM26 Deepener"]
    )
  }

  func testPracticeSessionCarriesTagsIntoFocusContext() {
    let session = ReviewSession.previewStageA()

    XCTAssertEqual(session.snapshot.focus.tasks.first?.tags, ["Tools", "Computer"])
  }

  func testPracticeSessionCarriesAvailableOmniFocusTags() {
    let session = ReviewSession.previewStageA()

    XCTAssertTrue(session.availableTags.map(\.path).contains("Agendas : Manon"))
    XCTAssertTrue(session.snapshot.availableTags.map(\.path).contains("Agendas : Manon"))
  }

  func testAdvanceMovesPracticeSessionToNextProject() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .advance,
        spokenReply: "Moving on.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("move on", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.progress.index, 2)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.snapshot.progressLabel, "Get Current - project 2 of 4")
    XCTAssertEqual(
      output.spokenReply,
      "Review mark is staged. Turf Review native queue and Pencil annotations is next. Keep, update, complete, or drop the current action?"
    )
  }
}
