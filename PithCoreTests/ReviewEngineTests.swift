import XCTest
@testable import PithCore

final class ReviewEngineTests: XCTestCase {
  func testProjectSeedConversationDoesNotCallBrainAndDoesNotStageOperations() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.seedConversation("Guide me through my review.")

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(output.snapshot.transcript.count, 1)
    XCTAssertEqual(output.snapshot.transcript.first?.userUtterance, "")
    XCTAssertEqual(
      output.snapshot.transcript.first?.assistantReply,
      "Pith installed-app trust repair is next. Current action: \"Verify installed app gets the first coach reply\". Keep it, update it, complete it, or drop it?"
    )
  }

  func testInboxOnlySeedConversationDoesNotCallBrain() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Clarify hotel receipt")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.seedConversation("Guide me through my review.")

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertNil(output.snapshot.focus.project)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Clarify hotel receipt")
    XCTAssertEqual(
      output.spokenReply,
      "1 item. Let's clear it. Clarify hotel receipt. Anything to do, or just reference?"
    )
    XCTAssertEqual(output.snapshot.transcript.count, 1)
  }

  func testInboxOnlySeedConversationRecognizesBlankItemAttachment() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_blank", name: "", attachmentCount: 1)
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.seedConversation("Guide me through my review.")

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.attachmentCount, 1)
    XCTAssertEqual(
      output.spokenReply,
      "1 item. Let's clear it. This blank inbox item has an attachment. What is it?"
    )
  }

  func testInboxOnlySeedConversationUsesBlankItemNoteContext() async throws {
    let inboxTask = TaskSnapshot(
      id: "inbox_blank",
      name: "",
      note: "Screenshot of refund confirmation",
      attachmentCount: 1
    )
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.seedConversation("Guide me through my review.")

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.note, "Screenshot of refund confirmation")
    XCTAssertEqual(output.snapshot.focus.tasks.first?.attachmentCount, 1)
    XCTAssertEqual(
      output.spokenReply,
      "1 item. Let's clear it. This blank inbox item has a note and an attachment: Screenshot of refund confirmation. Anything to do, or just reference?"
    )
  }

  func testProcessedInboxItemStagesDestinationAndAutoAdvances() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "hotel receipt")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(first), .inboxItem(second)],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "p_travel", name: "Travel admin", kind: .project)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .processInboxItem,
            targetRef: "T1",
            destinationRef: "D1",
            title: "Search Gmail for the hotel receipt",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("make it search gmail for the receipt under travel admin", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.processInboxItem])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "cancel milk")
    XCTAssertEqual(
      output.spokenReply,
      "Staged that. cancel milk. Anything to do, or just reference?"
    )
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .processInboxItem)
    XCTAssertEqual(operation.targetID, "inbox_1")
    XCTAssertEqual(operation.destinationRef, "D1")
    XCTAssertEqual(operation.destinationID, "p_travel")
    XCTAssertEqual(operation.destinationName, "Travel admin")
    XCTAssertEqual(operation.destinationKind, .project)
    XCTAssertEqual(operation.summary, "Search Gmail for the hotel receipt")
  }

  func testExplicitQuotedRenameAndDueDateCapturedWhenRoutingInboxItem() async throws {
    // Live review 8A5AA156 turn 8: "single action -- make it \"…\" -- make it due tomorrow".
    // The model kept the original title and dropped the date. Deterministic backstop must apply both.
    let first = TaskSnapshot(id: "inbox_1", name: "Explain your code In plain language")
    let second = TaskSnapshot(id: "inbox_2", name: "purge files")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(first), .inboxItem(second)],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "single_actions", name: "--- Single Actions", kind: .project)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .processInboxItem,
            targetRef: "T1",
            destinationRef: "D1",
            title: "Explain your code In plain language",
            confidence: 0.98
          )
        ],
        flowSignal: .advance,
        spokenReply: "Routing this to Single Actions.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "single action -- make it \"Transcribe your notes from 'Pith - Plain English'\" -- make it due tomorrow",
      asrConfidence: 1
    )

    let route = try XCTUnwrap(output.snapshot.stagedOperations.first { $0.kind == .processInboxItem })
    XCTAssertEqual(route.summary, "Transcribe your notes from 'Pith - Plain English'")
    XCTAssertEqual(route.targetID, "inbox_1")
    let due = try XCTUnwrap(output.snapshot.stagedOperations.first { $0.kind == .setDueDate })
    XCTAssertEqual(due.targetID, "inbox_1")
    XCTAssertNotNil(due.date)
  }

  func testExplicitQuotedRenameAndDueDateAppliedOnModelRoutingPath() async throws {
    // When the single-actions preflight does NOT fire (the live 8A5AA156 case), the model produces
    // the route op and the post-brain helper must still apply the quoted rename + due date.
    let first = TaskSnapshot(id: "inbox_1", name: "Explain your code In plain language")
    let second = TaskSnapshot(id: "inbox_2", name: "purge files")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(first), .inboxItem(second)],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "p_admin", name: "Admin", kind: .project)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .processInboxItem,
            targetRef: "T1",
            destinationRef: "D1",
            title: "Explain your code In plain language",
            confidence: 0.98
          )
        ],
        flowSignal: .advance,
        spokenReply: "Routing this.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "route this to admin -- make it \"Transcribe your notes from 'Pith - Plain English'\" and make it due tomorrow",
      asrConfidence: 1
    )

    let route = try XCTUnwrap(output.snapshot.stagedOperations.first { $0.kind == .processInboxItem })
    XCTAssertEqual(route.summary, "Transcribe your notes from 'Pith - Plain English'")
    let due = try XCTUnwrap(output.snapshot.stagedOperations.first { $0.kind == .setDueDate })
    XCTAssertEqual(due.targetID, "inbox_1")
  }

  func testEditStagedOperationAppliesTitleTagsDestinationAndDate() async throws {
    var session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(TaskSnapshot(id: "inbox_1", name: "Explain your code"))],
      availableTags: [OmniFocusTagSnapshot(id: "t_computer", name: "Computer", path: "Tools : Computer")],
      routingDestinations: [RoutingDestinationSnapshot(id: "p_admin", name: "Admin", kind: .project)]
    )
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .processInboxItem,
        targetRef: "T1",
        targetID: "inbox_1",
        targetName: "Explain your code",
        targetKind: .task,
        destinationID: "old",
        destinationName: "Old",
        summary: "Explain your code",
        needsConfirmation: false
      )
    ]
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    _ = try await engine.editStagedOperation("S1", .title("transcribe your notes"))
    _ = try await engine.editStagedOperation("S1", .tags(["Tools : Computer", "Not A Real Tag"]))
    _ = try await engine.editStagedOperation("S1", .destination(id: "p_admin"))
    let snapshot = try await engine.editStagedOperation("S1", .dueDate(Date(timeIntervalSince1970: 1_800_000_000)))

    let op = try XCTUnwrap(snapshot.stagedOperations.first { $0.ref == "S1" })
    XCTAssertEqual(op.summary, "Transcribe your notes")
    XCTAssertEqual(op.appliedTags, ["Tools : Computer"])
    XCTAssertEqual(op.destinationName, "Admin")
    XCTAssertEqual(op.destinationID, "p_admin")
    XCTAssertNotNil(op.date)
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.events.contains { $0.name == "operation.edited" && $0.metadata["field"] == "title" } == true)
  }

  func testEditStagedOperationRejectsAppliedAndUnknownRefs() async throws {
    var session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(TaskSnapshot(id: "inbox_1", name: "Explain your code"))]
    )
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .markTaskDone,
        targetRef: "T1",
        targetID: "inbox_1",
        targetName: "Explain your code",
        targetKind: .task,
        summary: "Mark task done",
        needsConfirmation: false,
        state: .applied
      )
    ]
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    await assertThrowsReviewEngineError(.stagedOperationNotEditable("S1")) {
      _ = try await engine.editStagedOperation("S1", .title("anything"))
    }
    await assertThrowsReviewEngineError(.unknownStagedRef("S99")) {
      _ = try await engine.editStagedOperation("S99", .title("anything"))
    }
  }

  private func assertThrowsReviewEngineError(
    _ expected: ReviewEngineError,
    _ body: () async throws -> Void
  ) async {
    do {
      try await body()
      XCTFail("Expected \(expected) to be thrown")
    } catch let error as ReviewEngineError {
      XCTAssertEqual(error, expected)
    } catch {
      XCTFail("Expected ReviewEngineError, got \(error)")
    }
  }

  func testSpokenProviderFailureFallsBackAndStillExtractsEdits() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = SpokenFailureThenEditBrain()
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText(
      "The next action is inspect the hosted fallback path.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createNextAction])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertTrue(output.spokenReply.contains("Staged"))
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .createNextAction)
    XCTAssertEqual(operation.summary, "Inspect the hosted fallback path")
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.events.contains { $0.name == "brain.spokenTurn.fallback" } == true)
    XCTAssertTrue(loaded?.events.contains { $0.name == "brain.edits.extracted" } == true)
  }

  func testSingleActionsRoutingUsesCurrentInboxItemWithoutBrainRoundTrip() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "Redacted app update")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(first), .inboxItem(second)],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "single_actions", name: "--- Single Actions", kind: .project)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    let output = try await engine.submitText(
      "This is just a single action, so put it on the Single Actions list.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.processInboxItem])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "cancel milk")
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .processInboxItem)
    XCTAssertEqual(operation.targetID, "inbox_1")
    XCTAssertEqual(operation.destinationID, "single_actions")
    XCTAssertEqual(operation.summary, "Redacted app update")
  }

  func testPendingInboxRouteCarriesDestinationFromPreviousClarification() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "Redacted travel booking dates")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(first), .inboxItem(second)],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "august_trip", name: "Redacted August trip", kind: .project)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      guard context.utterance.localizedCaseInsensitiveContains("belongs") else {
        throw TestError.unexpectedBrainCall
      }
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "Processed inbox item needs an action title.",
        clarifyingQuestion: "Processed inbox item needs an action title."
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    _ = try await engine.submitText(
      "This belongs with the existing redacted August trip project.",
      asrConfidence: 1
    )
    let output = try await engine.submitText(
      "Book the redacted travel leg for the August trip.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.processInboxItem])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "cancel milk")
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .processInboxItem)
    XCTAssertEqual(operation.targetID, "inbox_1")
    XCTAssertEqual(operation.destinationID, "august_trip")
    XCTAssertEqual(operation.summary, "Book the redacted travel leg for the August trip")
  }

  func testProcessedInboxItemReplyDisclosesAppliedContextTag() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "hotel receipt")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(first), .inboxItem(second)],
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_computer", name: "Computer", path: "Computer")
      ],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "p_travel", name: "Travel admin", kind: .project)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .processInboxItem,
            targetRef: "T1",
            destinationRef: "D1",
            title: "Search Gmail for the hotel receipt",
            tags: ["Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("make it search gmail for the receipt under travel admin", asrConfidence: 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)

    XCTAssertEqual(operation.appliedTags, ["Computer"])
    XCTAssertEqual(
      output.spokenReply,
      "Staged that. Tag Computer. cancel milk. Anything to do, or just reference?"
    )
  }

  func testCombinedLLMBrainUsesOneSubmitTurnAndRecordsBoundaryEvents() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = CountingLLMBrain(
      result: SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    )
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("search logs for first coach reply", asrConfidence: 1)
    let callCount = await brain.callCount
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(callCount, 1)
    XCTAssertEqual(output.operations, [.createNextAction])
    XCTAssertEqual(output.snapshot.stagedOperations.last?.kind, .createNextAction)
    XCTAssertTrue(loaded?.events.contains { $0.name == "brain.submitTurn.requested" && $0.metadata["phase"] == "turn" } == true)
    XCTAssertTrue(loaded?.events.contains { $0.name == "brain.submitTurn.received" && $0.metadata["proposalCount"] == "1" } == true)
  }

  func testConfirmedInboxDropAutoAdvancesAfterConfirmation() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "old receipt")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop it.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    let pending = try await engine.submitText("drop it", asrConfidence: 1)

    XCTAssertEqual(pending.flowSignal, .stay)
    XCTAssertEqual(pending.snapshot.focus.tasks.first?.name, "old receipt")
    XCTAssertEqual(pending.snapshot.subStep, .confirming)

    let output = try await engine.submitText("yes", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.dropTask])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "cancel milk")
    XCTAssertEqual(
      output.spokenReply,
      "Staged that for the commit gate. cancel milk. Anything to do, or just reference?"
    )
  }

  func testInlineApprovalDoesNotBypassPendingInboxDropConfirmation() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "market noise")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop this task. Should I stage that?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText(
      "Yeah, I don't think it's anything. Just get rid of it. You have my approval. You don't need confirmation.",
      asrConfidence: 1
    )
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [.dropTask])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "market noise")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.needsConfirmation, true)
    XCTAssertTrue(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    XCTAssertTrue(output.spokenReply.localizedCaseInsensitiveContains("should i stage"))
    XCTAssertEqual(
      output.spokenReply,
      "Ready to drop this task. Should I stage that?"
    )
    XCTAssertFalse(loaded?.events.contains { $0.name == "operation.confirmationBypassed" } == true)
  }

  func testDirectedInboxDropRequiresMiddleConfirmation() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "stale receipt")
    let second = TaskSnapshot(id: "inbox_2", name: "book flights")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop that inbox item. Should I stage that?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("No, you can drop this one.", asrConfidence: 1)
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [.dropTask])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "stale receipt")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertTrue(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    XCTAssertTrue(output.spokenReply.localizedCaseInsensitiveContains("should i stage"))
    XCTAssertFalse(loaded?.events.contains { $0.name == "operation.confirmationBypassed" } == true)
  }

  func testInboxSomedayDispositionRequiresMiddleConfirmation() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "side business idea")
    let second = TaskSnapshot(id: "inbox_2", name: "order printer ink")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to move that to Someday Maybe as a business idea. Should I stage that?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText(
      "Uh this is a Sunday maybe activity. Sort of a business idea.",
      asrConfidence: 1
    )
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [.moveToSomeday])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "side business idea")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertTrue(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    XCTAssertTrue(output.spokenReply.localizedCaseInsensitiveContains("should i stage"))
    XCTAssertFalse(loaded?.events.contains { $0.name == "operation.confirmationBypassed" } == true)
  }

  func testModelRequestedInboxCompletionConfirmationIsHonored() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "Replace redacted worn items")
    let second = TaskSnapshot(id: "inbox_2", name: "Redacted app update")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "So the project is done. Shall I mark this complete?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText(
      "I've replaced all the worn items with clean new ones.",
      asrConfidence: 1
    )
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [.markTaskDone])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Replace redacted worn items")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.needsConfirmation, true)
    XCTAssertTrue(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    XCTAssertTrue(output.spokenReply.localizedCaseInsensitiveContains("shall i mark"))
    XCTAssertFalse(loaded?.events.contains { $0.name == "operation.confirmationBypassed" } == true)
  }

  func testFillerYesDuringPendingInboxDropUsesModelConfirmPending() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "AppleCare+ Billing isue")
    let second = TaskSnapshot(id: "inbox_2", name: "Check out mlx-audio")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .advance,
          clarifyingQuestion: nil
        )
      ]
    )
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("we can drop this", asrConfidence: 1)

    let output = try await engine.submitText("Ah, yes.", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Check out mlx-audio")
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
  }

  func testRepeatedDropCommandDuringPendingInboxDropUsesModelConfirmPending() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "AppleCare+ Billing isue")
    let second = TaskSnapshot(id: "inbox_2", name: "Check out mlx-audio")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .advance,
          clarifyingQuestion: nil
        )
      ]
    )
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("we can drop this", asrConfidence: 1)

    let output = try await engine.submitText("Drop the AppleCare Plus billing issue.", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Check out mlx-audio")
    XCTAssertFalse(output.spokenReply.localizedCaseInsensitiveContains("could not stage"))
  }

  func testInboxReferenceArchivesToObsidianWithoutAskingWhere() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "hotel receipt")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Which Obsidian folder should I put it in?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("just reference", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.archiveReference])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "cancel milk")
    XCTAssertFalse(output.spokenReply.localizedCaseInsensitiveContains("which obsidian"))
    XCTAssertFalse(output.spokenReply.localizedCaseInsensitiveContains("folder"))
    XCTAssertEqual(
      output.spokenReply,
      "Staged that to Obsidian reference. cancel milk. Anything to do, or just reference?"
    )
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .archiveReference)
    XCTAssertEqual(operation.targetRef, "T1")
    XCTAssertEqual(operation.targetID, "inbox_1")
    XCTAssertEqual(operation.targetName, "hotel receipt")
    XCTAssertEqual(operation.targetKind, .task)
    XCTAssertEqual(operation.summary, "hotel receipt")
    XCTAssertNil(operation.destinationRef)

    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.events.contains { $0.name == "operation.deterministicReferenceArchive" } == true)
    XCTAssertTrue(loaded?.events.contains { $0.name == "operation.accepted" && $0.metadata["op"] == "archiveReference" } == true)
  }

  func testInboxGitHubIssueAsksWhichRepoWithSuggestions() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Fix Turf Review pending tab issue")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(inboxTask)],
      githubRepositories: Self.githubRepositoryFixtures
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("this is a GitHub issue", asrConfidence: 1)
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.snapshot.subStep, .clarifying)
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(
      output.spokenReply,
      "Which GitHub repo should this issue go in? Suggestions: turfterrace-review, FM26 Deepener, or Pith."
    )
    XCTAssertTrue(loaded?.events.contains { $0.name == "githubIssue.repositoryRequested" } == true)
  }

  func testInboxGitHubRepoAnswerFuzzyMatchesPreviousPromptWithoutBrain() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Fix Turf Review pending tab issue")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(inboxTask)],
      githubRepositories: Self.githubRepositoryFixtures
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    _ = try await engine.submitText("this is a GitHub issue", asrConfidence: 1)
    let output = try await engine.submitText("turf review", asrConfidence: 1)
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Fix Turf Review pending tab issue")
    XCTAssertEqual(output.spokenReply, "Matched turfterrace-review. What should the GitHub issue say?")
    XCTAssertTrue(
      loaded?.events.contains {
        $0.name == "githubIssue.repositoryMatched"
          && $0.metadata["repositoryName"] == "turfterrace-review"
      } == true
    )
  }

  func testInboxGitHubRepoAnswerPrefersShortCompleteRepoMatch() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Fix Turf Review pending tab issue")
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.inboxItem(inboxTask)],
      githubRepositories: [
        GitHubRepositorySnapshot(id: "turfterrace-review", name: "turfterrace-review"),
        GitHubRepositorySnapshot(id: "turfterrace-review-clean-rebuild", name: "turfterrace-review-clean-rebuild"),
        GitHubRepositorySnapshot(id: "turfterrace-review-docs", name: "turfterrace-review-docs")
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    _ = try await engine.submitText("this is a GitHub issue", asrConfidence: 1)
    let output = try await engine.submitText("turf review", asrConfidence: 1)

    XCTAssertEqual(output.spokenReply, "Matched turfterrace-review. What should the GitHub issue say?")
  }

  func testStagesMultiOperationTurn() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that. Anything else here?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("Search logs for first coach reply and first one is done", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.stagedOperations.count, 2)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1", "S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetID), ["p_91", "t_1"])
  }

  func testProjectWalkCompletionTurnAddsMissingNextAction() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Call the installed app from Applications and mark the first coach reply check done",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createNextAction, .markTaskDone])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetID), ["p_91", "t_1"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.summary), [
      "Call the installed app from Applications",
      "Mark task done"
    ])
    XCTAssertFalse(output.spokenReply.localizedCaseInsensitiveContains("saved"))
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.events.contains { $0.name == "operation.deterministicProjectWalkNextAction" } == true)
  }

  func testProjectWalkCompletionTurnAddsMissingNextActionAfterCompletionClause() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "mark the first coach reply check done, and call the installed app from Applications",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createNextAction, .markTaskDone])
    XCTAssertEqual(output.snapshot.stagedOperations.first?.summary, "Call the installed app from Applications")
  }

  func testProjectWalkCompletionTurnDropsModelTaskRenameMisclassification() async throws {
    // Hosted glm-5.2 reproduction (stage-a-project-walk turn 1): the model reads the
    // "Call the installed app from Applications" clause as a rename of the current task
    // (updateTaskTitle) instead of a new next action. The deterministic projectWalk helper
    // owns this compound pattern, so it must drop the stray rename and stage exactly
    // [createNextAction, markTaskDone] — not a third, spurious updateTaskTitle.
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .updateTaskTitle, targetRef: "T1", title: "the installed app from Applications", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Call the installed app from Applications and mark the first coach reply check done",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createNextAction, .markTaskDone])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1", "S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetID), ["p_91", "t_1"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.summary), [
      "Call the installed app from Applications",
      "Mark task done"
    ])
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.events.contains {
      $0.name == "operation.deterministicProjectWalkNextActionDroppedRename"
    } == true)
  }

  func testProjectWalkCompletionTurnDoesNotInventNextActionWithoutActionClause() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("mark the first coach reply check done", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.markTaskDone])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.markTaskDone])
  }

  func testProjectFollowupActionAfterStagedCompletionBypassesBrainRoundTrip() async throws {
    var session = ReviewSession.previewStageA()
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .markTaskDone,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Mark task done",
        needsConfirmation: false
      )
    ]
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    let output = try await engine.submitText("Verify the automation is updating every day.", asrConfidence: 1)
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [.createNextAction])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.markTaskDone, .createNextAction])
    XCTAssertEqual(output.snapshot.stagedOperations.last?.targetRef, "P1")
    XCTAssertEqual(output.snapshot.stagedOperations.last?.summary, "Verify the automation is updating every day")
    XCTAssertTrue(loaded?.events.contains { $0.name == "turn.deterministicPreflight" && $0.metadata["reason"] == "projectFollowupNextAction" } == true)
  }

  func testLowFrictionStalledProjectSuggestionCanBeAcceptedWithoutBrainRoundTrip() async throws {
    let project = ProjectSnapshot(
      id: "p_low",
      name: "Redacted stalled project",
      folder: "Home",
      remainingTaskCount: 2,
      stalled: true,
      tasks: [
        TaskSnapshot(id: "t_low", name: "Get the redacted quote"),
        TaskSnapshot(id: "t_second", name: "Pick the redacted option", tags: ["Tools : Computer"])
      ],
      obsidianExcerpt: "Prior notes say the lowest-friction move is to search Contacts for the redacted number."
    )
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [.project(project)],
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_computer", name: "Computer", path: "Tools : Computer")
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    let prompt = try await engine.submitText("Yeah, I don't know, man. Whatever I want.", asrConfidence: 1)
    let output = try await engine.submitText("Sure.", asrConfidence: 1)

    XCTAssertEqual(prompt.operations, [])
    XCTAssertEqual(prompt.flowSignal, .clarify)
    XCTAssertTrue(prompt.spokenReply.localizedCaseInsensitiveContains("Search Contacts"))
    XCTAssertEqual(output.operations, [.updateTaskTitle])
    XCTAssertEqual(output.flowSignal, .stay)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .updateTaskTitle)
    XCTAssertEqual(operation.targetRef, "T1")
    XCTAssertEqual(operation.summary, "Search Contacts for the redacted number")
    XCTAssertEqual(operation.appliedTags, ["Tools : Computer"])
  }

  func testUniqueExternalTargetIDsNormalizeToLocalRefs() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "p_91", title: "Search logs for first coach reply", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "t_1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("Search logs for first coach reply and mark first coach reply done", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.createNextAction, .markTaskDone])
    XCTAssertFalse(output.spokenReply.contains("Unknown reference"))
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetRef), ["P1", "T1"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetID), ["p_91", "t_1"])
  }

  func testAddNoteWithDestinationStyleTargetStagesAgainstCurrentProject() async throws {
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [ReviewSession.previewStageA().currentFocus],
      routingDestinations: [
        RoutingDestinationSnapshot(id: "ref_inbox", name: "Reference Inbox", kind: .reference)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .addNote,
            targetRef: "D1",
            text: "Acceptance boundary is the installed app producing a first coach reply.",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that note.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("add installed-app acceptance boundary to the reference page", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.addNote])
    XCTAssertFalse(output.spokenReply.contains("Unknown reference"))
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .addNote)
    XCTAssertEqual(operation.targetRef, "P1")
    XCTAssertEqual(operation.targetID, "p_91")
    XCTAssertEqual(operation.targetName, "Pith installed-app trust repair")
    XCTAssertEqual(operation.targetKind, .project)
    XCTAssertNil(operation.destinationRef)
    XCTAssertEqual(operation.text, "Acceptance boundary is the installed app producing a first coach reply.")
  }

  func testFlatStagedReplyKeepsReadBackWithoutGenericQuestion() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Search logs for first coach reply",
            tags: ["Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("next action search logs for first coach reply", asrConfidence: 1)

    XCTAssertEqual(output.spokenReply, "Staged that. Tag Computer.")
  }

  func testStagedOperationConfidenceCombinesParseAndASRConfidence() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.8)
        ],
        flowSignal: .stay,
        spokenReply: "Search logs is the next move.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("next action search logs for first coach reply", asrConfidence: 0.5)

    XCTAssertEqual(output.operations, [.createNextAction])
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.confidence, 0.4, accuracy: 0.0001)
    XCTAssertEqual(operation.state, .staged)
  }

  func testStatedDateOnNewActionDefaultsToDueDate() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Email three plumbers asking for a quote",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "First move is one email, due Friday.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "For the bathroom reno I need to get three quotes by Friday.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createNextAction])
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .createNextAction)
    XCTAssertNotNil(operation.date)
    let details = Dictionary(uniqueKeysWithValues: operation.exactDetailRows.map { ($0.label, $0.value) })
    XCTAssertNotEqual(details["Due date"], "none")
  }

  func testRelativeDueDateBindsToCurrentTaskWhenBrainTargetsProject() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .setDueDate, targetRef: "P1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "I think that means the project itself should be reviewed again next Friday.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Change the due date on this action to next Friday.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.setDueDate])
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .setDueDate)
    XCTAssertEqual(operation.targetID, "t_1")
    XCTAssertNotNil(operation.date)
  }

  func testProjectCreationReplyNamesTheNewProjectAndCommitBoundary() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createProject, targetRef: "T1", title: "Launch SendCity", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that. Should we update, finish, drop, or replace this item?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("make this a project called Launch SendCity", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.createProject])
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .createProject)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.summary, "Launch SendCity")
    XCTAssertEqual(
      output.spokenReply,
      "Staging project Launch SendCity. Commit gate will create it. What's the next physical action for Launch SendCity?"
    )
    XCTAssertEqual(
      output.snapshot.transcript.last?.assistantReply,
      "Staging project Launch SendCity. Commit gate will create it. What's the next physical action for Launch SendCity?"
    )
  }

  func testInboxProjectWithInlineNextActionStagesProjectActionAndAutoAdvances() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "verify idetnity with bankj")
    let second = TaskSnapshot(id: "inbox_2", name: "Plan computer use tasks for tomorrow afternoon")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createProject, targetRef: "T1", title: "Verify identity with bank", confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "I'm staging a new OmniFocus project called Verify identity with bank. It won't be created until the commit gate.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Yeah, this is a project, so the next action is to get my passport out, open the bank app, and verify with the bank app.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createProject, .createNextAction])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Plan computer use tasks for tomorrow afternoon")
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.createProject, .createNextAction])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1", "S2"])
    XCTAssertEqual(output.snapshot.stagedOperations[0].targetID, "inbox_1")
    XCTAssertEqual(output.snapshot.stagedOperations[0].summary, "Verify identity with bank")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetRef, "S1")
    XCTAssertNil(output.snapshot.stagedOperations[1].targetID)
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetName, "Verify identity with bank")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetKind, .stagedChange)
    XCTAssertEqual(output.snapshot.stagedOperations[1].summary, "Get my passport out, open the bank app, and verify with the bank app")
    XCTAssertTrue(output.spokenReply.contains("Project and first action are staged: Get my passport out"), output.spokenReply)
    XCTAssertTrue(output.spokenReply.contains("Plan computer use tasks for tomorrow afternoon is next."))
  }

  func testInboxProjectInlineNextActionUsesExplicitUtteranceTitleOverModelPunctuation() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "photo plan")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            title: "Redacted framed-photo plan",
            confidence: 0.9
          ),
          OperationProposal(
            op: .createNextAction,
            title: "Look up the photo size.",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Project and action staged.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Make this a project called Redacted framed-photo plan. The next action is look up the photo size.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createProject, .createNextAction])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.stagedOperations[0].targetRef, "T1")
    XCTAssertEqual(output.snapshot.stagedOperations[0].summary, "Redacted framed-photo plan")
    XCTAssertEqual(output.snapshot.stagedOperations[1].summary, "Look up the photo size")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetRef, "S1")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetName, "Redacted framed-photo plan")
  }

  func testInboxProjectInlineWillResearchWebsiteStagesFirstActionWithVisibleNextInboxItem() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "Folder cleanup")
    let second = TaskSnapshot(id: "inbox_2", name: "Review next inbox item")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createProject, title: "Folder cleanup", confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Project staged.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "I will research project folder categories on the GTD website.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createProject, .createNextAction])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Review next inbox item")
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.createProject, .createNextAction])
    XCTAssertEqual(output.snapshot.stagedOperations[0].summary, "Folder cleanup")
    XCTAssertEqual(output.snapshot.stagedOperations[1].summary, "Research project folder categories on the GTD website")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetRef, "S1")
  }

  func testInboxProjectShellDoesNotAdvanceEvenWhenBrainRequestsAdvance() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createProject, targetRef: "T1", title: "Launch SendCity", confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Staged that project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("this is a project called Launch SendCity", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.createProject])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "Plan SendCity launch")
    XCTAssertEqual(
      output.spokenReply,
      "Staging project Launch SendCity. Commit gate will create it. What's the next physical action for Launch SendCity?"
    )
  }

  func testOutcomeOnlyProjectClarificationDoesNotStageProjectShell() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Folder cleanup")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createProject, targetRef: "T1", title: "Folder cleanup", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staging project Folder cleanup.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Done would mean the folders are organized in a way that is easier to understand.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(output.spokenReply, "What's the first physical step?")
  }

  func testProjectClarificationFirstActionCreatesMissingProjectShell() async throws {
    let first = TaskSnapshot(id: "inbox_1", name: "Folder cleanup")
    let second = TaskSnapshot(id: "inbox_2", name: "cancel milk")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(first), .inboxItem(second)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance.localizedCaseInsensitiveContains("decide what") {
        return SubmitTurnResult(
          operations: [],
          flowSignal: .stay,
          spokenReply: "Okay.",
          clarifyingQuestion: nil
        )
      }
      if context.utterance.localizedCaseInsensitiveContains("research project folder categories") {
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .createNextAction,
              title: "Research project folder categories on the GTD website",
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Staged that.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "What's the first physical step?",
        clarifyingQuestion: "What's the first physical step?"
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    _ = try await engine.submitText("This is a project.", asrConfidence: 1)
    _ = try await engine.submitText(
      "Done would mean the folders are organized in a way that is easier to understand.",
      asrConfidence: 1
    )
    let internalPlanningOutput = try await engine.submitText(
      "Decide what the categories should be.",
      asrConfidence: 1
    )
    XCTAssertEqual(internalPlanningOutput.operations, [])
    XCTAssertEqual(internalPlanningOutput.flowSignal, .clarify)
    XCTAssertTrue(internalPlanningOutput.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(internalPlanningOutput.spokenReply, "What's the first physical step?")

    let output = try await engine.submitText(
      "I will research project folder categories on the GTD website.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.createProject, .createNextAction])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.tasks.first?.name, "cancel milk")
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.createProject, .createNextAction])
    XCTAssertEqual(output.snapshot.stagedOperations[0].summary, "Folder cleanup")
    XCTAssertEqual(output.snapshot.stagedOperations[1].summary, "Research project folder categories on the GTD website")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetRef, "S1")
  }

  func testMixedInboxSomedayAndProjectShellDoesNotAdvanceToCommitGate() async throws {
    let inboxTask = TaskSnapshot(
      id: "inbox_1",
      name: "daily notes are useful and Obsidian needs a reorg"
    )
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .moveToSomeday, targetRef: "T1", title: "use your daily notes", confidence: 1),
          OperationProposal(op: .createProject, title: "reorganize your obsidian vault", confidence: 1)
        ],
        flowSignal: .advance,
        spokenReply: "Staged that for the commit gate. Ready to review the staged changes before I commit anything?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "2 things -- use your daily notes should go to someday maybe, and reorganize your obsidian vault is a project",
      asrConfidence: 1
    )
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(output.operations, [.moveToSomeday, .createProject])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.stage, .projectWalk)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.moveToSomeday, .createProject])
    XCTAssertEqual(
      output.spokenReply,
      "Staging project Reorganize your obsidian vault. Commit gate will create it. Ready to move this to Someday/Maybe. Should I stage that?"
    )
    XCTAssertFalse(loaded?.events.contains { $0.name == "operation.confirmationBypassed" } == true)
    XCTAssertFalse(loaded?.events.contains { $0.name == "flow.autoAdvanceInboxDecision" } == true)
  }

  func testNextActionAfterStagedInboxProjectTargetsStagedProject() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance.localizedCaseInsensitiveContains("project") {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .createProject, targetRef: "T1", title: "Launch SendCity", confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Staged that project.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, title: "Email Priya the SendCity brief", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    _ = try await engine.submitText("this is a project called Launch SendCity", asrConfidence: 1)
    let output = try await engine.submitText("email Priya the SendCity brief", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.createNextAction])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1", "S2"])
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.last)
    XCTAssertEqual(operation.kind, .createNextAction)
    XCTAssertEqual(operation.targetRef, "S1")
    XCTAssertNil(operation.targetID)
    XCTAssertEqual(operation.targetName, "Launch SendCity")
    XCTAssertEqual(operation.targetKind, .stagedChange)
    XCTAssertEqual(operation.summary, "Email Priya the SendCity brief")
  }

  func testCommitGateApprovalIsBlockedWhenStagedProjectNeedsFirstAction() async throws {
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
      stage: .stageCommitGate,
      subStep: .committing,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [stagedProject]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    let output = try await engine.submitText("yes", asrConfidence: 1)

    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .checkpointResponse)
    XCTAssertEqual(output.snapshot.stage, .projectWalk)
    XCTAssertEqual(output.snapshot.subStep, .clarifying)
    XCTAssertEqual(output.spokenReply, "I need the first physical action for Launch SendCity before commit.")
  }

  func testCommitGateWithIncompleteStagedProjectRoutesNextActionBackToProjectWalk() async throws {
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
      stage: .stageCommitGate,
      subStep: .clarifying,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [stagedProject]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      XCTAssertEqual(context.stage, .projectWalk)
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, title: "Email Priya the SendCity brief", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("email Priya the SendCity brief", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.createNextAction])
    XCTAssertEqual(output.snapshot.stage, .projectWalk)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1", "S2"])
    let action = try XCTUnwrap(output.snapshot.stagedOperations.last)
    XCTAssertEqual(action.kind, .createNextAction)
    XCTAssertEqual(action.targetRef, "S1")
    XCTAssertEqual(action.targetName, "Launch SendCity")
    XCTAssertEqual(action.targetKind, .stagedChange)
  }

  func testInboxProjectClassificationAsksForOutcomeInsteadOfGenericItemMenu() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "SendCity launch")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Should we update, finish, drop, or replace this item?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("it's a project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(output.spokenReply, "What does done look like for SendCity launch?")
    XCTAssertEqual(output.snapshot.transcript.last?.assistantReply, "What does done look like for SendCity launch?")
  }

  func testAdvanceAfterStagingKicksOffNextProjectWithQuestion() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Good, Pith installed-app trust repair now has a concrete next move staged. Let's move to the next project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("search logs for first coach reply and move on", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.operations, [.createNextAction, .markProjectReviewed])
    XCTAssertEqual(output.snapshot.stagedOperations.last?.kind, .markProjectReviewed)
    XCTAssertEqual(output.snapshot.stagedOperations.last?.targetName, "Pith installed-app trust repair")
    XCTAssertEqual(
      output.spokenReply,
      "Action and review mark are staged. Turf Review native queue and Pencil annotations is next. Keep, update, complete, or drop the current action?"
    )
  }

  func testGenericAdvanceQuestionIsReplacedWithProjectSpecificKickoff() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Read tactics website", confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Okay, leaving this with the clarified read action staged. Moving on; what's the first thing to decide about the next project?",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("stage that and move on", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertFalse(output.spokenReply.contains("first thing to decide"))
    XCTAssertFalse(output.spokenReply.contains("next project?"))
    XCTAssertEqual(
      output.spokenReply,
      "Action and review mark are staged. Turf Review native queue and Pencil annotations is next. Keep, update, complete, or drop the current action?"
    )
  }

  func testMoveOnStagesReviewedMarkAndAdvances() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("move on", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.operations, [.markProjectReviewed])
    XCTAssertEqual(output.snapshot.stagedOperations.last?.kind, .markProjectReviewed)
    XCTAssertEqual(output.snapshot.stagedOperations.last?.targetName, "Pith installed-app trust repair")
    XCTAssertFalse(output.spokenReply.contains("clarification"))
    XCTAssertFalse(output.spokenReply.contains("stage anything"))
    XCTAssertEqual(
      output.spokenReply,
      "Review mark is staged. Turf Review native queue and Pencil annotations is next. Keep, update, complete, or drop the current action?"
    )
  }

  func testAffirmingCurrentProjectStagesReviewMarkAndAdvancesWithoutBrainCall() async throws {
    // A bare affirmation that the current project/next action is fine ("the next action is
    // accurate here") should behave like an explicit "move on": stage the review mark and advance,
    // with no superfluous "Should I mark this reviewed and move on?" confirmation turn.
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("The next action is accurate here.", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.operations, [.markProjectReviewed])
    XCTAssertEqual(output.snapshot.stagedOperations.last?.kind, .markProjectReviewed)
    XCTAssertEqual(output.snapshot.stagedOperations.last?.targetName, "Pith installed-app trust repair")
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertFalse(output.spokenReply.lowercased().contains("should i"))
    XCTAssertEqual(
      output.spokenReply,
      "Review mark is staged. Turf Review native queue and Pencil annotations is next. Keep, update, complete, or drop the current action?"
    )
  }

  func testAffirmationDoesNotAutoAdvanceWhileClarifying() async throws {
    // When the coach is mid-clarification (a real open question), an affirmation must still flow to
    // the model to interpret which branch it answers — it must NOT auto-stage a review mark.
    var session = ReviewSession.previewStageA()
    session.subStep = .clarifying
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "Which part should I keep?",
        clarifyingQuestion: "Which part should I keep?"
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("looks good", asrConfidence: 1)

    XCTAssertFalse(output.operations.contains(.markProjectReviewed))
    XCTAssertNotEqual(output.flowSignal, .advance)
    XCTAssertTrue(output.spokenReply.contains("Which part should I keep?"))
  }

  func testDropProjectNotBlockedByPriorProjectStatusOnReusedRef() async throws {
    // Regression: the focus ref "P1" is reused for whatever project is current as the walk advances.
    // A staged status change on an earlier project (Project A, closed Done) must not alias onto the
    // current project (Project B) and block dropping it. The terminal-conflict guard disambiguates
    // by stable targetID.
    let session = ReviewSession(
      stage: .projectWalk,
      focusIndex: 1,
      focusObjects: [
        .project(ProjectSnapshot(id: "p_a", name: "Project A", remainingTaskCount: 0)),
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Project B",
            remainingTaskCount: 1,
            tasks: [TaskSnapshot(id: "t_b1", name: "Do the B thing")]
          )
        )
      ],
      stagedOperations: [
        StagedOperation(
          ref: "S1",
          kind: .setProjectStatus,
          targetRef: "P1",
          targetID: "p_a",
          targetKind: .project,
          status: .done,
          summary: "Done",
          needsConfirmation: false,
          state: .staged
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .setProjectStatus, targetRef: "P1", status: .dropped, confidence: 0.98)
        ],
        flowSignal: .stay,
        spokenReply: "Dropping this project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertFalse(output.spokenReply.contains("already has a staged status change"))
    let droppedB = output.snapshot.stagedOperations.first {
      $0.kind == .setProjectStatus && $0.status == .dropped && $0.targetID == "p_b"
    }
    XCTAssertNotNil(droppedB, "Drop on Project B should stage, not be blocked by Project A's staged Done")
    // Project A's earlier Done is untouched.
    XCTAssertNotNil(output.snapshot.stagedOperations.first { $0.ref == "S1" && $0.status == .done })
  }

  func testGuardrailClampsAdvanceDespitePriorProjectCloseOnReusedRef() async throws {
    // The stay-guardrail exemption "staged ops close the current focus" must disambiguate by
    // stable targetID, like the terminal-conflict guard. An earlier project's staged close
    // (targetRef "P1", reused by the current focus) must not exempt an over-eager model
    // .advance on the CURRENT project.
    let session = ReviewSession(
      stage: .projectWalk,
      focusIndex: 1,
      focusObjects: [
        .project(ProjectSnapshot(id: "p_a", name: "Project A", remainingTaskCount: 0)),
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Project B",
            remainingTaskCount: 1,
            tasks: [TaskSnapshot(id: "t_b1", name: "Do the B thing")]
          )
        )
      ],
      stagedOperations: [
        StagedOperation(
          ref: "S1",
          kind: .setProjectStatus,
          targetRef: "P1",
          targetID: "p_a",
          targetKind: .project,
          status: .done,
          summary: "Done",
          needsConfirmation: false,
          state: .staged
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Call the vendor about pricing", confidence: 0.97)
        ],
        flowSignal: .advance,
        spokenReply: "Added that. Moving on.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("add a task to call the vendor about pricing", asrConfidence: 1)

    XCTAssertNotEqual(output.flowSignal, .advance, "Project A's staged Done must not exempt an advance on Project B")
    XCTAssertFalse(output.operations.contains(.markProjectReviewed))
    XCTAssertEqual(output.snapshot.focus.project?.name, "Project B")
  }

  func testCompoundAdvancePhrasingExemptsGuardrail() async throws {
    // The immediacy rule: staging work AND asking to move on in the same breath must advance in
    // one turn. "keep going" / "what's next" style phrasings count as explicit advance requests.
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Project B",
            remainingTaskCount: 1,
            tasks: [TaskSnapshot(id: "t_b1", name: "Do the B thing")]
          )
        ),
        .project(ProjectSnapshot(id: "p_c", name: "Project C", remainingTaskCount: 0))
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Email the vendor", confidence: 0.97)
        ],
        flowSignal: .advance,
        spokenReply: "Staged. Next up.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store, deterministicPolicyMode: .disabled)

    let output = try await engine.submitText("stage an email to the vendor, then keep going", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .advance, "An explicit compound advance request must not be clamped")
  }

  func testTaskSomedayMoveDoesNotAutoAdvanceProjectReview() async throws {
    // A task-level Someday move is a tweak to the project's contents, not a review verdict.
    // It must not satisfy the review-decision auto-advance and stamp markProjectReviewed.
    // Deterministic policy is disabled here to exercise the MODEL path: the deterministic
    // Someday guard has its own interpretation (it re-targets ambiguous phrasing at the
    // project, which then advances legitimately as a project-level review decision).
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Project B",
            remainingTaskCount: 2,
            tasks: [
              TaskSnapshot(id: "t_b1", name: "Do the B thing"),
              TaskSnapshot(id: "t_b2", name: "Ship the B thing")
            ]
          )
        ),
        .project(ProjectSnapshot(id: "p_c", name: "Project C", remainingTaskCount: 0))
      ]
    )
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .moveToSomeday, targetRef: "T1", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Moved that action to Someday.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store, deterministicPolicyMode: .disabled)

    let output = try await engine.submitText("move that first action to someday", asrConfidence: 1)

    XCTAssertNotEqual(output.flowSignal, .advance, "Task-level Someday must not force-advance the project")
    XCTAssertFalse(output.operations.contains(.markProjectReviewed))
    XCTAssertEqual(output.snapshot.focus.project?.name, "Project B")
  }

  func testMoveOnFromInboxAdvancesWithoutReviewMarkOrBrainCall() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Clarify hotel receipt")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("move on", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(output.snapshot.stage, .stageCommitGate)
    XCTAssertFalse(output.spokenReply.contains("Review mark"))
    XCTAssertTrue(output.spokenReply.contains("Ready to review the staged changes before I commit anything?"))
  }

  func testUnsafeReviewMarkClaimIsSanitizedWhileAdvancing() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markProjectReviewed, targetRef: "P1", confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Marked this reviewed. Moving on.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("looks current", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.operations, [.markProjectReviewed])
    XCTAssertEqual(output.snapshot.stagedOperations.last?.kind, .markProjectReviewed)
    XCTAssertEqual(output.snapshot.stagedOperations.last?.targetName, "Pith installed-app trust repair")
    XCTAssertFalse(output.spokenReply.contains("Marked"))
    XCTAssertFalse(output.spokenReply.contains("clarification"))
    XCTAssertEqual(
      output.spokenReply,
      "Review mark is staged. Turf Review native queue and Pencil annotations is next. Keep, update, complete, or drop the current action?"
    )
  }

  func testAdvanceQuestionChallengesVagueExistingActionBeforeRecentCompletions() async throws {
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(ProjectSnapshot(id: "p_a", name: "Project A", remainingTaskCount: 1)),
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Launch PLUME in the app store",
            remainingTaskCount: 1,
            tasks: [
              TaskSnapshot(id: "t_b1", name: "Launch PLUME in the app store")
            ],
            recentlyCompletedTasks: [
              TaskSnapshot(id: "tc_b1", name: "Brainstorm with Benji: what else do we need to do to launch BC in the AS", completed: true)
            ]
          )
        )
      ]
    )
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

    XCTAssertEqual(output.snapshot.focus.project?.name, "Launch PLUME in the app store")
    XCTAssertFalse(output.spokenReply.contains("Recently completed"))
    XCTAssertEqual(
      output.spokenReply,
      "Review mark is staged. Launch PLUME in the app store is next. \"Launch PLUME in the app store\" is too broad. First visible step?"
    )
  }

  func testAdvanceQuestionUsesStaleTaskMetadata() async throws {
    let oldActionDate = Date(timeIntervalSinceNow: -9 * 24 * 60 * 60)
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(ProjectSnapshot(id: "p_a", name: "Project A", remainingTaskCount: 1)),
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Project B",
            remainingTaskCount: 1,
            tasks: [
              TaskSnapshot(id: "t_b1", name: "Email Priya for notes", added: oldActionDate)
            ]
          )
        )
      ]
    )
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

    XCTAssertTrue(output.spokenReply.contains("Project B is next."))
    XCTAssertTrue(output.spokenReply.contains("\"Email Priya for notes\" has been sitting"))
    XCTAssertTrue(output.spokenReply.contains("Keep, update, complete, or drop it?"))
  }

  func testRecurringTemplateAgeDoesNotTriggerStaleKickoff() async throws {
    let oldTemplateDate = Date(timeIntervalSinceNow: -120 * 24 * 60 * 60)
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(ProjectSnapshot(id: "p_a", name: "Project A", remainingTaskCount: 1)),
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Medication",
            remainingTaskCount: 1,
            tasks: [
              TaskSnapshot(
                id: "t_b1",
                name: "Pack pills",
                added: oldTemplateDate,
                recurrenceRule: "every day",
                recurrenceTemplateDate: oldTemplateDate
              )
            ]
          )
        )
      ]
    )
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

    XCTAssertTrue(output.spokenReply.contains("Medication is next."))
    XCTAssertFalse(output.spokenReply.contains("has been sitting"), output.spokenReply)
    XCTAssertTrue(output.spokenReply.contains("\"Pack pills\" looks like a two-minute action."))
  }

  func testRecurringOldActiveInstanceStillGetsStaleKickoff() async throws {
    let oldTemplateDate = Date(timeIntervalSinceNow: -120 * 24 * 60 * 60)
    let oldInstanceDate = Date(timeIntervalSinceNow: -10 * 24 * 60 * 60)
    let session = ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .project(ProjectSnapshot(id: "p_a", name: "Project A", remainingTaskCount: 1)),
        .project(
          ProjectSnapshot(
            id: "p_b",
            name: "Medication",
            remainingTaskCount: 1,
            tasks: [
              TaskSnapshot(
                id: "t_b1",
                name: "Check repeat prescription status",
                added: oldTemplateDate,
                recurrenceRule: "every month",
                recurrenceTemplateDate: oldTemplateDate,
                recurrenceInstanceDate: oldInstanceDate
              )
            ]
          )
        )
      ]
    )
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

    XCTAssertTrue(output.spokenReply.contains("Medication is next."))
    XCTAssertTrue(output.spokenReply.contains("\"Check repeat prescription status\" has been sitting"))
    XCTAssertTrue(output.spokenReply.contains("Keep it as the next action, update it, complete it, or drop it?"))
  }

  func testConfirmationRequiredMoveGetsConfirmationQuestion() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .onHold,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to put that on hold.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("put it on hold", asrConfidence: 1)

    XCTAssertEqual(output.spokenReply, "Ready to put that on hold. Should I stage that?")
    XCTAssertEqual(output.snapshot.subStep, .confirming)
  }

  func testPendingConfirmationRewritesPrematureStagedSpeech() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let deferDate = try XCTUnwrap(Self.date("2027-03-01"))
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .onHold,
            confidence: 0.9
          ),
          OperationProposal(
            op: .setDeferDate,
            targetRef: "P1",
            date: deferDate,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged the hold and defer date.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("put it on hold until spring", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.setProjectStatus, .setDeferDate])
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(
      output.spokenReply,
      "Ready to put Pith installed-app trust repair on hold until 2027-03-01. Should I stage that?"
    )
  }

  func testDroppedProjectStatusRequiresInlineConfirmation() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Ready to drop this project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.setProjectStatus])
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.status, .dropped)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.spokenReply, "Ready to drop this project. Should I stage that?")
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
  }

  func testYesConfirmsPendingProjectStatusAndAdvancesWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "yes" {
        XCTFail("Confirmation yes should not call the LLM brain.")
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close this project as done because it is not viable now.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("close this as done", asrConfidence: 1)

    let output = try await engine.submitText("yes", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .setProjectStatus)
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
    XCTAssertEqual(
      output.spokenReply,
      "Staged that for the commit gate. Turf Review native queue and Pencil annotations is next. Current action: \"Run simulator queue proof for pending decisions\". Keep it, update it, complete it, or drop it?"
    )
  }

  func testAlreadySaidYesDuringPendingProjectStatusUsesModelConfirmPending() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .advance,
          clarifyingQuestion: nil
        )
      ]
    )
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("close this as done", asrConfidence: 1)

    let output = try await engine.submitText("ive already said yes", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation })
  }

  func testNegatedStatusPhraseDoesNotConfirmPendingProjectStatus() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "it's not done yet" {
        return SubmitTurnResult(
          operations: [],
          flowSignal: .stay,
          spokenReply: "I still need a clear yes or no on the staged project status.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close this project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("close this as done", asrConfidence: 1)

    let output = try await engine.submitText("it's not done yet", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.state == .staged })
    XCTAssertEqual(output.snapshot.subStep, .confirming)
  }

  func testPriorConfirmationNegationsDoNotConfirmPendingProjectStatus() async throws {
    for phrase in [
      "I didn't say yes",
      "I never said yes",
      "actually I said yes instead",
      "I said yes to the action",
      "I said yes to the action, not the project",
      "I said yes to the action, not to the project",
      "I said yes to the action, not for the project",
      "never drop the project, put it on hold",
      "I said yesterday that this was blocked"
    ] {
      let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [],
            flowSignal: .stay,
            spokenReply: "I still need a clear yes or no on the staged project status.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [], phrase)
      XCTAssertNotEqual(output.flowSignal, .advance, phrase)
      XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair", phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.state == .staged }, phrase)
      XCTAssertEqual(output.snapshot.subStep, .confirming, phrase)
    }
  }

  func testPriorConfirmationReversalRetractsInsteadOfConfirmingPendingProjectStatus() async throws {
    for phrase in ["I said yes but scratch that", "I said yes but cancel that"] {
      let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95)
            ],
            flowSignal: .stay,
            spokenReply: "Removed that from the staged changes.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertNotEqual(output.flowSignal, .advance, phrase)
      XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair", phrase)
      XCTAssertTrue(output.snapshot.stagedOperations.isEmpty, phrase)
      XCTAssertEqual(output.snapshot.subStep, .awaitingDecision, phrase)
    }
  }

  func testNegatedConfirmationRetractionDoesNotRetractPendingProjectStatus() async throws {
    for phrase in [
      "I don't want to cancel that",
      "do not scratch that, yes",
      "I didn't say scratch that",
      "I didn’t say undo that",
      "I haven't said retract that"
    ] {
      let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [],
            flowSignal: .stay,
            spokenReply: "I still need a clear yes or no on the staged project status.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [], phrase)
      XCTAssertEqual(output.flowSignal, .clarify, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.count, 1, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .setProjectStatus, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertEqual(output.snapshot.subStep, .confirming, phrase)
    }
  }

  func testDropThisProjectDuringPendingProjectConfirmationTargetsProjectStatusNotTask() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "drop this project." {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S2", confidence: 0.95),
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .dropped,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged project decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close the action and project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("it's complete. let's move on", asrConfidence: 1)

    let output = try await engine.submitText("drop this project.", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    XCTAssertEqual(output.affectedStagedRefs.count, 2)
    XCTAssertEqual(output.snapshot.stagedOperations[0].kind, .markTaskDone)
    XCTAssertEqual(output.snapshot.stagedOperations[0].state, .staged)
    let activeProjectStatuses = output.snapshot.stagedOperations.filter { operation in
      operation.kind == .setProjectStatus && operation.targetRef == "P1"
    }
    XCTAssertEqual(activeProjectStatuses.count, 1)
    let replacement = try XCTUnwrap(activeProjectStatuses.first)
    XCTAssertEqual(replacement.kind, .setProjectStatus)
    XCTAssertEqual(replacement.targetRef, "P1")
    XCTAssertEqual(replacement.targetKind, .project)
    XCTAssertEqual(replacement.status, .dropped)
    XCTAssertEqual(replacement.state, .pendingConfirmation)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testLeadingNoProjectReplacementDuringPendingProjectConfirmationTargetsProjectStatus() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "No, drop this project." {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S2", confidence: 0.95),
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .dropped,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged project decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close the action and project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("it's complete. let's move on", asrConfidence: 1)

    let output = try await engine.submitText("No, drop this project.", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    let replacement = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(replacement.targetKind, .project)
    XCTAssertEqual(replacement.status, .dropped)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testDropItDuringPendingProjectConfirmationTargetsProjectStatusNotTask() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "drop it" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S2", confidence: 0.95),
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .dropped,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged project decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close the action and project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("it's complete. let's move on", asrConfidence: 1)

    let output = try await engine.submitText("drop it", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    XCTAssertEqual(output.affectedStagedRefs.count, 2)
    XCTAssertEqual(output.snapshot.stagedOperations[0].kind, .markTaskDone)
    let activeProjectStatuses = output.snapshot.stagedOperations.filter { operation in
      operation.kind == .setProjectStatus && operation.targetRef == "P1"
    }
    XCTAssertEqual(activeProjectStatuses.count, 1)
    let replacement = try XCTUnwrap(activeProjectStatuses.first)
    XCTAssertEqual(replacement.targetKind, .project)
    XCTAssertEqual(replacement.status, .dropped)
    XCTAssertEqual(replacement.state, .pendingConfirmation)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testRichPendingProjectDropUsesModelSelectedPendingProjectRef() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .setProjectStatus)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.targetRef, "P1")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
  }

  func testNegatedPronounDropDuringPendingProjectConfirmationDoesNotStageTaskDrop() async throws {
    for phrase in ["never drop it", "not drop it", "cannot drop it", "I didn't say drop it"] {
      let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [],
            flowSignal: .stay,
            spokenReply: "I still need a clear yes or no on the staged project status.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [], phrase)
      XCTAssertEqual(output.flowSignal, .clarify, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.count, 1, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .setProjectStatus, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.targetRef, "P1", phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .dropTask
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
      XCTAssertEqual(output.snapshot.subStep, .confirming, phrase)
    }
  }

  func testNegatedDropWordingDoesNotConfirmPendingProjectDrop() async throws {
    for phrase in [
      "I dont think we should drop it",
      "I dont think I need to drop it",
      "I don't think I should drop it",
      "I don’t think I need to drop it",
      "I dont think this project should be dropped",
      "I dont think this project needs to be dropped",
      "I dont think I need to delete it",
      "we dont need to drop it",
      "we should not drop it",
      "we shouldn't drop it",
      "we shouldn’t drop it"
    ] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .setProjectStatus,
          targetRef: "P1",
          targetID: "p_91",
          targetName: "Pith installed-app trust repair",
          targetKind: .project,
          status: .dropped,
          summary: "Drop project",
          needsConfirmation: true,
          confidence: 0.9,
          state: .pendingConfirmation
        )
      ]
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        XCTAssertEqual(context.utterance, phrase)
        return SubmitTurnResult(
          operations: [],
          flowSignal: .stay,
          spokenReply: "I still need a clear yes or no on the staged project status.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [], phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.count, 1, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .setProjectStatus, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.targetRef, "P1", phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.status, .dropped, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertEqual(output.snapshot.subStep, .confirming, phrase)
    }
  }

  func testDropThisProjectWithIncidentalActionTextStillTargetsProjectStatus() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "drop this project, no further action" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S2", confidence: 0.95),
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .dropped,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged project decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close the action and project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("it's complete. let's move on", asrConfidence: 1)

    let output = try await engine.submitText("drop this project, no further action", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    XCTAssertEqual(output.affectedStagedRefs.count, 2)
    let activeProjectStatuses = output.snapshot.stagedOperations.filter { operation in
      operation.kind == .setProjectStatus && operation.targetRef == "P1"
    }
    XCTAssertEqual(activeProjectStatuses.count, 1)
    let replacement = try XCTUnwrap(activeProjectStatuses.first)
    XCTAssertEqual(replacement.targetKind, .project)
    XCTAssertEqual(replacement.status, .dropped)
    XCTAssertEqual(replacement.state, .pendingConfirmation)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testNegatedDescriptionDoesNotBlockPendingProjectDropReplacement() async throws {
    for phrase in ["this is not needed, drop it", "not important, drop this project"] {
      let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
              OperationProposal(
                op: .setProjectStatus,
                targetRef: "P1",
                status: .dropped,
                needsConfirmation: true,
                confidence: 0.9
              )
            ],
            flowSignal: .stay,
            spokenReply: "Updated the staged project decision.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus], phrase)
      XCTAssertEqual(output.affectedStagedRefs.count, 2, phrase)
      let activeProjectStatuses = output.snapshot.stagedOperations.filter { operation in
        operation.kind == .setProjectStatus && operation.targetRef == "P1"
      }
      XCTAssertEqual(activeProjectStatuses.count, 1, phrase)
      let replacement = try XCTUnwrap(activeProjectStatuses.first, phrase)
      XCTAssertEqual(replacement.targetKind, .project, phrase)
      XCTAssertEqual(replacement.status, .dropped, phrase)
      XCTAssertEqual(replacement.state, .pendingConfirmation, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .dropTask
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testNextActionLanguageDuringPendingProjectConfirmationTargetsTaskDrop() async throws {
    for phrase in [
      "remove this next action",
      "remove this action item",
      "remove this next action from this project",
      "remove this project's next action",
      "dont keep this task, drop it",
      "don't keep this action, drop it"
    ] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
              OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
            ],
            flowSignal: .stay,
            spokenReply: "Updated the staged task decision.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .dropTask], phrase)
      XCTAssertEqual(output.affectedStagedRefs.count, 2, phrase)
      let activeTaskReplacements = output.snapshot.stagedOperations.filter { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
      XCTAssertEqual(activeTaskReplacements.count, 1, phrase)
      let replacement = try XCTUnwrap(activeTaskReplacements.first, phrase)
      XCTAssertEqual(replacement.targetKind, .task, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .setProjectStatus
            && operation.targetRef == "P1"
            && operation.status == .dropped
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testExplicitProjectReplacementWinsOverIncidentalNextActionText() async throws {
    struct Case {
      let phrase: String
      let expectedOperation: OperationKind
      let expectedStatus: ProjectStatus?
    }

    for testCase in [
      Case(
        phrase: "drop this project, the next action is not needed",
        expectedOperation: .setProjectStatus,
        expectedStatus: .dropped
      ),
      Case(
        phrase: "there is no next action, move this project to someday",
        expectedOperation: .moveToSomeday,
        expectedStatus: nil
      )
    ] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == testCase.phrase {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
              OperationProposal(
                op: testCase.expectedOperation,
                targetRef: "P1",
                status: testCase.expectedStatus,
                needsConfirmation: true,
                confidence: 0.9
              )
            ],
            flowSignal: .stay,
            spokenReply: "Updated the staged project decision.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(testCase.phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, testCase.expectedOperation], testCase.phrase)
      XCTAssertEqual(output.affectedStagedRefs.count, 2, testCase.phrase)
      let projectReplacements = output.snapshot.stagedOperations.filter { operation in
        operation.kind == testCase.expectedOperation
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
      XCTAssertEqual(projectReplacements.count, 1, testCase.phrase)
      let replacement = try XCTUnwrap(projectReplacements.first, testCase.phrase)
      XCTAssertEqual(replacement.targetKind, .project, testCase.phrase)
      XCTAssertEqual(replacement.status, testCase.expectedStatus, testCase.phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          (operation.kind == .dropTask || operation.kind == .moveToSomeday)
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        testCase.phrase
      )
    }
  }

  func testTaskCorrectionDoesNotConfirmPendingProjectDrop() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "remove this next action from this project" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged task decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop this project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("drop this project", asrConfidence: 1)

    let output = try await engine.submitText("remove this next action from this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .dropTask])
    let taskDrop = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(taskDrop.targetKind, .task)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.status == .dropped
          && operation.state != .retracted
      }
    )
  }

  func testProjectCorrectionDoesNotConfirmPendingTaskDrop() async throws {
    for phrase in [
      "drop this project",
      "dont keep this project, drop it",
      "don't keep this project, drop it",
      "this project is not needed, drop it",
      "this project should be dropped",
      "this project needs to be dropped"
    ] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: "S1", confidence: 1),
              OperationProposal(
                op: .setProjectStatus,
                targetRef: "P1",
                status: .dropped,
                needsConfirmation: true,
                confidence: 0.9
              )
            ],
            flowSignal: .stay,
            spokenReply: "Updated the staged decision.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Ready to drop this action.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("drop this action", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus], phrase)
      let projectDrop = try XCTUnwrap(
        output.snapshot.stagedOperations.first { operation in
          operation.kind == .setProjectStatus
            && operation.targetRef == "P1"
            && operation.state != .retracted
        },
        phrase
      )
      XCTAssertEqual(projectDrop.targetKind, .project, phrase)
      XCTAssertEqual(projectDrop.status, .dropped, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .dropTask
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testProjectCorrectionRetractsProjectPendingWhenTaskPendingIsLatest() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .done,
        summary: "Mark project done",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.status == .done
          && operation.state != .retracted
      }
    )
    let activeProjectStatuses = output.snapshot.stagedOperations.filter { operation in
      operation.kind == .setProjectStatus
        && operation.targetRef == "P1"
        && operation.state != .retracted
    }
    XCTAssertEqual(activeProjectStatuses.count, 1)
    XCTAssertEqual(activeProjectStatuses.first?.status, .dropped)
    XCTAssertEqual(activeProjectStatuses.first?.targetKind, .project)
  }

  func testModelSelectedProjectPendingRefDoesNotStagePendingTaskConfirmation() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
  }

  func testModelSelectedTaskPendingRefDoesNotStagePendingProjectConfirmation() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S2", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this action", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .staged)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.flowSignal, .stay)
  }

  func testModelSelectedTaskDropPendingRefOnlyStagesThatPendingTaskDrop() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      let secondTask = TaskSnapshot(id: "t_2", name: "Run second proof")
      project.tasks = [currentTask, secondTask]
      project.remainingTaskCount = 2
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop first task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T2",
        targetID: "t_2",
        targetName: "Run second proof",
        targetKind: .task,
        summary: "Drop second task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this action", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
  }

  func testModelSelectedTaskSomedayPendingRefOnlyStagesThatPendingTaskSomeday() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      let secondTask = TaskSnapshot(id: "t_2", name: "Run second proof")
      project.tasks = [currentTask, secondTask]
      project.remainingTaskCount = 2
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Move first task to Someday",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .moveToSomeday,
        targetRef: "T2",
        targetID: "t_2",
        targetName: "Run second proof",
        targetKind: .task,
        summary: "Move second task to Someday",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this action to someday", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
  }

  func testAllTaskDropConfirmationUsesOneModelPendingDecisionPerStagedRef() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      let secondTask = TaskSnapshot(id: "t_2", name: "Run second proof")
      project.tasks = [currentTask, secondTask]
      project.remainingTaskCount = 2
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop first task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T2",
        targetID: "t_2",
        targetName: "Run second proof",
        targetKind: .task,
        summary: "Drop second task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95),
          OperationProposal(op: .confirmPending, targetRef: "S2", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decisions.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop all open actions", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.confirmPending, .confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1", "S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .staged)
    XCTAssertEqual(output.snapshot.subStep, .awaitingDecision)
  }

  func testResolvingRemainingPendingConfirmationAdvancesWhenProjectCloseAlreadyStaged() async throws {
    for phrase in ["yes", "no"] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .setProjectStatus,
          targetRef: "P1",
          targetID: "p_91",
          targetName: "Pith installed-app trust repair",
          targetKind: .project,
          status: .dropped,
          summary: "Drop project",
          needsConfirmation: true,
          confidence: 0.9,
          state: .staged
        ),
        StagedOperation(
          ref: "S2",
          kind: .dropTask,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Drop task",
          needsConfirmation: true,
          confidence: 0.9,
          state: .pendingConfirmation
        )
      ]
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { _ in
        SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: "S1", confidence: 1),
            OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged decision.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(session: session, brain: brain, store: store)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.flowSignal, .advance, phrase)
      XCTAssertEqual(output.affectedStagedRefs, ["S2"], phrase)
      XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations", phrase)
      XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.state == .pendingConfirmation }, phrase)
      XCTAssertEqual(
        output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state,
        .staged,
        phrase
      )
    }
  }

  func testAcceptingProjectClosingConfirmationKeepsFocusPinnedWithUnrelatedPendingTaskRemaining() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .advance,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
  }

  func testAcceptingProjectSomedayConfirmationKeepsFocusPinnedWithUnrelatedPendingTaskRemaining() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move project to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .advance,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this project to someday", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
  }

  func testAcceptingProjectClosingConfirmationAdvancesWithOnlyRemainingProjectSomedayPending() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move project to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .advance,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
  }

  func testTaskCorrectionRetractsTaskPendingWhenProjectPendingIsLatest() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Move task to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .done,
        summary: "Mark project done",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged task decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("remove this action", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .dropTask])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    let taskDrop = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(taskDrop.targetKind, .task)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testLeadingNoProjectReplacementDuringPendingTaskConfirmationTargetsProjectStatus() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "No, drop this project" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .dropped,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged project decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop this action.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("drop this action", asrConfidence: 1)

    let output = try await engine.submitText("No, drop this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    let projectDrop = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(projectDrop.targetKind, .project)
    XCTAssertEqual(projectDrop.status, .dropped)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testNegatedKeepProjectDropCorrectionReplacesPendingProjectCompletion() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .done,
        summary: "Mark project done",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged project decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("dont keep this, drop it", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    let projectDrop = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.status == .dropped
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(projectDrop.targetKind, .project)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.status == .done
          && operation.state != .retracted
      }
    )
  }

  func testProjectSomedayCorrectionReplacesPendingTaskSomeday() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Move to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
        SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 1),
            OperationProposal(op: .moveToSomeday, targetRef: "P1", needsConfirmation: true, confidence: 0.9)
          ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this project to someday", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday])
    let projectMove = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(projectMove.targetKind, .project)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testRichPendingProjectSomedayUsesModelSelectedPendingProjectRef() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this project to someday", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .moveToSomeday)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.targetRef, "P1")
    XCTAssertEqual(output.snapshot.stagedOperations.first?.targetKind, .project)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testProjectDropCorrectionReplacesPendingProjectSomeday() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged project decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    let projectDrop = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.status == .dropped
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(projectDrop.targetKind, .project)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
    )
  }

  func testTaskDropCorrectionReplacesPendingTaskSomeday() async throws {
    for phrase in ["drop this task", "No, drop it", "dont keep this, drop it"] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .moveToSomeday,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Move to Someday/Maybe",
          needsConfirmation: true,
          confidence: 0.9,
          state: .pendingConfirmation
        )
      ]
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { _ in
        SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 1),
            OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged decision.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .dropTask], phrase)
      let taskDrop = try XCTUnwrap(
        output.snapshot.stagedOperations.first { operation in
          operation.kind == .dropTask
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
      XCTAssertEqual(taskDrop.targetKind, .task, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .moveToSomeday
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testTaskSomedayCorrectionReplacesPendingProjectSomeday() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move to Someday/Maybe",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .declinePending, targetRef: "S1", confidence: 1),
          OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this next action for this project to someday", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday])
    let taskMove = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(taskMove.targetKind, .task)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
    )
  }

  func testParkShelveTaskCorrectionReplacesPendingProjectSomeday() async throws {
    for phrase in ["park this action", "shelve this task"] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .moveToSomeday,
          targetRef: "P1",
          targetID: "p_91",
          targetName: "Pith installed-app trust repair",
          targetKind: .project,
          summary: "Move to Someday/Maybe",
          needsConfirmation: true,
          confidence: 0.9,
          state: .pendingConfirmation
        )
      ]
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { _ in
        SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 1),
            OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged decision.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday], phrase)
      let taskMove = try XCTUnwrap(
        output.snapshot.stagedOperations.first { operation in
          operation.kind == .moveToSomeday
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
      XCTAssertEqual(taskMove.targetKind, .task, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .moveToSomeday
            && operation.targetRef == "P1"
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testPriorConfirmationProjectReplacementDoesNotConfirmPendingTaskDrop() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        confidence: 0.9,
        state: .pendingConfirmation
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Updated the staged project decision.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("ive already said yes drop this project", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .setProjectStatus])
    let projectDrop = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .setProjectStatus
          && operation.targetRef == "P1"
          && operation.status == .dropped
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(projectDrop.targetKind, .project)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .dropTask
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testTaskSomedayCorrectionWithContextualProjectTargetsTask() async throws {
    for phrase in [
      "move this next action for this project to someday",
      "move this action for this project to someday",
      "move this task for this project to someday",
      "put this task on someday",
      "put the action on someday"
    ] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == phrase {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
              OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
            ],
            flowSignal: .stay,
            spokenReply: "Updated the staged task decision.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .done,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Ready to close this project as done.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )
      _ = try await engine.submitText("close this as done", asrConfidence: 1)

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday], phrase)
      let taskMove = try XCTUnwrap(
        output.snapshot.stagedOperations.first { operation in
          operation.kind == .moveToSomeday
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
      XCTAssertEqual(taskMove.targetKind, .task, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .moveToSomeday
            && operation.targetRef == "P1"
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testProjectWalkParkActionPolicyKeepsTaskSomedayTarget() async throws {
    var session = ReviewSession.previewStageA()
    if var project = session.currentFocus.project,
       let currentTask = project.tasks.first {
      project.tasks = [currentTask]
      project.remainingTaskCount = 1
      session.focusObjects[session.focusIndex] = .project(project)
    }
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      XCTAssertEqual(context.utterance, "park this action")
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .moveToSomeday, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to move this action to Someday/Maybe.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("park this action", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.moveToSomeday])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    let taskMove = try XCTUnwrap(
      output.snapshot.stagedOperations.first { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
    XCTAssertEqual(taskMove.targetKind, .task)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "P1"
          && operation.state != .retracted
      }
    )
  }

  func testTaskSomedayCorrectionReplacesPendingTaskDrop() async throws {
    for phrase in ["move this task to someday", "put this task on someday"] {
      var session = ReviewSession.previewStageA()
      if var project = session.currentFocus.project,
         let currentTask = project.tasks.first {
        project.tasks = [currentTask]
        project.remainingTaskCount = 1
        session.focusObjects[session.focusIndex] = .project(project)
      }
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .dropTask,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Drop task",
          needsConfirmation: true,
          confidence: 0.9,
          state: .pendingConfirmation
        )
      ]
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { _ in
        SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged task decision.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)

      XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday], phrase)
      let taskMove = try XCTUnwrap(
        output.snapshot.stagedOperations.first { operation in
          operation.kind == .moveToSomeday
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
      XCTAssertEqual(taskMove.targetKind, .task, phrase)
      XCTAssertFalse(
        output.snapshot.stagedOperations.contains { operation in
          operation.kind == .dropTask
            && operation.targetRef == "T1"
            && operation.state != .retracted
        },
        phrase
      )
    }
  }

  func testSomedayDuringPendingProjectConfirmationTargetsProjectNotTask() async throws {
    let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        if context.utterance == "move this project to someday" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S2", confidence: 0.95),
            OperationProposal(op: .moveToSomeday, targetRef: "P1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Updated the staged project decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close the action and project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    _ = try await engine.submitText("it's complete. let's move on", asrConfidence: 1)

    let output = try await engine.submitText("move this project to someday", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday])
    XCTAssertEqual(output.affectedStagedRefs.count, 2)
    XCTAssertEqual(output.snapshot.stagedOperations[0].kind, .markTaskDone)
    XCTAssertEqual(output.snapshot.stagedOperations[0].state, .staged)
    let activeSomedayMoves = output.snapshot.stagedOperations.filter { operation in
      operation.kind == .moveToSomeday && operation.targetRef == "P1"
    }
    XCTAssertEqual(activeSomedayMoves.count, 1)
    let replacement = try XCTUnwrap(activeSomedayMoves.first)
    XCTAssertEqual(replacement.targetKind, .project)
    XCTAssertEqual(replacement.state, .pendingConfirmation)
    XCTAssertFalse(
      output.snapshot.stagedOperations.contains { operation in
        operation.kind == .moveToSomeday
          && operation.targetRef == "T1"
          && operation.state != .retracted
      }
    )
  }

  func testConflictingTaskTerminalOperationClarifiesInsteadOfStaging() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "drop it" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Ready to drop that action.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Marked complete.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("complete it", asrConfidence: 1)

    let output = try await engine.submitText("drop it", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .markTaskDone)
    XCTAssertEqual(output.snapshot.subStep, .clarifying)
    XCTAssertEqual(
      output.spokenReply,
      "That action already has a staged completion. Retract it before dropping the action."
    )
  }

  func testReverseConflictingTaskTerminalOperationClarifiesInsteadOfStaging() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "complete it" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Marked complete.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop that action.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("drop it", asrConfidence: 1)

    let output = try await engine.submitText("complete it", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .dropTask)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.subStep, .confirming)

    let declined = try await engine.submitText("no", asrConfidence: 1)

    XCTAssertEqual(declined.operations, [.dropTask])
    XCTAssertEqual(declined.flowSignal, .stay)
    XCTAssertTrue(declined.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(declined.snapshot.subStep, .awaitingDecision)
  }

  func testTerminalConflictDoesNotAliasEarlierDroppedItemOntoCurrentFocus() async throws {
    // Live-session reproduction (8A5AA156): an earlier inbox item was dropped while it was the
    // current focus (ref "T1"). After focus advanced, "purge files" became "T1" too, and asking to
    // mark it complete looped forever on "That action already has a staged drop." The staged drop
    // targets a DIFFERENT external id, so the terminal-conflict guard must not block by reused ref.
    var session = ReviewSession.previewStageA()
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_earlier_dropped_item",
        targetName: "pick out gifts and plans",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: false,
        state: .applied
      )
    ]
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Marked complete.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("mark complete", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.markTaskDone])
    XCTAssertNotEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.snapshot.stagedOperations.contains { $0.kind == .markTaskDone && $0.state != .retracted })
    XCTAssertFalse(
      output.spokenReply.localizedCaseInsensitiveContains("already has a staged drop")
    )
  }

  func testSomedayConflictsWithStagedTaskCompletion() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "move this task to someday" {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Ready to move that action to Someday/Maybe.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Marked complete.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("complete it", asrConfidence: 1)

    let output = try await engine.submitText("move this task to someday", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .markTaskDone)
    XCTAssertEqual(output.snapshot.subStep, .clarifying)
    XCTAssertEqual(
      output.spokenReply,
      "That action already has a staged completion. Retract it before moving the action to Someday/Maybe."
    )
  }

  func testSingleTurnConflictingTaskTerminalOperationsClarifyWithoutStagingEitherOperation() async throws {
    let cases: [(String, [OperationProposal], String)] = [
      (
        "complete and drop it",
        [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        "That action already has a staged completion. Retract it before dropping the action."
      ),
      (
        "drop and complete it",
        [
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        "That action already has a staged drop. Retract it before marking the action complete."
      ),
      (
        "complete and move this task to someday",
        [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        "That action already has a staged completion. Retract it before moving the action to Someday/Maybe."
      ),
      (
        "move this task to someday and drop this task",
        [
          OperationProposal(op: .moveToSomeday, targetRef: "T1", needsConfirmation: true, confidence: 0.9),
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
        ],
        "That action already has a staged Someday/Maybe move. Retract it before dropping the action."
      ),
      (
        "complete, drop, and close the project",
        [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        "That action already has a staged completion. Retract it before dropping the action."
      )
    ]

    for (utterance, proposals, expectedReply) in cases {
      let session = ReviewSession.previewStageA()
      let store = InMemorySessionStore(session: session)
      let brain = FakeLLMBrain { context in
        XCTAssertEqual(context.utterance, utterance)
        return SubmitTurnResult(
          operations: proposals,
          flowSignal: .stay,
          spokenReply: "Staged both.",
          clarifyingQuestion: nil
        )
      }
      let engine = ReviewEngine(session: session, brain: brain, store: store)

      let output = try await engine.submitText(utterance, asrConfidence: 1)

      XCTAssertEqual(output.operations, [], utterance)
      XCTAssertEqual(output.flowSignal, .clarify, utterance)
      XCTAssertTrue(output.snapshot.stagedOperations.isEmpty, utterance)
      XCTAssertEqual(output.snapshot.subStep, .clarifying, utterance)
      XCTAssertEqual(output.spokenReply, expectedReply, utterance)
    }
  }

  func testEmptyRecoveryPreservesPendingConfirmationForNextYes() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "yes" {
        XCTFail("Confirmation yes should not call the LLM brain.")
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close this project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("close this as done", asrConfidence: 1)

    let recovery = try await engine.recordRecoveryTurn(
      userUtterance: "",
      asrConfidence: 0,
      assistantReply: "I didn't catch usable speech."
    )

    XCTAssertEqual(recovery.subStep, .confirming)
    XCTAssertEqual(recovery.stagedOperations.first?.state, .pendingConfirmation)

    let output = try await engine.submitText("yes", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .advance)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Turf Review native queue and Pencil annotations")
  }

  func testNoRetractsPendingConfirmationWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "no" {
        XCTFail("Confirmation no should not call the LLM brain.")
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close this project as done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("close this as done", asrConfidence: 1)

    let output = try await engine.submitText("no", asrConfidence: 1)

    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(output.snapshot.subStep, .awaitingDecision)
    XCTAssertEqual(output.spokenReply, "Okay, I retracted that staged change. What should we do instead for Pith installed-app trust repair?")
  }

  func testVagueLookupNextActionStagesWhenModelReturnsValidOperation() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Finding the installed-app proof",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("finding the installed-app proof", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.createNextAction])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.spokenReply, "Staged that.")
    XCTAssertEqual(output.snapshot.subStep, .awaitingDecision)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.createNextAction])
  }

  func testProjectWalkVagueLookupPreflightClarifiesWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("Looking into the installed-app startup problem", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.spokenReply, "Where will you look first?")
    XCTAssertEqual(output.snapshot.subStep, .clarifying)
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
  }

  func testProjectWalkDropAllOpenActionsPreflightStagesAllVisibleTasksWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("Get rid of the other open actions. Delete them all.", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.dropTask, .dropTask, .dropTask, .dropTask])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetRef), ["T1", "T2", "T3", "T4"])
    XCTAssertTrue(output.snapshot.stagedOperations.allSatisfy { $0.kind == .dropTask && $0.state == .pendingConfirmation })
  }

  func testProjectWalkHoldUntilDatePreflightStagesStatusAndDeferDateWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "Put Pith installed-app trust repair on hold until spring",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.setProjectStatus, .setDeferDate])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.setProjectStatus, .setDeferDate])
    XCTAssertEqual(output.snapshot.stagedOperations[0].status, .onHold)
    XCTAssertEqual(output.snapshot.stagedOperations[0].state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations[1].date, Self.date("2027-03-01"))
    XCTAssertEqual(
      output.spokenReply,
      "Ready to put Pith installed-app trust repair on hold until 2027-03-01. Should I stage that?"
    )
  }

  func testProjectWalkNamedDeferDateRetractionBypassesBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText(
      "Put Pith installed-app trust repair on hold until spring",
      asrConfidence: 1
    )

    let output = try await engine.submitText("Scratch the defer date.", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S2"])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.setProjectStatus])
  }

  func testProjectWalkCompleteAndWaitingPreflightStagesWaitingActionWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "We can complete this. We are now waiting on a reply from the accountant.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.markTaskDone, .addWaitingFor])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.markTaskDone, .addWaitingFor])
    XCTAssertEqual(output.snapshot.stagedOperations[0].targetRef, "T1")
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetRef, "P1")
    XCTAssertEqual(output.snapshot.stagedOperations[1].summary, "Waiting on reply from the accountant")
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.kind == .setProjectStatus })
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.kind == .markProjectReviewed })
  }

  func testProjectWalkCompleteTaskAndProjectDonePreflightStagesStatusConfirmationWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "This action is complete, and I suppose the project is as well.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.markTaskDone, .setProjectStatus])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.snapshot.subStep, .confirming)
    XCTAssertEqual(output.snapshot.focus.project?.name, "Pith installed-app trust repair")
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.markTaskDone, .setProjectStatus])
    XCTAssertEqual(output.snapshot.stagedOperations[0].targetRef, "T1")
    XCTAssertEqual(output.snapshot.stagedOperations[0].state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations[1].targetRef, "P1")
    XCTAssertEqual(output.snapshot.stagedOperations[1].status, .done)
    XCTAssertEqual(output.snapshot.stagedOperations[1].state, .pendingConfirmation)
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.kind == .markProjectReviewed })
    XCTAssertEqual(
      output.spokenReply,
      "Ready to close Pith installed-app trust repair as done. Should I stage that?"
    )
  }

  func testProjectWalkScratchThatPreflightRetractsLatestStagedChangeWithoutBrainRoundTrip() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.utterance == "No, scratch that" {
        throw TestError.unexpectedBrainCall
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Call the installed app", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("Call the installed app", asrConfidence: 1)

    let output = try await engine.submitText("No, scratch that", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertTrue(output.snapshot.stagedOperations.allSatisfy { !$0.isActive })
    XCTAssertEqual(output.spokenReply, "Retracted the latest staged change.")
  }

  func testSpokenWriteClaimWithoutExtractedEditsClarifies() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("search logs for first coach reply", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.spokenReply, "I heard a change, but I could not stage a matching edit yet. What exactly should I change?")
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
  }

  func testModelOwnedProjectStatusWithoutUtteranceGateStaysPendingConfirmation() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .setProjectStatus, targetRef: "P1", status: .dropped, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop this.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("I feel stuck", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.setProjectStatus])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertEqual(output.spokenReply, "Ready to drop this. Should I stage that?")
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.setProjectStatus])
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
  }

  func testAgendaTagIsAppliedFromAvailableOmniFocusTags() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Ask Manon to check her purse for the installed-app proof",
            tags: ["Agendas : Manon"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("ask Manon to check her purse for the installed-app proof", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.stagedOperations.first?.appliedTags, ["Agendas : Manon"])
    XCTAssertTrue(output.spokenReply.contains("Tag Agendas Manon."))
    XCTAssertEqual(
      output.snapshot.stagedOperations.first?.exactDetailRows.first(where: { $0.label == "Tags applied" })?.value,
      "Agendas : Manon"
    )
  }

  func testDropTaskStagesPendingConfirmationWithExactTaskDetails() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .dropTask,
            targetRef: "T1",
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop that task.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("get rid of verify installed app gets the first coach reply", asrConfidence: 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    let details = Dictionary(uniqueKeysWithValues: operation.exactDetailRows.map { ($0.label, $0.value) })

    XCTAssertEqual(output.operations, [.dropTask])
    XCTAssertEqual(operation.state, .pendingConfirmation)
    XCTAssertEqual(operation.targetID, "t_1")
    XCTAssertEqual(details["Target"], "Task: Verify installed app gets the first coach reply (t_1)")
    XCTAssertEqual(details["OmniFocus action"], "Drop task")
    XCTAssertEqual(details["Dates changed"], "drop date at commit")
    XCTAssertEqual(details["Confirmation"], "required before staging commit")
  }

  func testUpdateTaskTitleStagesAgainstExistingTask() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .updateTaskTitle,
            targetRef: "T1",
            title: "Email Priya about the attendee list",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged the title update.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("email Priya instead of asking Priya", asrConfidence: 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    let details = Dictionary(uniqueKeysWithValues: operation.exactDetailRows.map { ($0.label, $0.value) })

    XCTAssertEqual(output.operations, [.updateTaskTitle])
    XCTAssertEqual(operation.kind, .updateTaskTitle)
    XCTAssertEqual(operation.targetID, "t_1")
    XCTAssertEqual(details["OmniFocus action"], "Update task title")
    XCTAssertEqual(details["Current title"], "Verify installed app gets the first coach reply")
    XCTAssertEqual(details["New title"], "Email Priya about the attendee list")
  }

  func testTaggedUpdateTaskTitleKeepsReviewFlowMoving() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .updateTaskTitle,
            targetRef: "T1",
            title: "Read the tactics website and look for ways to cut it down",
            tags: ["Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged the action update.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText(
      "I think it is to read the tactics website and probably look at a way to cut it down",
      asrConfidence: 1
    )
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)

    XCTAssertEqual(output.operations, [.updateTaskTitle])
    XCTAssertEqual(output.flowSignal, .stay)
    XCTAssertFalse(output.spokenReply.contains("Tags can only"))
    XCTAssertEqual(operation.appliedTags, ["Computer"])
    XCTAssertEqual(operation.summary, "Read the tactics website and look for ways to cut it down")
    XCTAssertFalse(output.spokenReply.contains("What should change next"))
  }

  func testReplacementCreateNextActionProposalUpdatesCurrentTaskInsteadOfDuplicating() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Email Priya about the attendee list",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("replace this with email Priya about the attendee list", asrConfidence: 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)

    XCTAssertEqual(output.operations, [.updateTaskTitle])
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(operation.kind, .updateTaskTitle)
    XCTAssertEqual(operation.targetRef, "T1")
    XCTAssertEqual(operation.targetID, "t_1")
    XCTAssertEqual(operation.targetName, "Verify installed app gets the first coach reply")
    XCTAssertEqual(operation.summary, "Email Priya about the attendee list")
  }

  func testApplyTagsStagesAgainstExistingTask() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .applyTags,
            targetRef: "T1",
            tags: ["Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged the tag update.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("tag that computer", asrConfidence: 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)

    XCTAssertEqual(output.operations, [.applyTags])
    XCTAssertEqual(operation.kind, .applyTags)
    XCTAssertEqual(operation.targetID, "t_1")
    XCTAssertEqual(operation.targetTags, ["Tools", "Computer"])
    XCTAssertEqual(operation.appliedTags, ["Computer"])
  }

  func testAddWaitingForStagesAsProjectTaskWithWaitingTag() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .addWaitingFor,
            title: "Waiting for Manon to confirm the installed-app proof",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged the waiting-for.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("waiting for Manon to confirm the installed-app proof", asrConfidence: 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)

    XCTAssertEqual(output.operations, [.addWaitingFor])
    XCTAssertEqual(operation.kind, .addWaitingFor)
    XCTAssertEqual(operation.targetRef, "P1")
    XCTAssertEqual(operation.targetID, "p_91")
    XCTAssertEqual(operation.targetKind, .project)
    XCTAssertEqual(operation.appliedTags, ["Waiting"])
    XCTAssertEqual(operation.summary, "Waiting for Manon to confirm the installed-app proof")
  }

  func testInventedTagDoesNotStageOperation() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Ask Manon to check her purse for the installed-app proof",
            tags: ["Agendas : Contractor"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("ask Manon", asrConfidence: 1)

    XCTAssertEqual(output.operations, [])
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertEqual(output.spokenReply, "Tag Agendas : Contractor is not in the OmniFocus tag list.")
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
  }

  func testUnsafeSavedReplyIsSanitized() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Search logs for first coach reply",
            tags: ["Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Saved that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("next action search logs for first coach reply", asrConfidence: 1)

    XCTAssertEqual(output.spokenReply, "Staged that. I will only apply it at the commit gate. Tag Computer.")
  }

  func testPastTenseWriteClaimIsSanitized() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Marked the first coach reply task done.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("first coach reply is done", asrConfidence: 1)

    XCTAssertEqual(output.spokenReply, "Staged that. I will only apply it at the commit gate.")
  }

  func testRetractRemovesStagedOperationFromSnapshot() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("next action search logs for first coach reply", asrConfidence: 1)

    let snapshot = try await engine.retract("S1")

    XCTAssertTrue(snapshot.stagedOperations.isEmpty)
  }

  func testUpdateAvailableTagsRefreshesSessionCatalog() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(operations: [], flowSignal: .stay, spokenReply: "Ready.", clarifyingQuestion: nil)
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    let tags = [OmniFocusTagSnapshot(id: "tag_real_manon", name: "Manon", path: "Agendas : Manon")]

    let snapshot = try await engine.updateAvailableTags(tags)

    XCTAssertEqual(snapshot.availableTags, tags)
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertEqual(loaded?.availableTags, tags)
  }

  func testRecoveryTurnPersistsWithoutStagingOperations() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      SubmitTurnResult(operations: [], flowSignal: .stay, spokenReply: "Ready.", clarifyingQuestion: nil)
    }, store: store)

    let snapshot = try await engine.recordRecoveryTurn(
      userUtterance: "",
      asrConfidence: 0,
      assistantReply: "I didn't catch usable speech."
    )

    XCTAssertTrue(snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(snapshot.transcript.last?.userUtterance, "")
    XCTAssertEqual(snapshot.transcript.last?.assistantReply, "I didn't catch usable speech.")
    XCTAssertEqual(snapshot.subStep, .awaitingDecision)
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertEqual(loaded?.transcript.last?.assistantReply, "I didn't catch usable speech.")
  }

  func testReplaceReviewDataUsesLiveFocusObjects() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(operations: [], flowSignal: .stay, spokenReply: "Ready.", clarifyingQuestion: nil)
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    let liveProject = ProjectSnapshot(
      id: "live_p1",
      name: "Live OmniFocus Project",
      remainingTaskCount: 1,
      tasks: [TaskSnapshot(id: "live_t1", name: "Live next action")]
    )
    let liveTags = [OmniFocusTagSnapshot(id: "tag_live", name: "Computer", path: "Computer")]

    let snapshot = try await engine.replaceReviewData(
      focusObjects: [.project(liveProject)],
      availableTags: liveTags
    )

    XCTAssertEqual(snapshot.focus.project?.name, "Live OmniFocus Project")
    XCTAssertEqual(snapshot.focus.tasks.first?.name, "Live next action")
    XCTAssertEqual(snapshot.availableTags, liveTags)
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertEqual(loaded?.focusObjects.first?.project?.id, "live_p1")
  }

  func testSubmitTurnRetractOperationMutatesStagedBuffer() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if let staged = context.stagedBuffer.last {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: staged.ref, confidence: 0.95)
          ],
          flowSignal: .stay,
          spokenReply: "Removed that from the staged changes.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("next action search logs for first coach reply", asrConfidence: 1)

    let output = try await engine.submitText("model explicit retract fixture", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
  }

  func testScratchThatRetargetsModelTaskTargetToLatestStagedChange() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.stagedBuffer.count >= 2 {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: "T1", confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Retracted that.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("search logs for first coach reply and first is done", asrConfidence: 1)

    let output = try await engine.submitText("No, scratch that", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1"])
  }

  func testScratchThatRetargetsWrongStagedTargetToLatestStagedChange() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.stagedBuffer.count >= 2 {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: "S1", confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Retracted that.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("search logs for first coach reply and first is done", asrConfidence: 1)

    let output = try await engine.submitText("No, scratch that", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1"])
  }

  func testCorrectionTurnCanDeclinePendingDropAndRenameProject() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if let staged = context.stagedBuffer.last {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: staged.ref, confidence: 0.95),
            OperationProposal(
              op: .updateProjectTitle,
              targetRef: context.focus.project?.ref,
              title: "Evaluate Matter as a Read Review Solution",
              confidence: 0.95
            )
          ],
          flowSignal: .stay,
          spokenReply: "Retracted the drop and staged the project title update.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            targetRef: "P1",
            status: .dropped,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop this project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("drop this", asrConfidence: 1)

    let output = try await engine.submitText(
      "Actually, rename it Evaluate Matter as a Read Review Solution rather than marking it dropped.",
      asrConfidence: 1
    )

    XCTAssertEqual(output.operations, [.declinePending, .updateProjectTitle])
    XCTAssertEqual(output.affectedStagedRefs, ["S1", "S2"])
    XCTAssertEqual(output.snapshot.subStep, .awaitingDecision)
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    let operation = try XCTUnwrap(output.snapshot.stagedOperations.first)
    XCTAssertEqual(operation.kind, .updateProjectTitle)
    XCTAssertEqual(operation.targetID, "p_91")
    XCTAssertEqual(operation.targetName, "Pith installed-app trust repair")
    XCTAssertEqual(operation.summary, "Evaluate Matter as a Read Review Solution")
  }

  func testProjectOperationsWithoutTargetRefDefaultToCurrentProject() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .setProjectStatus,
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          ),
          OperationProposal(
            op: .updateProjectTitle,
            title: "Evaluate Matter as a Read Review Solution",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to update this project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)

    let output = try await engine.submitText("mark this done and rename it", asrConfidence: 1)

    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetRef), ["P1", "P1"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetID), ["p_91", "p_91"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.targetName), ["Pith installed-app trust repair", "Pith installed-app trust repair"])
  }

  func testMultipleExplicitRetractsClearMultipleStagedChanges() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.stagedBuffer.count >= 2 {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: context.stagedBuffer.last?.ref, confidence: 0.95),
            OperationProposal(op: .retract, targetRef: context.stagedBuffer.first?.ref, confidence: 0.95)
          ],
          flowSignal: .stay,
          spokenReply: "Staged retracting that last decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("search logs for first coach reply and first is done", asrConfidence: 1)

    let output = try await engine.submitText("model duplicate retract fixture", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract, .retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S2", "S1"])
    XCTAssertEqual(output.snapshot.stagedOperations, [])
  }

  func testDuplicateUntargetedRetractsOnlyRetractLatestStagedChange() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if context.stagedBuffer.count >= 2 {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, confidence: 0.95),
            OperationProposal(op: .retract, confidence: 0.95)
          ],
          flowSignal: .stay,
          spokenReply: "Staged retracting that last decision.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9),
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("search logs for first coach reply and first is done", asrConfidence: 1)

    let output = try await engine.submitText("scratch that", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.ref), ["S1"])
  }

  func testValidationSimulationRemovesRetractedRefsBeforeLaterOperations() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan SendCity launch")
    let session = ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)])
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { context in
      if !context.validationFeedback.isEmpty {
        XCTAssertEqual(context.validationFeedback.first?.message, "Unknown reference S1.")
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          spokenReply: "Retracted the staged project.",
          clarifyingQuestion: nil
        )
      }
      if context.stagedBuffer.contains(where: { $0.ref == "S1" }) {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .createNextAction, targetRef: "S1", title: "Call the launch partner", confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Replacing the staged project.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createProject, targetRef: "T1", title: "Launch SendCity", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged the project.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("make this a project called Launch SendCity", asrConfidence: 1)

    let output = try await engine.submitText("model owned repair fixture", asrConfidence: 1)

    XCTAssertEqual(output.operations, [.retract])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations, [])
  }

  func testCommitStageAppliesVerifiedOperationsAndClearsActiveBuffer() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    _ = try await engine.submitText("next action search logs for first coach reply", asrConfidence: 1)
    let coordinator = CommitCoordinator(applier: VerifiedTestApplier())

    let output = try await engine.commitStage(using: coordinator)

    XCTAssertEqual(output.appliedOperations.map(\.stagedRef), ["S1"])
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.snapshot.stagedOperations.isEmpty == true)
  }

  func testCommitGateApprovalRequestsCommitWithoutBrainRoundTrip() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan computer use tasks")
    let staged = StagedOperation(
      ref: "S1",
      kind: .processInboxItem,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan computer use tasks",
      targetKind: .task,
      summary: "Make the list in Codex",
      needsConfirmation: false
    )
    let session = ReviewSession(
      stage: .stageCommitGate,
      subStep: .committing,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [staged]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    let output = try await engine.submitText("Uh yeah, it looks good.", asrConfidence: 0.86)

    XCTAssertTrue(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .checkpointResponse)
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.spokenReply, "Starting the verified commit now.")
    XCTAssertEqual(output.snapshot.stage, .stageCommitGate)
    XCTAssertEqual(output.snapshot.subStep, .committing)
    XCTAssertEqual(output.snapshot.transcript.last?.userUtterance, "Uh yeah, it looks good.")
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertTrue(loaded?.events.contains { $0.name == "commit.voiceApproval.requested" } == true)
  }

  func testCommitGateWriteTheseThingsRequestsCommitWithoutBrainRoundTrip() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan computer use tasks")
    let staged = StagedOperation(
      ref: "S1",
      kind: .processInboxItem,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan computer use tasks",
      targetKind: .task,
      summary: "Make the list in Codex",
      needsConfirmation: false
    )
    let session = ReviewSession(
      stage: .stageCommitGate,
      subStep: .clarifying,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [staged]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      throw TestError.unexpectedBrainCall
    }, store: store)

    let output = try await engine.submitText(
      "Nothing, I just want you to write these things to file.",
      asrConfidence: 0.86
    )

    XCTAssertTrue(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .checkpointResponse)
    XCTAssertEqual(output.snapshot.subStep, .committing)
    XCTAssertFalse(output.spokenReply.localizedCaseInsensitiveContains("could not stage"))
  }

  func testCommitGateApprovalCannotResolvePendingConfirmationRow() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan computer use tasks")
    let pending = StagedOperation(
      ref: "S1",
      kind: .dropTask,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan computer use tasks",
      targetKind: .task,
      summary: "Drop task",
      needsConfirmation: true,
      state: .pendingConfirmation
    )
    let session = ReviewSession(
      stage: .stageCommitGate,
      subStep: .confirming,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [pending]
    )
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("yes", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertFalse(output.requestsCommit)
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertTrue(output.affectedStagedRefs.isEmpty)
    XCTAssertEqual(loaded.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(loaded.stage, .stageCommitGate)
    XCTAssertEqual(loaded.subStep, .confirming)
  }

  func testCommitErrorHasUserReadableLocalizedDescription() {
    let error = CommitError.unverified("S2")

    XCTAssertEqual(
      error.localizedDescription,
      "Staged change S2 was sent to OmniFocus, but Pith could not verify the write. Check the item in OmniFocus before retrying commit."
    )
  }

  func testCommitCoordinatorResolvesStagedProjectTargetBeforeDependentAction() async throws {
    let operations = [
      StagedOperation(
        ref: "S1",
        kind: .createProject,
        targetRef: "T1",
        targetID: "inbox_1",
        targetName: "Plan SendCity launch",
        targetKind: .task,
        summary: "Launch SendCity",
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S2",
        kind: .createNextAction,
        targetRef: "S1",
        targetID: nil,
        targetName: "Launch SendCity",
        targetKind: .stagedChange,
        summary: "Email Priya the SendCity brief",
        needsConfirmation: false
      )
    ]
    let applier = DependencyRecordingApplier(createdProjectID: "created_project_1")
    let coordinator = CommitCoordinator(applier: applier)

    let applied = try await coordinator.apply(operations)
    let recorded = await applier.operations()

    XCTAssertEqual(applied.map(\.stagedRef), ["S1", "S2"])
    XCTAssertEqual(recorded.map(\.ref), ["S1", "S2"])
    XCTAssertEqual(recorded[1].targetRef, "S1")
    XCTAssertEqual(recorded[1].targetID, "created_project_1")
    XCTAssertEqual(recorded[1].targetKind, .project)
  }

  func testCommitCoordinatorResolvesStagedProjectTargetFromPreviousEvidenceOnRetry() async throws {
    let nextAction = StagedOperation(
      ref: "S2",
      kind: .createNextAction,
      targetRef: "S1",
      targetID: nil,
      targetName: "Launch SendCity",
      targetKind: .stagedChange,
      summary: "Email Priya the SendCity brief",
      needsConfirmation: false
    )
    let previous = AppliedOperation(
      stagedRef: "S1",
      sink: "Test",
      externalID: "created_project_1",
      verified: true
    )
    let applier = DependencyRecordingApplier(createdProjectID: "unused")
    let coordinator = CommitCoordinator(applier: applier)

    let applied = try await coordinator.apply([nextAction], previouslyApplied: [previous])
    let recorded = await applier.operations()

    XCTAssertEqual(applied.map(\.stagedRef), ["S2"])
    XCTAssertEqual(recorded.map(\.ref), ["S2"])
    XCTAssertEqual(recorded[0].targetRef, "S1")
    XCTAssertEqual(recorded[0].targetID, "created_project_1")
    XCTAssertEqual(recorded[0].targetKind, .project)
  }

  func testCommitGateMarksReviewedProjectsAsBookkeeping() async throws {
    var session = ReviewSession.previewStageA()
    session.stage = .stageCommitGate
    session.focusIndex = session.focusObjects.count - 1
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .updateProjectTitle,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Evaluate Matter as a Read Review Solution",
        needsConfirmation: false
      )
    ]
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      SubmitTurnResult(operations: [], flowSignal: .stay, spokenReply: "", clarifyingQuestion: nil)
    }, store: store)
    let coordinator = CommitCoordinator(applier: VerifiedTestApplier())

    let output = try await engine.commitStage(using: coordinator)

    XCTAssertEqual(output.appliedOperations.map(\.stagedRef), ["S1"])
    XCTAssertEqual(output.reviewBookkeepingOperations.map(\.stagedRef), ["R1", "R2", "R3", "R4"])
    XCTAssertTrue(output.snapshot.stagedOperations.isEmpty)
    XCTAssertEqual(output.snapshot.stage, .close)
    XCTAssertEqual(output.snapshot.subStep, .awaitingDecision)
    XCTAssertNil(output.snapshot.focus.project)
    XCTAssertTrue(output.snapshot.focus.tasks.isEmpty)
    XCTAssertEqual(output.snapshot.progress, ReviewProgress(index: 4, total: 4, reviewed: 4))
    XCTAssertEqual(output.snapshot.progressLabel, "Close - review complete")
    let loaded = try await store.load(sessionID: session.id)
    XCTAssertEqual(loaded?.snapshot.stage, .close)
  }

  func testCommitGatePersistsVerifiedUserOperationsWhenLaterOperationFails() async throws {
    var session = ReviewSession.previewStageA()
    session.stage = .stageCommitGate
    session.focusIndex = session.focusObjects.count - 1
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .updateProjectTitle,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Evaluate Matter as a Read Review Solution",
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S2",
        kind: .updateTaskTitle,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Search logs for first coach reply",
        needsConfirmation: false
      )
    ]
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      SubmitTurnResult(operations: [], flowSignal: .stay, spokenReply: "", clarifyingQuestion: nil)
    }, store: store)
    let coordinator = CommitCoordinator(applier: FailingRefApplier(failingRef: "S2"))

    do {
      _ = try await engine.commitStage(using: coordinator)
      XCTFail("Commit should fail on S2.")
    } catch TestError.commitFailure {
      let loadedSession = try await store.load(sessionID: session.id)
      let loaded = try XCTUnwrap(loadedSession)
      XCTAssertEqual(loaded.stagedOperations.first(where: { $0.ref == "S1" })?.state, .applied)
      XCTAssertEqual(loaded.stagedOperations.first(where: { $0.ref == "S2" })?.state, .staged)
      XCTAssertEqual(loaded.subStep, .awaitingDecision)
      XCTAssertTrue(loaded.events.contains { $0.name == CommitCoordinatorEventName.operationApplied.rawValue && $0.metadata["appliedStagedRef"] == "S1" })
    }
  }

  func testCommitGateRepairsMissingReviewedBookkeepingForClosedSession() async throws {
    var session = ReviewSession.previewStageA()
    session.stage = .close
    session.subStep = .awaitingDecision
    session.focusIndex = session.focusObjects.count
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .updateProjectTitle,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Evaluate Matter as a Read Review Solution",
        needsConfirmation: false,
        state: .applied
      )
    ]
    session.recordEvent(
      CommitCoordinatorEventName.operationApplied.rawValue,
      metadata: [
        "appliedStagedRef": "S1",
        "sink": "Test",
        "externalID": "p_91",
        "verified": "true"
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: FakeLLMBrain { _ in
      SubmitTurnResult(operations: [], flowSignal: .stay, spokenReply: "", clarifyingQuestion: nil)
    }, store: store)
    let applier = RecordingApplier()
    let coordinator = CommitCoordinator(applier: applier)

    let output = try await engine.commitStage(using: coordinator)
    let recorded = await applier.operations()

    XCTAssertTrue(output.appliedOperations.isEmpty)
    XCTAssertEqual(output.reviewBookkeepingOperations.map(\.stagedRef), ["R1", "R2", "R3", "R4"])
    XCTAssertEqual(recorded.map(\.ref), ["R1", "R2", "R3", "R4"])
    XCTAssertEqual(output.snapshot.stage, .close)
    XCTAssertEqual(output.snapshot.subStep, .awaitingDecision)
  }

  func testModelOwnedNilTargetSomedayClarifiesBeforeNormalizationDefaultsToProject() async throws {
    let session = ReviewSession.previewStageA()
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .moveToSomeday, targetRef: nil, confidence: 0.9)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .moveToSomeday, targetRef: nil, confidence: 0.9)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this to someday", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertTrue(contexts[0].validationFeedback.isEmpty)
    XCTAssertEqual(contexts[1].validationFeedback.first?.message, "Someday/Maybe needs a task or project target.")
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("Someday/Maybe needs a task or project target."))
    XCTAssertFalse(output.snapshot.stagedOperations.contains { $0.kind == .moveToSomeday })
    XCTAssertEqual(
      loaded.events.last(where: { $0.name == "operation.validationFailed" })?.metadata["reason"],
      "Someday/Maybe needs a task or project target."
    )
  }

  func testModelOwnedProjectTerminalConflictClarifiesInsteadOfStagingSecondPendingOperation() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move project to Someday",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(
              op: .setProjectStatus,
              targetRef: "P1",
              status: .dropped,
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("That project already has a staged Someday/Maybe move."))
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.kind, .moveToSomeday)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertFalse(output.snapshot.stagedOperations.contains { operation in
      operation.kind == .setProjectStatus && operation.state != .retracted
    })
  }

  func testModelOwnedValidationFailureRequestsOneRepairBeforeStaging() async throws {
    let session = ReviewSession.previewStageA()
    let repairDate = try XCTUnwrap(Self.date("2026-06-23"))
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .setDueDate, targetRef: "T1", confidence: 0.9)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .setDueDate, targetRef: "T1", date: repairDate, confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("reschedule the first action", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertTrue(contexts[0].validationFeedback.isEmpty)
    XCTAssertEqual(contexts[1].validationFeedback.first?.message, "Which due date should I use?")
    XCTAssertEqual(output.operations, [.setDueDate])
    XCTAssertEqual(output.snapshot.stagedOperations.map(\.kind), [.setDueDate])
    XCTAssertEqual(output.snapshot.stagedOperations.first?.date, repairDate)
    XCTAssertEqual(output.operationAttributions.first?.source, .repair)
    XCTAssertTrue(loaded.events.contains { $0.name == "brain.repair.requested" })
    XCTAssertEqual(
      loaded.events.last(where: { $0.name == "turn.finished" })?.metadata["repairCount"],
      "1"
    )
  }

  func testModelOwnedPendingConfirmationCorrectionDoesNotPromotePendingDrop() async throws {
    let session = ReviewSession.previewStageA()
    // The engine re-resolves "Tuesday" relative to today (makeContext uses Date()), so compute the
    // expected date the same way rather than hardcoding it — otherwise the test drifts each week.
    let replacementDate = try XCTUnwrap(RelativeDateResolver.resolveDate(in: "Tuesday", referenceDate: Date()))
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(
              op: .dropTask,
              targetRef: "T1",
              needsConfirmation: true,
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .setDueDate, targetRef: "T1", date: replacementDate, confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )
    let pending = try await engine.submitText("drop the first action", asrConfidence: 1)

    let output = try await engine.submitText("no, reschedule it for Tuesday", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(pending.snapshot.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(output.operations, [.declinePending, .setDueDate])
    XCTAssertEqual(loaded.stagedOperations.first { $0.ref == "S1" }?.state, .retracted)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.kind == .setDueDate }?.date, replacementDate)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedConfirmPendingOnlyMutatesExistingRowWithoutCommitRequest() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("confirm the pending task drop", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(loaded.stagedOperations.count, 1)
    XCTAssertEqual(loaded.stagedOperations.first?.ref, "S1")
    XCTAssertEqual(loaded.stagedOperations.first?.state, .staged)
    XCTAssertFalse(loaded.stagedOperations.contains { $0.ref == "S2" })
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedDeclinePendingOnlyMutatesExistingRowWithoutCommitRequest() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("decline the pending task drop", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(output.operations, [.declinePending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(loaded.stagedOperations.count, 1)
    XCTAssertEqual(loaded.stagedOperations.first?.ref, "S1")
    XCTAssertEqual(loaded.stagedOperations.first?.state, .retracted)
    XCTAssertFalse(loaded.stagedOperations.contains { $0.ref == "S2" })
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedConfirmPendingAlreadyStagedRefRequestsOneRepairThenClarifies() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .staged
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("confirm pending S1", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(
      contexts[1].validationFeedback.first?.message,
      "Pending confirmation decision must target a pending staged operation."
    )
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertTrue(output.affectedStagedRefs.isEmpty)
    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("Pending confirmation decision must target a pending staged operation."))
    XCTAssertEqual(loaded.stagedOperations.first?.state, .staged)
  }

  func testModelOwnedConfirmPendingRetractedRefFromLedgerRequestsOneRepairThenClarifies() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .retracted
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("confirm pending S1", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(contexts[1].validationFeedback.first?.message, "Unknown reference S1.")
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertTrue(output.affectedStagedRefs.isEmpty)
    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("Unknown reference S1."))
    XCTAssertEqual(loaded.stagedOperations.first?.state, .retracted)
  }

  func testModelOwnedConfirmPendingOtherSessionRefRequestsOneRepairThenClarifies() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S99", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S99", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("confirm pending S99", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(contexts[1].validationFeedback.first?.message, "Unknown reference S99.")
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertTrue(output.affectedStagedRefs.isEmpty)
    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("Unknown reference S99."))
    XCTAssertEqual(loaded.stagedOperations.first?.state, .pendingConfirmation)
  }

  func testModelOwnedConfirmPendingAtCommitGateFailsPolicyWithoutCommitRequest() async throws {
    let inboxTask = TaskSnapshot(id: "inbox_1", name: "Plan computer use tasks")
    let pending = StagedOperation(
      ref: "S1",
      kind: .dropTask,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan computer use tasks",
      targetKind: .task,
      summary: "Drop task",
      needsConfirmation: true,
      state: .pendingConfirmation
    )
    let session = ReviewSession(
      stage: .stageCommitGate,
      subStep: .committing,
      focusObjects: [.inboxItem(inboxTask)],
      stagedOperations: [pending]
    )
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("confirm pending S1", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 2)
    XCTAssertEqual(contexts[1].validationFeedback.first?.message, "Operation is not legal in Commit Gate.")
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertTrue(output.affectedStagedRefs.isEmpty)
    XCTAssertFalse(output.requestsCommit)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("Operation is not legal in Commit Gate."))
    XCTAssertEqual(loaded.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertEqual(loaded.stage, .stageCommitGate)
    XCTAssertEqual(loaded.subStep, .clarifying)
  }

  func testModelOwnedPendingCorrectionCreatesNewPendingRowForDestructiveReplacement() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .moveToSomeday, targetRef: "P1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("no, move the project to someday instead", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(output.operations, [.declinePending, .moveToSomeday])
    XCTAssertEqual(loaded.stagedOperations.first { $0.ref == "S1" }?.state, .retracted)
    let replacement = try XCTUnwrap(output.snapshot.stagedOperations.first { $0.kind == .moveToSomeday })
    XCTAssertEqual(replacement.ref, "S2")
    XCTAssertEqual(replacement.targetRef, "P1")
    XCTAssertEqual(replacement.state, .pendingConfirmation)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedMixedPendingBatchWaitsForValidRepairBeforeMutatingLedger() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .setDueDate, targetRef: "T99", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(
              op: .setDueDate,
              targetRef: "T1",
              date: try XCTUnwrap(Self.date("2026-06-23")),
              confidence: 0.95
            )
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("no, reschedule it for Tuesday", asrConfidence: 1)
    let contexts = await brain.capturedExtractionContexts()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(contexts.count, 2)
    XCTAssertTrue(contexts[0].validationFeedback.isEmpty)
    XCTAssertEqual(contexts[1].validationFeedback.first?.message, "Unknown reference T99.")
    XCTAssertEqual(contexts[1].pendingConfirmations.map(\.ref), ["S1"])
    XCTAssertEqual(contexts[1].stagedBuffer.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.operations, [.declinePending, .setDueDate])
    XCTAssertEqual(loaded.stagedOperations.first { $0.ref == "S1" }?.state, .retracted)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.kind == .setDueDate }?.ref, "S2")
  }

  func testModelOwnedFailedMixedPendingRepairLeavesLedgerUnchanged() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .setDueDate, targetRef: "T99", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        ),
        EditExtractionResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: "S1", confidence: 0.95),
            OperationProposal(op: .setDueDate, targetRef: "T99", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("no, reschedule it for Tuesday", asrConfidence: 1)
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.flowSignal, .clarify)
    XCTAssertTrue(output.spokenReply.contains("Unknown reference T99."))
    XCTAssertEqual(loaded.stagedOperations.count, 1)
    XCTAssertEqual(loaded.stagedOperations.first?.ref, "S1")
    XCTAssertEqual(loaded.stagedOperations.first?.state, .pendingConfirmation)
    XCTAssertFalse(loaded.stagedOperations.contains { $0.kind == .setDueDate })
  }

  func testModelOwnedRichPendingProjectRepeatUsesModelOwnedConfirmPendingOperation() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let contexts = await brain.capturedExtractionContexts()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(contexts.first?.pendingConfirmations.map(\.ref), ["S1"])
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.count, 1)
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedRichPendingPhrasesRouteToModelWithoutAutoPromotion() async throws {
    for phrase in [
      "drop this project",
      "don't keep this project, drop it",
      "this project shouldn't be kept, drop it",
      "drop this action",
      "move this action to someday",
      "yes please",
      "yes to the project",
      "confirm the action",
      "yeah",
      "I said yesterday that this was blocked",
      "do it tomorrow",
      "scratch that and add a waiting-for"
    ] {
      var session = ReviewSession.previewStageA()
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .setProjectStatus,
          targetRef: "P1",
          targetID: "p_91",
          targetName: "Pith installed-app trust repair",
          targetKind: .project,
          status: .dropped,
          summary: "Drop project",
          needsConfirmation: true,
          state: .pendingConfirmation
        )
      ]
      let brain = SequencedCoachBrain(
        extractionResults: [
          EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
        ]
      )
      let store = InMemorySessionStore(session: session)
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)
      let extractionCallCount = await brain.extractionCallCount()

      XCTAssertEqual(extractionCallCount, 1, phrase)
      XCTAssertTrue(output.operations.isEmpty, phrase)
      XCTAssertTrue(output.affectedStagedRefs.isEmpty, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.count, 1, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation }, phrase)
    }
  }

  func testModelOwnedBarePendingApprovalGrammarAllowsTerminalPunctuationOnly() async throws {
    for phrase in ["yes", "YES.", "yes!"] {
      var session = ReviewSession.previewStageA()
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .dropTask,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Drop task",
          needsConfirmation: true,
          state: .pendingConfirmation
        )
      ]
      let brain = SequencedCoachBrain(extractionResults: [])
      let store = InMemorySessionStore(session: session)
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)
      let extractionCallCount = await brain.extractionCallCount()

      XCTAssertEqual(extractionCallCount, 0, phrase)
      XCTAssertEqual(output.operations, [.dropTask], phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged, phrase)
      XCTAssertEqual(output.operationAttributions.first?.source, .confirmation, phrase)
    }
  }

  func testModelOwnedBarePendingDeclineGrammarAllowsTerminalPunctuationOnly() async throws {
    for phrase in ["no", "NO.", "no!"] {
      var session = ReviewSession.previewStageA()
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .dropTask,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Drop task",
          needsConfirmation: true,
          state: .pendingConfirmation
        )
      ]
      let brain = SequencedCoachBrain(extractionResults: [])
      let store = InMemorySessionStore(session: session)
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)
      let extractionCallCount = await brain.extractionCallCount()
      let loadedSession = try await store.load(sessionID: session.id)
      let loaded = try XCTUnwrap(loadedSession)

      XCTAssertEqual(extractionCallCount, 0, phrase)
      XCTAssertEqual(output.operations, [.dropTask], phrase)
      XCTAssertEqual(loaded.stagedOperations.first?.state, .retracted, phrase)
      XCTAssertEqual(output.operationAttributions.first?.source, .confirmation, phrase)
    }
  }

  func testModelOwnedPendingBareAuthorizationSynonymsRouteToModel() async throws {
    for phrase in [
      "yep",
      "yeah",
      "yup",
      "ok",
      "okay",
      "confirm",
      "confirmed",
      "approve",
      "approved",
      "do it",
      "go ahead",
      "nope",
      "nah",
      "cancel",
      "decline",
      "scratch that"
    ] {
      var session = ReviewSession.previewStageA()
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .dropTask,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Drop task",
          needsConfirmation: true,
          state: .pendingConfirmation
        )
      ]
      let brain = SequencedCoachBrain(
        extractionResults: [
          EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
        ]
      )
      let store = InMemorySessionStore(session: session)
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)
      let extractionCallCount = await brain.extractionCallCount()

      XCTAssertEqual(extractionCallCount, 1, phrase)
      XCTAssertTrue(output.operations.isEmpty, phrase)
      XCTAssertTrue(output.affectedStagedRefs.isEmpty, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation }, phrase)
    }
  }

  func testModelOwnedPendingFastPathDoesNotStripLeadingFillers() async throws {
    for phrase in ["um yes", "please yes", "ah okay", "hmm no"] {
      var session = ReviewSession.previewStageA()
      session.subStep = .confirming
      session.stagedOperations = [
        StagedOperation(
          ref: "S1",
          kind: .dropTask,
          targetRef: "T1",
          targetID: "t_1",
          targetName: "Verify installed app gets the first coach reply",
          targetKind: .task,
          summary: "Drop task",
          needsConfirmation: true,
          state: .pendingConfirmation
        )
      ]
      let brain = SequencedCoachBrain(
        extractionResults: [
          EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
        ]
      )
      let store = InMemorySessionStore(session: session)
      let engine = ReviewEngine(
        session: session,
        brain: brain,
        store: store,
        deterministicPolicyMode: .disabled
      )

      let output = try await engine.submitText(phrase, asrConfidence: 1)
      let extractionCallCount = await brain.extractionCallCount()

      XCTAssertEqual(extractionCallCount, 1, phrase)
      XCTAssertTrue(output.operations.isEmpty, phrase)
      XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .pendingConfirmation, phrase)
      XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation }, phrase)
    }
  }

  func testModelOwnedMultiplePendingRowsRequireModelStagedRef() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S1", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let contexts = await brain.capturedExtractionContexts()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(contexts.first?.pendingConfirmations.map(\.ref), ["S1", "S2"])
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S1"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .staged)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedBareYesWithMultiplePendingRowsRoutesToModel() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(
          operations: [
            OperationProposal(op: .confirmPending, targetRef: "S2", confidence: 0.95)
          ],
          flowSignal: .stay,
          clarifyingQuestion: nil
        )
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("yes", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let contexts = await brain.capturedExtractionContexts()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertEqual(contexts.first?.pendingConfirmations.map(\.ref), ["S1", "S2"])
    XCTAssertEqual(output.operations, [.confirmPending])
    XCTAssertEqual(output.affectedStagedRefs, ["S2"])
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .staged)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedBareNoWithMultiplePendingRowsRoutesToModel() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        state: .pendingConfirmation
      ),
      StagedOperation(
        ref: "S2",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("no", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S2" }?.state, .pendingConfirmation)
    XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation })
  }

  func testModelOwnedProjectDropRepeatDoesNotPromotePendingTaskDrop() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Drop task",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this project", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation })
  }

  func testModelOwnedTaskDropRepeatDoesNotPromotePendingProjectDrop() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        status: .dropped,
        summary: "Drop project",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("drop this action", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation })
  }

  func testModelOwnedTaskSomedayRepeatDoesNotPromotePendingProjectSomeday() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .moveToSomeday,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Pith installed-app trust repair",
        targetKind: .project,
        summary: "Move project to Someday",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(
      extractionResults: [
        EditExtractionResult(operations: [], flowSignal: .stay, clarifyingQuestion: nil)
      ]
    )
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("move this action to someday", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 1)
    XCTAssertTrue(output.operations.isEmpty)
    XCTAssertEqual(output.snapshot.stagedOperations.first { $0.ref == "S1" }?.state, .pendingConfirmation)
    XCTAssertFalse(output.operationAttributions.contains { $0.source == .confirmation })
  }

  func testModelOwnedBareYesPromotesPendingConfirmationWithoutBrainRoundTrip() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Verify installed app gets the first coach reply",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(extractionResults: [])
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("yes", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()

    XCTAssertEqual(extractionCallCount, 0)
    XCTAssertEqual(output.operations, [.dropTask])
    XCTAssertEqual(output.snapshot.stagedOperations.first?.state, .staged)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  func testModelOwnedBareNoRetractsPendingConfirmationWithoutBrainRoundTrip() async throws {
    var session = ReviewSession.previewStageA()
    session.subStep = .confirming
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .dropTask,
        targetRef: "T1",
        targetID: "t_1",
        targetName: "Verify installed app gets the first coach reply",
        targetKind: .task,
        summary: "Verify installed app gets the first coach reply",
        needsConfirmation: true,
        state: .pendingConfirmation
      )
    ]
    let brain = SequencedCoachBrain(extractionResults: [])
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(
      session: session,
      brain: brain,
      store: store,
      deterministicPolicyMode: .disabled
    )

    let output = try await engine.submitText("no", asrConfidence: 1)
    let extractionCallCount = await brain.extractionCallCount()
    let loadedSession = try await store.load(sessionID: session.id)
    let loaded = try XCTUnwrap(loadedSession)

    XCTAssertEqual(extractionCallCount, 0)
    XCTAssertEqual(output.operations, [.dropTask])
    XCTAssertEqual(loaded.stagedOperations.first?.state, .retracted)
    XCTAssertEqual(output.operationAttributions.first?.source, .confirmation)
  }

  private static var githubRepositoryFixtures: [GitHubRepositorySnapshot] {
    [
      GitHubRepositorySnapshot(id: "pith", name: "Pith"),
      GitHubRepositorySnapshot(id: "turfterrace-review", name: "turfterrace-review"),
      GitHubRepositorySnapshot(id: "fm26-deepener", name: "FM26 Deepener")
    ]
  }

  private static func date(_ value: String) -> Date? {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.date(from: value)
  }
}

