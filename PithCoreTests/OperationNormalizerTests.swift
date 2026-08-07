import XCTest
@testable import PithCore

final class OperationNormalizerTests: XCTestCase {
  func testTitleTidyCapitalizesAndCollapsesWhitespaceWithoutMangling() {
    XCTAssertEqual(
      TitleTidy.tidy("look online for good restuarants near newmarket"),
      "Look online for good restuarants near newmarket"
    )
    XCTAssertEqual(TitleTidy.tidy("  multiple   spaces \n here "), "Multiple spaces here")
    XCTAssertEqual(TitleTidy.tidy("i need to call manon"), "I need to call manon")
    // Proper nouns and acronyms are preserved verbatim (no dictionary correction).
    XCTAssertEqual(TitleTidy.tidy("Buy a TWSBI pen for Manon"), "Buy a TWSBI pen for Manon")
  }

  func testNormalizesDateExternalTargetRefAndExplicitTagPath() throws {
    let session = ReviewSession.previewStageA()
    let context = makeContext(
      from: session,
      utterance: "reschedule first coach reply for Tuesday and ask FM",
      reviewDate: try Self.date("2026-06-21")
    )
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .setDueDate,
          targetRef: "t_1",
          confidence: 0.9
        ),
        OperationProposal(
          op: .createNextAction,
          title: "Ask FM to check the fixture",
          tags: ["FM"],
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context)

