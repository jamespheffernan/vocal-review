import XCTest
@testable import VocalReviewCore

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
}
