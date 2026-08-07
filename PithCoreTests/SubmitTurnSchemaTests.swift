import XCTest
@testable import PithCore

final class SubmitTurnSchemaTests: XCTestCase {
  func testSpokenCoachTurnRoundTrips() throws {
    let turn = SpokenCoachTurn(spokenReply: "What is the next physical step?", flowSignal: .stay)

    let decoded = try JSONDecoder().decode(SpokenCoachTurn.self, from: JSONEncoder().encode(turn))

    XCTAssertEqual(decoded, turn)
  }

  func testEditExtractionResultRoundTrips() throws {
    let result = EditExtractionResult(
      operations: [
        OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", tags: ["Phone"], confidence: 0.9)
      ],
      clarifyingQuestion: nil
    )

    let decoded = try JSONDecoder().decode(EditExtractionResult.self, from: JSONEncoder().encode(result))

    XCTAssertEqual(decoded, result)
  }

  func testSubmitTurnResultRoundTrips() throws {
    let result = SubmitTurnResult(
      operations: [
        OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", tags: ["Phone"], confidence: 0.9)
      ],
      flowSignal: .stay,
      spokenReply: "Staged that.",
      clarifyingQuestion: nil
    )
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()
    encoder.dateEncodingStrategy = .iso8601
    decoder.dateDecodingStrategy = .iso8601

    let decoded = try decoder.decode(SubmitTurnResult.self, from: encoder.encode(result))

    XCTAssertEqual(decoded, result)
  }

  func testPendingConfirmationContextRoundTripsRowState() throws {
    let pending = LLMPendingConfirmationContext(
      ref: "S1",
      op: .dropTask,
      title: "Drop stale action",
      summary: "Drop stale action from Project",
      state: .pendingConfirmation,
      targetKind: .task,
      targetID: "t_1",
      targetName: "Stale action",
      sourceFocusID: "inbox_1",
      sourceFocusKind: .inboxItem
    )

    let decoded = try JSONDecoder().decode(
      LLMPendingConfirmationContext.self,
      from: JSONEncoder().encode(pending)
    )

    XCTAssertEqual(decoded, pending)
    XCTAssertEqual(decoded.state, .pendingConfirmation)
    XCTAssertEqual(decoded.summary, "Drop stale action from Project")
  }

  func testPendingConfirmationContextDecodesLegacyPayloadWithoutRowState() throws {
    let payload = Data("""
      {
        "ref": "S1",
        "op": "dropTask",
        "title": "Drop stale action",
        "targetKind": "task",
        "targetID": "t_1",
        "targetName": "Stale action"
      }
      """.utf8)

    let decoded = try JSONDecoder().decode(LLMPendingConfirmationContext.self, from: payload)

    XCTAssertEqual(decoded.ref, "S1")
    XCTAssertEqual(decoded.op, .dropTask)
    XCTAssertEqual(decoded.state, .pendingConfirmation)
    XCTAssertEqual(decoded.summary, "Drop stale action")
    XCTAssertEqual(decoded.targetKind, .task)
  }

  func testTurnContextDerivesLedgerPendingConfirmationsFromStagedRows() throws {
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .confirming,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [
        LLMStagedContext(
          ref: "S1",
          op: .dropTask,
          title: "Drop stale action",
          state: .pendingConfirmation,
          targetKind: .task,
          targetID: "t_1",
          targetName: "Stale action",
          sourceFocusID: "inbox_1",
          sourceFocusKind: .inboxItem
        ),
        LLMStagedContext(
          ref: "S2",
          op: .createNextAction,
          title: "Email Priya",
          state: .staged
        )
      ],
      recentTurns: [],
      utterance: "yes, but instead reschedule it",
      asrConfidence: 1
    )

    XCTAssertEqual(context.pendingConfirmations.map(\.ref), ["S1"])
    XCTAssertEqual(context.ledgerPendingConfirmations.map(\.ref), ["S1"])
    XCTAssertEqual(context.ledgerPendingConfirmations.first?.summary, "Drop stale action")
    XCTAssertEqual(context.ledgerPendingConfirmations.first?.sourceFocusID, "inbox_1")
  }
}