private struct VerifiedTestApplier: OperationApplier {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    AppliedOperation(stagedRef: operation.ref, sink: "Test", externalID: operation.targetID, verified: true)
  }
}

private struct FailingRefApplier: OperationApplier {
  let failingRef: String

  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    if operation.ref == failingRef {
      throw TestError.commitFailure
    }
    return AppliedOperation(stagedRef: operation.ref, sink: "Test", externalID: operation.targetID, verified: true)
  }
}

private actor RecordingApplier: OperationApplier {
  private var recordedOperations: [StagedOperation] = []

  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    recordedOperations.append(operation)
    return AppliedOperation(stagedRef: operation.ref, sink: "Test", externalID: operation.targetID, verified: true)
  }

  func operations() -> [StagedOperation] {
    recordedOperations
  }
}

private actor SequencedCoachBrain: CoachBrain {
  private let spokenTurn: SpokenCoachTurn
  private var extractionResults: [EditExtractionResult]
  private var extractionContexts: [TurnContextEnvelope] = []

  init(
    spokenTurn: SpokenCoachTurn = SpokenCoachTurn(
      spokenReply: "Staged that.",
      flowSignal: .stay
    ),
    extractionResults: [EditExtractionResult]
  ) {
    self.spokenTurn = spokenTurn
    self.extractionResults = extractionResults
  }

  func makeSpokenTurn(_ context: TurnContextEnvelope) async throws -> SpokenCoachTurn {
    spokenTurn
  }

  func extractEdits(_ context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) async throws -> EditExtractionResult {
    extractionContexts.append(context)
    guard !extractionResults.isEmpty else {
      throw TestError.unexpectedBrainCall
    }
    return extractionResults.removeFirst()
  }

  func extractionCallCount() -> Int {
    extractionContexts.count
  }

  func capturedExtractionContexts() -> [TurnContextEnvelope] {
    extractionContexts
  }
}

