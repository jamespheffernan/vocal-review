import XCTest
@testable import PithCore
@testable import PithIntegrations

final class OpenAIResponsesBrainTests: XCTestCase {
  func testRequestUsesResponsesJSONSchemaFormat() throws {
    let brain = OpenAIResponsesBrain(
      configuration: .init(apiKey: "test-key", model: "gpt-5.5", instructions: "Test instructions")
    )
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReviewSession.previewStageA().snapshot.focus,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "Search logs for first coach reply",
      asrConfidence: 1
    )

    let data = try brain.makeRequestData(context: context)
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let text = try XCTUnwrap(object["text"] as? [String: Any])
    let format = try XCTUnwrap(text["format"] as? [String: Any])

    XCTAssertEqual(object["model"] as? String, "gpt-5.5")
    XCTAssertEqual(format["type"] as? String, "json_schema")
    XCTAssertEqual(format["name"] as? String, "submit_turn_result")
    XCTAssertEqual(format["strict"] as? Bool, true)
    let schema = try XCTUnwrap(format["schema"] as? [String: Any])
    let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
    let operations = try XCTUnwrap(properties["operations"] as? [String: Any])
    let items = try XCTUnwrap(operations["items"] as? [String: Any])
    let required = try XCTUnwrap(items["required"] as? [String])
    XCTAssertTrue(required.contains("tags"))
    XCTAssertTrue(required.contains("destinationRef"))
  }

  func testFlatResponsesSchemaReliesOnContextAndPolicyForPendingConfirmationSafety() throws {
    let brain = OpenAIResponsesBrain(
      configuration: .init(apiKey: "test-key", model: "gpt-5.5", instructions: "Test instructions")
    )
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReviewSession.previewStageA().snapshot.focus,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "confirm",
      asrConfidence: 1
    )

    let data = try brain.makeRequestData(context: context)
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let input = try XCTUnwrap(object["input"] as? String)
    let text = try XCTUnwrap(object["text"] as? [String: Any])
    let format = try XCTUnwrap(text["format"] as? [String: Any])
    let schema = try XCTUnwrap(format["schema"] as? [String: Any])
    let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
    let operations = try XCTUnwrap(properties["operations"] as? [String: Any])
    let items = try XCTUnwrap(operations["items"] as? [String: Any])
    let operationProperties = try XCTUnwrap(items["properties"] as? [String: Any])
    let op = try XCTUnwrap(operationProperties["op"] as? [String: Any])
    let operationValues = try XCTUnwrap(op["enum"] as? [String])

    XCTAssertTrue(operationValues.contains(OperationKind.confirmPending.rawValue))
    XCTAssertTrue(operationValues.contains(OperationKind.declinePending.rawValue))
    XCTAssertTrue(input.contains(#""pendingConfirmations":[]"#))
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S1"), in: context),
      .clarify("Unknown reference S1.")
    )
  }

  func testDecodesResponsesOutputTextIntoSubmitTurnResult() throws {
    let result: [String: Any] = [
      "operations": [
        [
          "op": "createNextAction",
          "targetRef": "P1",
          "destinationRef": NSNull(),
          "title": "Search logs for first coach reply",
          "text": NSNull(),
          "date": NSNull(),
          "status": NSNull(),
          "tags": ["Agendas : Manon"],
          "needsConfirmation": false,
          "confidence": 0.9
        ]
      ],
      "flowSignal": "stay",
      "spokenReply": "Staged that.",
      "clarifyingQuestion": NSNull()
    ]
    let resultData = try JSONSerialization.data(withJSONObject: result)
    let resultText = String(data: resultData, encoding: .utf8)!
    let envelope: [String: Any] = [
      "output": [
        [
          "type": "message",
          "content": [
            ["type": "output_text", "text": resultText]
          ]
        ]
      ]
    ]
    let envelopeData = try JSONSerialization.data(withJSONObject: envelope)

    let decoded = try OpenAIResponsesBrain.decodeSubmitTurnResult(from: envelopeData)

    XCTAssertEqual(decoded.operations.map(\.op), [.createNextAction])
    XCTAssertEqual(decoded.operations.first?.tags, ["Agendas : Manon"])
    XCTAssertEqual(decoded.flowSignal, .stay)
    XCTAssertEqual(decoded.spokenReply, "Staged that.")
  }

  func testSubmitTurnTextDecoderAcceptsPunctuationInsideJSONStrings() throws {
    let text = """
    {"operations":[],"flowSignal":"stay","spokenReply":"What would make this easier? Try asking, \\"What is the next visible move?\\"","clarifyingQuestion":null}
    """

    let decoded = try SubmitTurnResultTextDecoder.decode(text)

    XCTAssertEqual(decoded.operations, [])
    XCTAssertEqual(decoded.flowSignal, .stay)
    XCTAssertEqual(decoded.spokenReply, "What would make this easier? Try asking, \"What is the next visible move?\"")
  }

  func testSubmitTurnTextDecoderAcceptsFencedJSON() throws {
    let text = """
    ```json
    {"operations":[],"flowSignal":"stay","spokenReply":"What is the smallest next visible move?","clarifyingQuestion":null}
    ```
    """

    let decoded = try SubmitTurnResultTextDecoder.decode(text)

    XCTAssertEqual(decoded.flowSignal, .stay)
    XCTAssertEqual(decoded.spokenReply, "What is the smallest next visible move?")
  }

  func testSubmitTurnTextDecoderAcceptsPreambleBeforeJSON() throws {
    let text = """
    Here is the submit_turn result:
    {"operations":[],"flowSignal":"stay","spokenReply":"What is making this feel stuck?","clarifyingQuestion":null}
    """

    let decoded = try SubmitTurnResultTextDecoder.decode(text)

    XCTAssertEqual(decoded.flowSignal, .stay)
    XCTAssertEqual(decoded.spokenReply, "What is making this feel stuck?")
  }

  func testSubmitTurnTextDecoderAcceptsJSONStringContainingJSON() throws {
    let raw = #"{"operations":[],"flowSignal":"stay","spokenReply":"What is one tiny action?","clarifyingQuestion":null}"#
    let quoted = try String(data: JSONEncoder().encode(raw), encoding: .utf8)!

    let decoded = try SubmitTurnResultTextDecoder.decode(quoted)

    XCTAssertEqual(decoded.flowSignal, .stay)
    XCTAssertEqual(decoded.spokenReply, "What is one tiny action?")
  }
}