    XCTAssertEqual(normalized.operations[0].targetRef, "T1")
    XCTAssertEqual(normalized.operations[0].date, try Self.date("2026-06-23"))
    XCTAssertEqual(normalized.operations[1].targetRef, "P1")
    XCTAssertEqual(normalized.operations[1].tags, ["Agendas : FM"])
  }

  func testDoesNotInferTagsFromActionText() {
    let session = ReviewSession.previewStageA()
    let context = makeContext(from: session, utterance: "call the plumber")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .createNextAction,
          targetRef: "P1",
          title: "Call the plumber",
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context)

    XCTAssertNil(normalized.operations.first?.tags)
  }

  func testWiresFirstMoveToSameTurnCreatedProjectAfterSorting() {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let context = makeContext(from: session, utterance: "make this a project and email Priya")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .createNextAction,
          title: "Email Priya the SendCity brief",
          confidence: 0.9
        ),
        OperationProposal(
          op: .createProject,
          targetRef: "T1",
          title: "Launch SendCity",
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context, stagedRefBase: 0)

    XCTAssertEqual(normalized.operations.map(\.op), [.createProject, .createNextAction])
    XCTAssertEqual(normalized.operations[0].targetRef, "T1")
    XCTAssertEqual(normalized.operations[1].targetRef, "S1")
  }

  func testTargetsExistingStagedProjectShellForUntargetedFollowupAction() {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let stagedProject = StagedOperation(
      ref: "S1",
      kind: .createProject,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan SendCity launch",
      targetKind: .task,
      summary: "Launch SendCity",
      needsConfirmation: false,
      sourceFocusID: "inbox_1",
      sourceFocusKind: .inboxItem
    )
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [stagedProject]
    )
    let context = makeContext(from: session, utterance: "email Priya the SendCity brief")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .createNextAction,
          title: "Email Priya the SendCity brief",
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context, stagedRefBase: 1)

    XCTAssertEqual(normalized.operations.first?.targetRef, "S1")
  }

  func testDoesNotWireUntargetedFollowupActionToStagedProjectFromDifferentInboxItem() {
    let currentInboxTask = TaskSnapshot(id: "inbox_2", name: "Book SendCity venue")
    let oldStagedProject = StagedOperation(
      ref: "S1",
      kind: .createProject,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan SendCity launch",
      targetKind: .task,
      summary: "Launch SendCity",
      needsConfirmation: false,
      sourceFocusID: "inbox_1",
      sourceFocusKind: .inboxItem
    )
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(currentInboxTask)],
      stagedOperations: [oldStagedProject]
    )
    let context = makeContext(from: session, utterance: "email Priya the SendCity brief")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .createNextAction,
          title: "Email Priya the SendCity brief",
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context, stagedRefBase: 1)

    XCTAssertNil(normalized.operations.first?.targetRef)
  }

  func testDoesNotWireUntargetedFollowupActionToStagedProjectWithDifferentSourceFocusKind() {
    let currentInboxTask = TaskSnapshot(id: "shared_1", name: "Book SendCity venue")
    let oldStagedProject = StagedOperation(
      ref: "S1",
      kind: .createProject,
      targetRef: "T1",
      targetID: "shared_1",
      targetName: "Plan SendCity launch",
      targetKind: .task,
      summary: "Launch SendCity",
      needsConfirmation: false,
      sourceFocusID: "shared_1",
      sourceFocusKind: .project
    )
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(currentInboxTask)],
      stagedOperations: [oldStagedProject]
    )
    let context = makeContext(from: session, utterance: "email Priya the SendCity brief")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .createNextAction,
          title: "Email Priya the SendCity brief",
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context, stagedRefBase: 1)

    XCTAssertNil(normalized.operations.first?.targetRef)
  }

  func testDeduplicatesEquivalentOperations() {
    let session = ReviewSession.previewStageA()
    let context = makeContext(from: session, utterance: "email Priya")
    let duplicate = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Email Priya",
      confidence: 0.9
    )
    let edits = EditExtractionResult(
      operations: [duplicate, duplicate],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context)

    XCTAssertEqual(normalized.operations.count, 1)
    XCTAssertEqual(normalized.operations.first?.title, "Email Priya")
  }

  func testPendingConfirmationOperationsPassThroughWithoutDefaultTargeting() throws {
    let session = ReviewSession.previewStageA()
    let context = makeContext(
      from: session,
      utterance: "confirm this for tomorrow and tag FM",
      reviewDate: try Self.date("2026-06-21")
    )
    let explicitDate = try Self.date("2026-06-24")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(
          op: .confirmPending,
          targetRef: nil,
          destinationRef: "D1",
          title: "should not matter",
          text: "should not matter",
          date: explicitDate,
          tags: ["FM"],
          needsConfirmation: true,
          confidence: 0.9
        )
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context, stagedRefBase: 4)

    XCTAssertEqual(normalized.operations.count, 1)
    XCTAssertEqual(normalized.operations[0].op, .confirmPending)
    XCTAssertNil(normalized.operations[0].targetRef)
    XCTAssertEqual(normalized.operations[0].destinationRef, "D1")
    XCTAssertEqual(normalized.operations[0].date, explicitDate)
    XCTAssertEqual(normalized.operations[0].tags, ["FM"])
    XCTAssertEqual(normalized.operations[0].needsConfirmation, true)
  }

  func testPendingConfirmationOperationsDoNotConsumeProjectedStagedRefs() {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let pending = StagedOperation(
      ref: "S1",
      kind: .dropTask,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan SendCity launch",
      targetKind: .task,
      summary: "Drop inbox capture",
      needsConfirmation: true,
      state: .pendingConfirmation,
      sourceFocusID: "inbox_1",
      sourceFocusKind: .inboxItem
    )
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [pending]
    )
    let context = makeContext(from: session, utterance: "yes, make it a project and email Priya")
    let edits = EditExtractionResult(
      operations: [
        OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95),
        OperationProposal(op: .createProject, targetRef: "T1", title: "Launch SendCity", confidence: 0.9),
        OperationProposal(op: .createNextAction, title: "Email Priya the SendCity brief", confidence: 0.9)
      ],
      flowSignal: .stay,
      clarifyingQuestion: nil
    )

    let normalized = OperationNormalizer.normalize(edits, context: context, stagedRefBase: 1)

    XCTAssertEqual(normalized.operations.map(\.op), [.confirmPending, .createProject, .createNextAction])
    XCTAssertEqual(normalized.operations[0].targetRef, "S1")
    XCTAssertEqual(normalized.operations[1].targetRef, "T1")
    XCTAssertEqual(normalized.operations[2].targetRef, "S2")
  }

  private func makeContext(
    from session: ReviewSession,
    utterance: String,
    reviewDate: Date = Date(timeIntervalSince1970: 0)
  ) -> TurnContextEnvelope {
    TurnContextEnvelope(
      stage: session.stage,
      subStep: session.subStep,
      progress: ReviewProgress(index: session.focusIndex + 1, total: session.focusObjects.count, reviewed: session.focusIndex),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      routingDestinations: ReferenceResolver.routingContext(from: session.routingDestinations),
      githubRepositories: session.githubRepositories,
      stagedBuffer: ReferenceResolver.stagedContext(from: session.stagedOperations),
      recentTurns: [],
      utterance: utterance,
      asrConfidence: 1,
      reviewDate: reviewDate
    )
  }

  private static func date(_ value: String) throws -> Date {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return try XCTUnwrap(formatter.date(from: value))
  }
}