private actor DependencyRecordingApplier: OperationApplier {
  private let createdProjectID: String
  private var recordedOperations: [StagedOperation] = []

  init(createdProjectID: String) {
    self.createdProjectID = createdProjectID
  }

  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    recordedOperations.append(operation)
    let externalID = operation.kind == .createProject ? createdProjectID : operation.targetID
    return AppliedOperation(stagedRef: operation.ref, sink: "Test", externalID: externalID, verified: true)
  }

  func operations() -> [StagedOperation] {
    recordedOperations
  }
}

private actor CountingLLMBrain: LLMBrain {
  private let result: SubmitTurnResult
  private(set) var callCount = 0

  init(result: SubmitTurnResult) {
    self.result = result
  }

  func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    callCount += 1
    return result
  }
}

private struct SpokenFailureThenEditBrain: CoachBrain {
  func makeSpokenTurn(_ context: TurnContextEnvelope) async throws -> SpokenCoachTurn {
    throw ProviderCallTraceError(
      trace: ProviderCallTrace(
        providerID: "openrouter",
        modelID: "openai/gpt-5.5",
        lane: .spokenTurn,
        outcome: .failure,
        statusCode: 200,
        errorClass: "missingContent",
        responseExcerpt: #"{"finish_reason":"length","message":{"content":null}}"#
      ),
      underlyingDescription: "missingMessageContent"
    )
  }

  func extractEdits(_ context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) async throws -> EditExtractionResult {
    EditExtractionResult(
      operations: [
        OperationProposal(
          op: .createNextAction,
          targetRef: context.focus.project?.ref,
          title: "Inspect the hosted fallback path",
          confidence: 0.92
        )
      ],
      clarifyingQuestion: nil,
      providerCallTraces: [
        ProviderCallTrace(
          providerID: "openrouter",
          modelID: "openai/gpt-5.5",
          lane: .editExtraction,
          outcome: .success,
          statusCode: 200,
          outputCharacters: 120
        )
      ]
    )
  }
}

private enum TestError: Error {
  case unexpectedBrainCall
  case commitFailure
}
