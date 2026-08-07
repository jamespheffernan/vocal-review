import XCTest
@testable import PithCore
@testable import PithIntegrations

final class OpenRouterCoachBrainTests: XCTestCase {
  func testSpokenRequestUsesDefaultGemmaModelWithoutResponseFormat() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract", timeoutSeconds: 12)
    )

    let data = try brain.makeSpokenRequestData(context: Self.context)
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

    XCTAssertEqual(object["model"] as? String, "google/gemma-4-31b-it")
    XCTAssertNil(object["response_format"])
    XCTAssertNil(object["include_reasoning"])
    let reasoning = try XCTUnwrap(object["reasoning"] as? [String: Any])
    XCTAssertEqual(reasoning["effort"] as? String, "none")
    XCTAssertEqual(reasoning["exclude"] as? Bool, true)
    let messages = try XCTUnwrap(object["messages"] as? [[String: Any]])
    XCTAssertEqual(messages.first?["role"] as? String, "system")
    XCTAssertEqual(messages.first?["content"] as? String, "Speak")
  }

  func testSpokenRequestOmitsUnsupportedOptionalParameters() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(
        apiKey: "test-key",
        spokenInstructions: "Speak",
        editInstructions: "Extract",
        spokenSupportedParameters: ["max_tokens"]
      )
    )

    let data = try brain.makeSpokenRequestData(context: Self.context)
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

    XCTAssertEqual(object["model"] as? String, "google/gemma-4-31b-it")
    XCTAssertEqual((object["max_tokens"] as? NSNumber)?.intValue, 500)
    XCTAssertNil(object["temperature"])
    XCTAssertNil(object["reasoning"])
  }

  func testEditRequestUsesStrictJSONSchemaResponseFormat() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract")
    )

    let data = try brain.makeEditRequestData(
      context: Self.context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let responseFormat = try XCTUnwrap(object["response_format"] as? [String: Any])
    let jsonSchema = try XCTUnwrap(responseFormat["json_schema"] as? [String: Any])
    let schema = try XCTUnwrap(jsonSchema["schema"] as? [String: Any])
    let provider = try XCTUnwrap(object["provider"] as? [String: Any])
    let reasoning = try XCTUnwrap(object["reasoning"] as? [String: Any])

    XCTAssertEqual(object["model"] as? String, "google/gemma-4-31b-it")
    XCTAssertNil(object["include_reasoning"])
    XCTAssertEqual(provider["require_parameters"] as? Bool, true)
    XCTAssertNil(reasoning["effort"])
    XCTAssertEqual(reasoning["exclude"] as? Bool, true)
    XCTAssertEqual(responseFormat["type"] as? String, "json_schema")
    XCTAssertEqual(jsonSchema["name"] as? String, "pith_edit_extraction")
    XCTAssertEqual(jsonSchema["strict"] as? Bool, true)
    XCTAssertEqual(schema["additionalProperties"] as? Bool, false)
    let required = try XCTUnwrap(schema["required"] as? [String])
    XCTAssertEqual(Set(required), Set(["operations", "flowSignal", "clarifyingQuestion"]))
    let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
    let operations = try XCTUnwrap(properties["operations"] as? [String: Any])
    let items = try XCTUnwrap(operations["items"] as? [String: Any])
    let operationProperties = try XCTUnwrap(items["properties"] as? [String: Any])
    let targetRef = try XCTUnwrap(operationProperties["targetRef"] as? [String: Any])
    let confidence = try XCTUnwrap(operationProperties["confidence"] as? [String: Any])
    let status = try XCTUnwrap(operationProperties["status"] as? [String: Any])
    let statusValues = try XCTUnwrap(status["enum"] as? [String])
    XCTAssertEqual(targetRef["type"] as? String, "string")
    XCTAssertEqual(confidence["type"] as? String, "number")
    XCTAssertEqual(confidence["minimum"] as? Int, 0)
    XCTAssertEqual(confidence["maximum"] as? Int, 1)
    XCTAssertTrue(statusValues.contains(""))
    let messages = try XCTUnwrap(object["messages"] as? [[String: Any]])
    let userMessage = try XCTUnwrap(messages.last?["content"] as? String)
    XCTAssertFalse(userMessage.contains("Golden edit examples"))
  }

  func testEditRequestConstrainsRefsAndTagsToTurnContext() throws {
    let context = Self.schemaContext
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract")
    )

    let data = try brain.makeEditRequestData(
      context: context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let responseFormat = try XCTUnwrap(object["response_format"] as? [String: Any])
    let jsonSchema = try XCTUnwrap(responseFormat["json_schema"] as? [String: Any])
    let schema = try XCTUnwrap(jsonSchema["schema"] as? [String: Any])
    let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
    let operations = try XCTUnwrap(properties["operations"] as? [String: Any])
    let items = try XCTUnwrap(operations["items"] as? [String: Any])
    let operationProperties = try XCTUnwrap(items["properties"] as? [String: Any])
    let targetRef = try XCTUnwrap(operationProperties["targetRef"] as? [String: Any])
    let destinationRef = try XCTUnwrap(operationProperties["destinationRef"] as? [String: Any])
    let tags = try XCTUnwrap(operationProperties["tags"] as? [String: Any])
    let tagItems = try XCTUnwrap(tags["items"] as? [String: Any])

    XCTAssertEqual(Set(try XCTUnwrap(targetRef["enum"] as? [String])), Set(["", "P1", "S1", "T1", "T2"]))
    XCTAssertEqual(Set(try XCTUnwrap(destinationRef["enum"] as? [String])), Set(["", "D1", "D2"]))
    XCTAssertEqual(Set(try XCTUnwrap(tagItems["enum"] as? [String])), Set(["Computer", "Waiting : Reply"]))
  }

  func testEditRequestHidesPendingConfirmationOperationsWhenNoPendingRowsExist() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract")
    )

    let data = try brain.makeEditRequestData(
      context: Self.schemaContext,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let operationValues = try Self.operationEnumValues(from: object)

    XCTAssertFalse(operationValues.contains(OperationKind.confirmPending.rawValue))
    XCTAssertFalse(operationValues.contains(OperationKind.declinePending.rawValue))
  }

  func testEditRequestExposesPendingConfirmationOperationsWhenPendingRowsExist() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract")
    )

    let data = try brain.makeEditRequestData(
      context: Self.pendingConfirmationSchemaContext,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let operationValues = try Self.operationEnumValues(from: object)

    XCTAssertTrue(operationValues.contains(OperationKind.confirmPending.rawValue))
    XCTAssertTrue(operationValues.contains(OperationKind.declinePending.rawValue))
  }

  func testEditRequestRestrictsPendingConfirmationTargetsToPendingStagedRefs() throws {
    var context = Self.pendingConfirmationSchemaContext
    context.stagedBuffer.append(
      LLMStagedContext(
        ref: "S2",
        op: .createNextAction,
        title: "Email Priya",
        state: .staged,
        targetKind: .project,
        targetID: "project-1",
        targetName: "Current project"
      )
    )
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract")
    )

    let data = try brain.makeEditRequestData(
      context: context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let pendingVariant = try Self.pendingConfirmationOperationVariant(from: object)
    let properties = try XCTUnwrap(pendingVariant["properties"] as? [String: Any])
    let targetRef = try XCTUnwrap(properties["targetRef"] as? [String: Any])
    let op = try XCTUnwrap(properties["op"] as? [String: Any])
    let targetValues = try XCTUnwrap(targetRef["enum"] as? [String])
    let opValues = try XCTUnwrap(op["enum"] as? [String])

    XCTAssertEqual(Set(opValues), Set([OperationKind.confirmPending.rawValue, OperationKind.declinePending.rawValue]))
    XCTAssertEqual(targetValues, ["S1"])
    XCTAssertFalse(targetValues.contains(""))
    XCTAssertFalse(targetValues.contains("S2"))
    XCTAssertFalse(targetValues.contains("P1"))
    XCTAssertFalse(targetValues.contains("T1"))
  }

  func testEditRequestDerivesPendingConfirmationTargetsFromStagedLedger() throws {
    var context = Self.pendingConfirmationSchemaContext
    context.pendingConfirmations = []
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract")
    )

    let data = try brain.makeEditRequestData(
      context: context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let pendingVariant = try Self.pendingConfirmationOperationVariant(from: object)
    let properties = try XCTUnwrap(pendingVariant["properties"] as? [String: Any])
    let targetRef = try XCTUnwrap(properties["targetRef"] as? [String: Any])
    let targetValues = try XCTUnwrap(targetRef["enum"] as? [String])
    let messages = try XCTUnwrap(object["messages"] as? [[String: String]])
    let userMessage = try XCTUnwrap(messages.first { $0["role"] == "user" })
    let content = try XCTUnwrap(userMessage["content"])

    XCTAssertEqual(targetValues, ["S1"])
    XCTAssertTrue(content.contains(#""pendingConfirmations":[{"#))
    XCTAssertTrue(content.contains(#""summary":"Drop task""#))
  }

  func testGoldenExemplarSelectorExcludesHeldOutFixtures() throws {
    let fixture = try Self.makeTempGoldenFixture()

    let exemplars = try GoldenEditExemplarSelector.select(
      manifestURL: fixture.manifestURL,
      count: 6
    )

    XCTAssertFalse(exemplars.isEmpty)
    XCTAssertTrue(exemplars.allSatisfy { $0.heldOut == false })
    XCTAssertFalse(exemplars.contains { $0.fixtureID == "held-out-fixture" })
  }

  func testDefaultSpokenPromptDoesNotLeakCanaryScenarioAnswers() throws {
    let promptURL = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("docs/coach/coach-system-prompt-v5.txt")
    let prompt = try String(contentsOf: promptURL, encoding: .utf8)
    let leakedScenarioStrings = [
      "Trace suspicious ledger row back to source artifact",
      "Publish strong packet to Turf Review",
      "Capture side-door outreach angles for the top two roles",
      "Review flagged backlog",
      "Open installed Pith app and confirm first coach reply",
    ]

    for leakedString in leakedScenarioStrings {
      XCTAssertFalse(
        prompt.contains(leakedString),
        "Shipping v5 prompt leaks an eval scenario answer string: \(leakedString)"
      )
    }
    XCTAssertTrue(prompt.contains("Email three plumbers asking for a quote"))
    XCTAssertTrue(prompt.contains("Clear the boxes off the left bay"))
  }

  func testGoldenExemplarSelectorBiasesHardTurns() throws {
    let fixture = try Self.makeTempGoldenFixture()

    let exemplars = try GoldenEditExemplarSelector.select(
      manifestURL: fixture.manifestURL,
      count: 1
    )

    XCTAssertEqual(exemplars.first?.fixtureID, "hard-fixture")
    XCTAssertEqual(exemplars.first?.utterance, "Actually, scratch that.")
    XCTAssertTrue(exemplars.first?.renderedJSON.contains("\"op\" : \"retract\"") == true)
  }

  func testGoldenExemplarSelectorIncludesProjectShapeClarificationCounterexample() throws {
    let fixture = try Self.makeTempGoldenFixture()

    let exemplars = try GoldenEditExemplarSelector.select(
      manifestURL: fixture.manifestURL,
      count: 3
    )

    let internalPlanningExample = exemplars.first {
      $0.fixtureID == "project-shape-fixture" && $0.utterance == "Decide what the categories should be."
    }
    let example = try XCTUnwrap(internalPlanningExample)
    XCTAssertEqual(example.flowSignal, .clarify)
    XCTAssertTrue(example.renderedJSON.contains("\"operations\" : [\n\n  ]"))
    XCTAssertTrue(example.forbiddenOperations.contains(.createProject))
    XCTAssertTrue(example.forbiddenOperations.contains(.createNextAction))
  }

  func testEditRequestInjectsGoldenExemplarsWhenConfigured() throws {
    let fixture = try Self.makeTempGoldenFixture()
    let brain = OpenRouterCoachBrain(
      configuration: .init(
        apiKey: "test-key",
        spokenInstructions: "Speak",
        editInstructions: "Extract",
        exemplarCount: 2,
        exemplarManifestURL: fixture.manifestURL
      )
    )

    let data = try brain.makeEditRequestData(
      context: Self.context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let messages = try XCTUnwrap(object["messages"] as? [[String: Any]])
    let userMessage = try XCTUnwrap(messages.last?["content"] as? String)

    XCTAssertTrue(userMessage.contains("Golden edit examples (non-held-out):"))
    XCTAssertTrue(userMessage.contains("Expected JSON:"))
    XCTAssertTrue(userMessage.contains("Expected behavior:"))
    XCTAssertTrue(userMessage.contains("\"operations\""))
    XCTAssertTrue(userMessage.contains("\"op\" : \"retract\""))
    XCTAssertTrue(userMessage.contains("\"targetRef\" : \"S1\""))
    XCTAssertFalse(userMessage.contains("held-out-fixture"))
  }

  func testEditRequestOmitsUnsupportedOptionalParameters() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(
        apiKey: "test-key",
        spokenInstructions: "Speak",
        editInstructions: "Extract",
        editRequestPolicy: .init(id: .schemaNoReasoningParam),
        editSupportedParameters: ["max_tokens", "response_format", "structured_outputs"]
      )
    )

    let data = try brain.makeEditRequestData(
      context: Self.context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let effectivePolicy = brain.effectiveEditRequestPolicy()

    XCTAssertNil(object["temperature"])
    XCTAssertNil(object["reasoning"])
    XCTAssertNotNil(object["response_format"])
    XCTAssertEqual(effectivePolicy.policyID, "schema-no-reasoning-param")
    XCTAssertEqual(effectivePolicy.responseFormat, "json_schema")
    XCTAssertFalse(effectivePolicy.sentTemperature)
    XCTAssertNil(effectivePolicy.reasoningMode)
  }

  func testEditRequestCanSendLowReasoningWhenSupported() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(
        apiKey: "test-key",
        spokenInstructions: "Speak",
        editInstructions: "Extract",
        editRequestPolicy: .init(id: .strictLowReasoning),
        editSupportedParameters: ["max_tokens", "response_format", "structured_outputs", "temperature", "reasoning"]
      )
    )

    let data = try brain.makeEditRequestData(
      context: Self.context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let reasoning = try XCTUnwrap(object["reasoning"] as? [String: Any])
    let effectivePolicy = brain.effectiveEditRequestPolicy()

    XCTAssertEqual(reasoning["effort"] as? String, "low")
    XCTAssertEqual(reasoning["exclude"] as? Bool, true)
    XCTAssertEqual(effectivePolicy.reasoningMode, "low")
  }

  func testEditRequestOmitsUnsupportedReasoningEffort() throws {
    let brain = OpenRouterCoachBrain(
      configuration: .init(
        apiKey: "test-key",
        spokenInstructions: "Speak",
        editInstructions: "Extract",
        editRequestPolicy: .init(id: .strictMediumReasoning),
        editSupportedParameters: ["max_tokens", "response_format", "structured_outputs", "temperature", "reasoning"],
        editReasoningSupportedEfforts: ["high", "xhigh"]
      )
    )

    let data = try brain.makeEditRequestData(
      context: Self.context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )
    let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let reasoning = try XCTUnwrap(object["reasoning"] as? [String: Any])
    let effectivePolicy = brain.effectiveEditRequestPolicy()

    XCTAssertNil(reasoning["effort"])
    XCTAssertEqual(reasoning["exclude"] as? Bool, true)
    XCTAssertEqual(effectivePolicy.reasoningMode, "exclude")
  }

  func testModelCatalogParsesSupportedParameters() throws {
    let data = """
    {
      "data": [
        {
          "id": "openai/gpt-5.4-mini",
          "name": "OpenAI: GPT-5.4 Mini",
          "supported_parameters": ["max_tokens", "response_format", "reasoning"],
          "pricing": {"prompt": "0.00000075", "completion": "0.0000045"},
          "reasoning": {
            "mandatory": false,
            "default_enabled": true,
            "supported_efforts": ["high", "medium", "low"],
            "default_effort": "medium"
          }
        }
      ]
    }
    """.data(using: .utf8)!

    let snapshot = try JSONDecoder().decode(OpenRouterModelCatalogSnapshot.self, from: data)
    let model = try XCTUnwrap(snapshot.model(id: "openai/gpt-5.4-mini"))

    XCTAssertEqual(model.supportedParameterSet, ["max_tokens", "response_format", "reasoning"])
    XCTAssertEqual(model.pricing?.completion, "0.0000045")
    XCTAssertEqual(model.reasoning?.defaultEnabled, true)
    XCTAssertEqual(model.reasoning?.supportedEffortSet, ["high", "medium", "low"])
    XCTAssertEqual(model.reasoning?.defaultEffort, "medium")
  }

  func testDecodesChatCompletionContent() throws {
    let result: [String: Any] = [
      "operations": [],
      "clarifyingQuestion": NSNull()
    ]
    let resultData = try JSONSerialization.data(withJSONObject: result)
    let resultText = String(data: resultData, encoding: .utf8)!
    let envelope: [String: Any] = [
      "choices": [
        ["message": ["content": resultText]]
      ]
    ]
    let envelopeData = try JSONSerialization.data(withJSONObject: envelope)

    let content = try OpenRouterCoachBrain.decodeChatMessageContent(from: envelopeData)
    let decoded = try EditExtractionResultTextDecoder.decode(content)

    XCTAssertEqual(decoded.operations, [])
    XCTAssertNil(decoded.clarifyingQuestion)
  }

  func testDecodesContentBlockResponseVariants() throws {
    let envelope: [String: Any] = [
      "choices": [
        [
          "message": [
            "content": [
              ["type": "text", "text": "{\"operations\":[],\"clarifyingQuestion\":null}"]
            ]
          ]
        ]
      ]
    ]
    let envelopeData = try JSONSerialization.data(withJSONObject: envelope)

    let content = try OpenRouterCoachBrain.decodeChatMessageContent(from: envelopeData)
    let decoded = try EditExtractionResultTextDecoder.decode(content)

    XCTAssertEqual(decoded.operations, [])
    XCTAssertNil(decoded.clarifyingQuestion)
  }

  func testEditExtractionDecoderToleratesNonCanonicalFlowSignal() throws {
    // Hosted glm-5.2 reproduction: the model wrapped a valid edit payload in a markdown fence and
    // used a non-canonical flowSignal ("continue"). The decoder must keep the operations rather than
    // throw the whole turn away over the advisory flowSignal.
    let content = """
    ```json
    {
      "operations": [
        {
          "op": "markTaskDone",
          "targetRef": "T1",
          "destinationRef": "",
          "title": "",
          "tags": [],
          "date": "",
          "note": "",
          "projectStatus": "",
          "deferDate": ""
        }
      ],
      "flowSignal": "continue",
      "clarifyingQuestion": ""
    }
    ```
    """

    let decoded = try EditExtractionResultTextDecoder.decode(content)

    XCTAssertEqual(decoded.operations.map(\.op), [.markTaskDone])
    XCTAssertEqual(decoded.operations.first?.targetRef, "T1")
    XCTAssertNil(decoded.flowSignal)
    XCTAssertNil(decoded.clarifyingQuestion)
  }

  func testSubmitTurnDecoderDefaultsNonCanonicalFlowSignalToStay() throws {
    let content = """
    {
      "operations": [],
      "flowSignal": "continue",
      "spokenReply": "Okay.",
      "clarifyingQuestion": ""
    }
    """

    let decoded = try SubmitTurnResultTextDecoder.decode(content)

    XCTAssertEqual(decoded.operations, [])
    XCTAssertEqual(decoded.flowSignal, .stay)
  }

  func testEditExtractionDecoderAcceptsOpenRouterEmptyStringSentinels() throws {
    let text = """
    {
      "operations": [
        {
          "op": "setProjectStatus",
          "targetRef": "P1",
          "destinationRef": "",
          "title": "",
          "text": "",
          "date": "",
          "status": "onHold",
          "tags": [],
          "needsConfirmation": false,
          "confidence": 0.91
        }
      ],
      "clarifyingQuestion": ""
    }
    """

    let decoded = try EditExtractionResultTextDecoder.decode(text)

    XCTAssertEqual(decoded.operations.map(\.op), [.setProjectStatus])
    XCTAssertEqual(decoded.operations.first?.targetRef, "P1")
    XCTAssertNil(decoded.operations.first?.destinationRef)
    XCTAssertNil(decoded.operations.first?.title)
    XCTAssertNil(decoded.operations.first?.text)
    XCTAssertNil(decoded.operations.first?.date)
    XCTAssertEqual(decoded.operations.first?.status, .onHold)
    XCTAssertNil(decoded.clarifyingQuestion)
  }

  func testEditExtractionDecoderTreatsVagueDatesAsUnresolved() throws {
    let text = """
    {
      "operations": [
        {
          "op": "setDeferDate",
          "targetRef": "P1",
          "destinationRef": "",
          "title": "",
          "text": "",
          "date": "spring",
          "status": "",
          "tags": [],
          "needsConfirmation": false,
          "confidence": 0.89
        }
      ],
      "clarifyingQuestion": ""
    }
    """

    let decoded = try EditExtractionResultTextDecoder.decode(text)

    XCTAssertEqual(decoded.operations.map(\.op), [.setDeferDate])
    XCTAssertNil(decoded.operations.first?.date)
    XCTAssertNil(decoded.operations.first?.status)
    XCTAssertNil(decoded.clarifyingQuestion)
  }

  func testInvalidEditJSONThrowsProviderTraceWithExcerpt() async throws {
    let session = Self.stubbedSession(
      statusCode: 200,
      body: """
      {"choices":[{"message":{"content":"not json"}}]}
      """
    )
    defer { StubURLProtocol.requestHandler = nil }
    let brain = OpenRouterCoachBrain(
      configuration: .init(
        apiKey: "test-key",
        editModel: "deepseek/deepseek-chat-v4",
        spokenInstructions: "Speak",
        editInstructions: "Extract"
      ),
      session: session
    )

    do {
      _ = try await brain.extractEdits(
        Self.context,
        spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
      )
      XCTFail("Expected invalid JSON trace error")
    } catch let error as ProviderCallTraceError {
      XCTAssertEqual(error.trace.providerID, "openrouter")
      XCTAssertEqual(error.trace.modelID, "deepseek/deepseek-chat-v4")
      XCTAssertEqual(error.trace.lane, .editExtraction)
      XCTAssertEqual(error.trace.outcome, .failure)
      XCTAssertEqual(error.trace.statusCode, 200)
      XCTAssertEqual(error.trace.errorClass, "invalidJSON")
      XCTAssertEqual(error.trace.responseExcerpt, "not json")
    } catch {
      XCTFail("Unexpected error: \(error)")
    }
  }

  func testInvalidEditJSONRepairedOnSecondAttempt() async throws {
    let validContent = """
    {"operations": [], "flowSignal": "stay", "clarifyingQuestion": ""}
    """
    var capturedBodies: [Data] = []
    StubURLProtocol.requestHandler = { request in
      capturedBodies.append(request.streamedBody ?? Data())
      let content = capturedBodies.count == 1 ? "not json" : validContent
      let body = try JSONEncoder().encode(["choices": [["message": ["content": content]]]])
      let response = HTTPURLResponse(
        url: request.url!,
        statusCode: 200,
        httpVersion: "HTTP/1.1",
        headerFields: ["Content-Type": "application/json"]
      )!
      return (response, body)
    }
    defer { StubURLProtocol.requestHandler = nil }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [StubURLProtocol.self]
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract"),
      session: URLSession(configuration: configuration),
      transientRetryDelaySeconds: 0
    )

    let result = try await brain.extractEdits(
      Self.context,
      spokenTurn: SpokenCoachTurn(spokenReply: "Staged that.", flowSignal: .stay)
    )

    XCTAssertEqual(result.operations, [])
    XCTAssertEqual(result.providerCallTraces.count, 2)
    XCTAssertEqual(result.providerCallTraces.first?.outcome, .failure)
    XCTAssertEqual(result.providerCallTraces.first?.errorClass, "invalidJSON")
    XCTAssertEqual(result.providerCallTraces.last?.outcome, .success)

    XCTAssertEqual(capturedBodies.count, 2)
    let repairBody = String(data: capturedBodies[1], encoding: .utf8) ?? ""
    XCTAssertTrue(repairBody.contains("could not be decoded"))
    XCTAssertTrue(repairBody.contains("not json"))
  }

  func testTransientServerErrorRetriedOnce() async throws {
    var callCount = 0
    StubURLProtocol.requestHandler = { request in
      callCount += 1
      let statusCode = callCount == 1 ? 503 : 200
      let body = callCount == 1
        ? Data(#"{"error":"overloaded"}"#.utf8)
        : try JSONEncoder().encode(["choices": [["message": ["content": "Staged that."]]]])
      let response = HTTPURLResponse(
        url: request.url!,
        statusCode: statusCode,
        httpVersion: "HTTP/1.1",
        headerFields: ["Content-Type": "application/json"]
      )!
      return (response, body)
    }
    defer { StubURLProtocol.requestHandler = nil }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [StubURLProtocol.self]
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract"),
      session: URLSession(configuration: configuration),
      transientRetryDelaySeconds: 0
    )

    let turn = try await brain.makeSpokenTurn(Self.context)

    XCTAssertEqual(callCount, 2)
    XCTAssertEqual(turn.spokenReply, "Staged that.")
    XCTAssertEqual(turn.providerCallTraces.count, 2)
    XCTAssertEqual(turn.providerCallTraces.first?.outcome, .failure)
    XCTAssertEqual(turn.providerCallTraces.first?.statusCode, 503)
    XCTAssertEqual(turn.providerCallTraces.last?.outcome, .success)
  }

  func testClientErrorIsNotRetried() async {
    var callCount = 0
    StubURLProtocol.requestHandler = { request in
      callCount += 1
      let response = HTTPURLResponse(
        url: request.url!,
        statusCode: 400,
        httpVersion: "HTTP/1.1",
        headerFields: ["Content-Type": "application/json"]
      )!
      return (response, Data(#"{"error":"bad request"}"#.utf8))
    }
    defer { StubURLProtocol.requestHandler = nil }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [StubURLProtocol.self]
    let brain = OpenRouterCoachBrain(
      configuration: .init(apiKey: "test-key", spokenInstructions: "Speak", editInstructions: "Extract"),
      session: URLSession(configuration: configuration),
      transientRetryDelaySeconds: 0
    )

    do {
      _ = try await brain.makeSpokenTurn(Self.context)
      XCTFail("Expected client error")
    } catch let error as ProviderCallTraceError {
      XCTAssertEqual(error.trace.statusCode, 400)
      XCTAssertEqual(callCount, 1)
    } catch {
      XCTFail("Unexpected error: \(error)")
    }
  }

  func testMissingAPIKeyThrowsBeforeNetwork() async {
    let brain = OpenRouterCoachBrain(configuration: .init(apiKey: "", spokenInstructions: "Speak", editInstructions: "Extract"))

    do {
      _ = try await brain.makeSpokenTurn(Self.context)
      XCTFail("Expected missing API key error")
    } catch let error as OpenRouterCoachBrainError {
      XCTAssertEqual(error, .missingAPIKey)
    } catch {
      XCTFail("Unexpected error: \(error)")
    }
  }

  private static var context: TurnContextEnvelope {
    TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReviewSession.previewStageA().snapshot.focus,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "Search logs for first coach reply",
      asrConfidence: 1,
      reviewDate: Date(timeIntervalSince1970: 1_781_289_600),
      reviewDay: "Saturday",
      signals: [ReviewSignal(kind: .sharedContext, text: "2 projects have Phone actions.")]
    )
  }

  private static var schemaContext: TurnContextEnvelope {
    TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(
        project: LLMProjectContext(
          ref: "P1",
          id: "project-id",
          name: "Project",
          folder: nil,
          status: .active,
          remaining: 2,
          stalled: false,
          lastReviewed: nil,
          nextReview: nil,
          added: nil,
          modified: nil,
          deferDate: nil,
          dueDate: nil,
          recentlyCompletedTaskCount: 0
        ),
        tasks: [
          LLMTaskContext(ref: "T1", id: "task-1", name: "Call Alex", flagged: false, tags: ["Computer"]),
          LLMTaskContext(ref: "T2", id: "task-2", name: "Email report", flagged: false, tags: [])
        ],
        obsidianExcerpt: nil
      ),
      availableTags: [
        OmniFocusTagSnapshot(id: "tag-1", name: "Computer", path: "Computer"),
        OmniFocusTagSnapshot(id: "tag-2", name: "Reply", path: "Waiting : Reply")
      ],
      routingDestinations: [
        LLMRoutingDestinationContext(ref: "D1", id: "dest-1", name: "Single Actions", kind: .singleActionList),
        LLMRoutingDestinationContext(ref: "D2", id: "dest-2", name: "Project", kind: .project)
      ],
      stagedBuffer: [
        LLMStagedContext(ref: "S1", op: .dropTask, title: "Drop task")
      ],
      recentTurns: [],
      utterance: "Tag that Computer",
      asrConfidence: 1,
      reviewDate: Date(timeIntervalSince1970: 1_781_289_600),
      reviewDay: "Saturday"
    )
  }

  private static var pendingConfirmationSchemaContext: TurnContextEnvelope {
    var context = schemaContext
    context.subStep = .confirming
    context.stagedBuffer = [
      LLMStagedContext(
        ref: "S1",
        op: .dropTask,
        title: "Drop task",
        state: .pendingConfirmation,
        targetKind: .task,
        targetID: "task-1",
        targetName: "Call Alex"
      )
    ]
    context.pendingConfirmations = context.stagedBuffer.compactMap(LLMPendingConfirmationContext.init(staged:))
    return context
  }

  private static func operationEnumValues(from object: [String: Any]) throws -> [String] {
    try operationVariants(from: object).flatMap { variant in
      let operationProperties = try XCTUnwrap(variant["properties"] as? [String: Any])
      let op = try XCTUnwrap(operationProperties["op"] as? [String: Any])
      return try XCTUnwrap(op["enum"] as? [String])
    }
  }

  private static func pendingConfirmationOperationVariant(from object: [String: Any]) throws -> [String: Any] {
    let variants = try operationVariants(from: object)
    return try XCTUnwrap(
      variants.first { variant in
        guard
          let operationProperties = variant["properties"] as? [String: Any],
          let op = operationProperties["op"] as? [String: Any],
          let values = op["enum"] as? [String]
        else {
          return false
        }
        return Set(values) == Set([OperationKind.confirmPending.rawValue, OperationKind.declinePending.rawValue])
      }
    )
  }

  private static func operationVariants(from object: [String: Any]) throws -> [[String: Any]] {
    let responseFormat = try XCTUnwrap(object["response_format"] as? [String: Any])
    let jsonSchema = try XCTUnwrap(responseFormat["json_schema"] as? [String: Any])
    let schema = try XCTUnwrap(jsonSchema["schema"] as? [String: Any])
    let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
    let operations = try XCTUnwrap(properties["operations"] as? [String: Any])
    let items = try XCTUnwrap(operations["items"] as? [String: Any])
    if let oneOf = items["oneOf"] as? [[String: Any]] {
      return oneOf
    }
    return [items]
  }

  private static func makeTempGoldenFixture(
    file: StaticString = #filePath,
    line: UInt = #line
  ) throws -> (manifestURL: URL, directoryURL: URL) {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent("OpenRouterCoachBrainTests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let easyURL = directory.appendingPathComponent("easy.jsonl")
    let hardURL = directory.appendingPathComponent("hard.jsonl")
    let projectShapeURL = directory.appendingPathComponent("project-shape.jsonl")
    let heldOutURL = directory.appendingPathComponent("held-out.jsonl")
    let manifestURL = directory.appendingPathComponent("corpus-manifest.json")

    try """
    {"utterance":"Add call Alex.","expected_operations":["createNextAction"],"expected_operation_assertions":[{"op":"createNextAction","target":"currentProject","title":"Call Alex"}],"expected_flow_signal":"stay"}
    """.write(to: easyURL, atomically: true, encoding: .utf8)
    try """
    {"utterance":"Actually, scratch that.","expected_operations":["retract"],"expected_operation_assertions":[{"op":"retract","target":"latestStagedChange","stagedRef":"latestStagedChange"}],"expected_flow_signal":"stay"}
    """.write(to: hardURL, atomically: true, encoding: .utf8)
    try """
    {"utterance":"This is a project.","expected_operations":[],"forbidden_operations":["createProject","createNextAction"],"expected_flow_signal":"clarify","required_spoken_phrases":["what does done look like"]}
    {"utterance":"Done means the folders are easier to understand.","expected_operations":[],"forbidden_operations":["createProject","createNextAction"],"expected_flow_signal":"clarify","required_spoken_phrases":["first physical step"]}
    {"utterance":"Decide what the categories should be.","expected_operations":[],"forbidden_operations":["createProject","createNextAction"],"expected_flow_signal":"clarify"}
    """.write(to: projectShapeURL, atomically: true, encoding: .utf8)
    try """
    {"utterance":"Change the due date to next Friday.","expected_operations":["setDueDate"],"expected_operation_assertions":[{"op":"setDueDate","target":"currentTask","date_source":"relative"}],"expected_flow_signal":"stay"}
    """.write(to: heldOutURL, atomically: true, encoding: .utf8)
    try """
    {
      "fixtures": [
        {
          "id": "easy-fixture",
          "path": "\(easyURL.path)",
          "held_out": false,
          "behavior_tags": ["next-action-quality"]
        },
        {
          "id": "hard-fixture",
          "path": "\(hardURL.path)",
          "held_out": false,
          "behavior_tags": ["correction", "routing-retarget"]
        },
        {
          "id": "project-shape-fixture",
          "path": "\(projectShapeURL.path)",
          "held_out": false,
          "behavior_tags": ["project-shape-disambiguation"]
        },
        {
          "id": "held-out-fixture",
          "path": "\(heldOutURL.path)",
          "held_out": true,
          "behavior_tags": ["held-out-offscript", "due-date"]
        }
      ]
    }
    """.write(to: manifestURL, atomically: true, encoding: .utf8)

    XCTAssertTrue(FileManager.default.fileExists(atPath: manifestURL.path), file: file, line: line)
    return (manifestURL, directory)
  }

  private static func stubbedSession(statusCode: Int, body: String) -> URLSession {
    StubURLProtocol.requestHandler = { request in
      let response = HTTPURLResponse(
        url: request.url ?? URL(string: "https://openrouter.ai")!,
        statusCode: statusCode,
        httpVersion: "HTTP/1.1",
        headerFields: ["Content-Type": "application/json"]
      )!
      return (response, Data(body.utf8))
    }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [StubURLProtocol.self]
    return URLSession(configuration: configuration)
  }
}

private extension URLRequest {
  /// URLProtocol receives POST bodies as httpBodyStream, not httpBody.
  var streamedBody: Data? {
    if let httpBody { return httpBody }
    guard let stream = httpBodyStream else { return nil }
    stream.open()
    defer { stream.close() }
    var data = Data()
    let bufferSize = 16_384
    var buffer = [UInt8](repeating: 0, count: bufferSize)
    while stream.hasBytesAvailable {
      let read = stream.read(&buffer, maxLength: bufferSize)
      guard read > 0 else { break }
      data.append(buffer, count: read)
    }
    return data
  }
}

private final class StubURLProtocol: URLProtocol {
  static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

  override class func canInit(with request: URLRequest) -> Bool {
    true
  }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {
    guard let requestHandler = Self.requestHandler else {
      client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
      return
    }
    do {
      let (response, data) = try requestHandler(request)
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: data)
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  override func stopLoading() {}
}
