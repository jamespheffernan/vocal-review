import XCTest
@testable import PithIntegrations

final class OpenAIRealtimeClientTests: XCTestCase {
  func testDecodesResponseDoneUsageAndOutputText() throws {
    let eventJSON = """
    {
      "type": "response.done",
      "response": {
        "id": "resp_test",
        "status": "completed",
        "output": [
          {
            "id": "item_test",
            "type": "message",
            "role": "assistant",
            "content": [
              {
                "type": "output_text",
                "text": "Pith realtime smoke ready."
              }
            ]
          }
        ],
        "usage": {
          "total_tokens": 253,
          "input_tokens": 132,
          "output_tokens": 121,
          "input_token_details": {
            "text_tokens": 119,
            "audio_tokens": 13,
            "image_tokens": 0,
            "cached_tokens": 64,
            "cached_tokens_details": {
              "text_tokens": 64,
              "audio_tokens": 0
            }
          },
          "output_token_details": {
            "text_tokens": 30,
            "audio_tokens": 91
          }
        }
      }
    }
    """
    let event = try OpenAIRealtimeServerEvent.decode(from: Data(eventJSON.utf8))

    guard case .responseDone(let response) = event else {
      return XCTFail("Expected response.done")
    }
    XCTAssertEqual(response.id, "resp_test")
    XCTAssertEqual(response.outputText, "Pith realtime smoke ready.")
    XCTAssertEqual(response.usage?.inputTokens, 132)
    XCTAssertEqual(response.usage?.outputAudioTokens, 91)
  }

  func testRealtimeUsageEstimatesGPTRealtime2CostByModalityAndCache() throws {
    let usage = OpenAIRealtimeUsage(
      totalTokens: 253,
      inputTokens: 132,
      outputTokens: 121,
      inputTextTokens: 119,
      inputAudioTokens: 13,
      cachedTokens: 64,
      cachedTextTokens: 64,
      outputTextTokens: 30,
      outputAudioTokens: 91
    )

    XCTAssertEqual(
      usage.estimatedCostUSD(pricing: .gptRealtime2),
      0.0072056,
      accuracy: 0.0000001
    )
  }

  func testDecodesOutputTextDeltaEventNames() throws {
    let currentEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data(#"{"type":"response.output_text.delta","delta":"hello"}"#.utf8)
    )
    let legacyEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data(#"{"type":"response.text.delta","delta":"there"}"#.utf8)
    )

    XCTAssertEqual(currentEvent, .responseOutputTextDelta("hello"))
    XCTAssertEqual(legacyEvent, .responseOutputTextDelta("there"))
  }

  func testDecodesAudioAndTranscriptEvents() throws {
    let audioEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.output_audio.delta",
        "response_id": "resp_1",
        "item_id": "item_1",
        "output_index": 0,
        "content_index": 0,
        "delta": "AAAA"
      }
      """.utf8)
    )
    let assistantTranscriptEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.output_audio_transcript.delta",
        "response_id": "resp_1",
        "item_id": "item_1",
        "output_index": 0,
        "content_index": 0,
        "delta": "Staged"
      }
      """.utf8)
    )
    let userTranscriptEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "conversation.item.input_audio_transcription.completed",
        "item_id": "user_item_1",
        "content_index": 0,
        "transcript": "Mark that done."
      }
      """.utf8)
    )

    guard case .responseOutputAudioDelta(let audio) = audioEvent else {
      return XCTFail("Expected response.output_audio.delta")
    }
    XCTAssertEqual(audio.responseID, "resp_1")
    XCTAssertEqual(audio.itemID, "item_1")
    XCTAssertEqual(audio.delta, "AAAA")

    guard case .responseOutputAudioTranscriptDelta(let assistantTranscript) = assistantTranscriptEvent else {
      return XCTFail("Expected response.output_audio_transcript.delta")
    }
    XCTAssertEqual(assistantTranscript.delta, "Staged")

    guard case .conversationInputAudioTranscriptCompleted(let userTranscript) = userTranscriptEvent else {
      return XCTFail("Expected conversation.item.input_audio_transcription.completed")
    }
    XCTAssertEqual(userTranscript.transcript, "Mark that done.")
  }

  func testRealtimeAudioSessionUpdateUsesNestedAudioVADConfiguration() throws {
    let event = OpenAIRealtimeSessionUpdateClientEvent(
      session: OpenAIRealtimeSessionConfiguration(
        model: "gpt-realtime-2",
        instructions: "Realtime test.",
        voice: "marin"
      )
    )
    let data = try JSONEncoder().encode(event)
    let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
    let session = object?["session"] as? [String: Any]
    let audio = session?["audio"] as? [String: Any]
    let input = audio?["input"] as? [String: Any]
    let inputFormat = input?["format"] as? [String: Any]
    let turnDetection = input?["turn_detection"] as? [String: Any]
    let output = audio?["output"] as? [String: Any]
    let outputFormat = output?["format"] as? [String: Any]

    XCTAssertEqual(session?["output_modalities"] as? [String], ["audio"])
    XCTAssertEqual(inputFormat?["type"] as? String, "audio/pcm")
    XCTAssertEqual(inputFormat?["rate"] as? Int, 24_000)
    XCTAssertEqual(turnDetection?["type"] as? String, "semantic_vad")
    XCTAssertEqual(outputFormat?["type"] as? String, "audio/pcm")
    XCTAssertEqual(outputFormat?["rate"] as? Int, 24_000)
    XCTAssertEqual(output?["voice"] as? String, "marin")
    XCTAssertNil(session?["input_audio_format"])
    XCTAssertNil(session?["output_audio_format"])
  }

  func testDecodesRealtimeVADSpeechEvents() throws {
    let started = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "input_audio_buffer.speech_started",
        "audio_start_ms": 120,
        "item_id": "item_1"
      }
      """.utf8)
    )
    let stopped = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "input_audio_buffer.speech_stopped",
        "audio_end_ms": 980,
        "item_id": "item_1"
      }
      """.utf8)
    )

    guard case .inputAudioBufferSpeechStarted(let startEvent) = started else {
      return XCTFail("Expected input_audio_buffer.speech_started")
    }
    XCTAssertEqual(startEvent.audioStartMS, 120)
    XCTAssertEqual(startEvent.itemID, "item_1")

    guard case .inputAudioBufferSpeechStopped(let stopEvent) = stopped else {
      return XCTFail("Expected input_audio_buffer.speech_stopped")
    }
    XCTAssertEqual(stopEvent.audioEndMS, 980)
    XCTAssertEqual(stopEvent.itemID, "item_1")
  }

  func testDecodesRealtimeFunctionCallArgumentEvents() throws {
    let addedEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.output_item.added",
        "response_id": "resp_1",
        "output_index": 0,
        "item": {
          "id": "fc_1",
          "type": "function_call",
          "name": "stage_review_turn",
          "arguments": ""
        }
      }
      """.utf8)
    )
    let deltaEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.function_call_arguments.delta",
        "response_id": "resp_1",
        "item_id": "fc_1",
        "output_index": 0,
        "delta": "{\\"result\\":"
      }
      """.utf8)
    )
    let doneEvent = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.function_call_arguments.done",
        "response_id": "resp_1",
        "output_index": 0,
        "item": {
          "id": "fc_1",
          "type": "function_call",
          "name": "stage_review_turn",
          "arguments": "{\\"result\\":{}}"
        }
      }
      """.utf8)
    )

    guard case .responseOutputItemAdded(let added) = addedEvent else {
      return XCTFail("Expected response.output_item.added")
    }
    XCTAssertEqual(added.item.id, "fc_1")
    XCTAssertEqual(added.item.name, "stage_review_turn")

    guard case .responseFunctionCallArgumentsDelta(let delta) = deltaEvent else {
      return XCTFail("Expected response.function_call_arguments.delta")
    }
    XCTAssertEqual(delta.itemID, "fc_1")
    XCTAssertEqual(delta.delta, #"{"result":"#)

    guard case .responseFunctionCallArgumentsDone(let done) = doneEvent else {
      return XCTFail("Expected response.function_call_arguments.done")
    }
    XCTAssertEqual(done.item?.arguments, #"{"result":{}}"#)
    XCTAssertEqual(done.arguments, nil)
  }

  func testDecodesTopLevelFunctionCallArgumentsDoneEvent() throws {
    let event = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.function_call_arguments.done",
        "response_id": "resp_1",
        "item_id": "fc_1",
        "output_index": 0,
        "call_id": "call_1",
        "name": "submit_turn_result",
        "arguments": "{\\"operations\\":[]}"
      }
      """.utf8)
    )

    guard case .responseFunctionCallArgumentsDone(let done) = event else {
      return XCTFail("Expected response.function_call_arguments.done")
    }
    XCTAssertEqual(done.itemID, "fc_1")
    XCTAssertEqual(done.callID, "call_1")
    XCTAssertEqual(done.name, "submit_turn_result")
    XCTAssertEqual(done.arguments, #"{"operations":[]}"#)
  }

  func testResponseDoneExposesFunctionCallArguments() throws {
    let event = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.done",
        "response": {
          "id": "resp_test",
          "status": "completed",
          "output": [
            {
              "id": "item_test",
              "type": "function_call",
              "name": "submit_turn_result",
              "call_id": "call_test",
              "arguments": "{\\"operations\\":[],\\"flowSignal\\":\\"advance\\",\\"spokenReply\\":\\"Moving on.\\",\\"clarifyingQuestion\\":null}"
            }
          ],
          "usage": {
            "total_tokens": 10,
            "input_tokens": 6,
            "output_tokens": 4
          }
        }
      }
      """.utf8)
    )

    guard case .responseDone(let response) = event else {
      return XCTFail("Expected response.done")
    }
    XCTAssertEqual(
      response.functionCallArguments(named: "submit_turn_result"),
      #"{"operations":[],"flowSignal":"advance","spokenReply":"Moving on.","clarifyingQuestion":null}"#
    )
  }

  func testPreferredResultTextUsesFunctionArgumentsOverProseText() throws {
    // Real-data-dry-run regression: the model narrated prose text AND called the tool in one
    // response; preferring the prose fed the submit-turn decoder garbage. Function-call
    // arguments must win whenever present.
    let event = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.done",
        "response": {
          "id": "resp_test",
          "status": "completed",
          "output": [
            {
              "id": "item_text",
              "type": "message",
              "content": [{"type": "output_text", "text": "Let me record that for you."}]
            },
            {
              "id": "item_call",
              "type": "function_call",
              "name": "submit_turn_result",
              "call_id": "call_test",
              "arguments": "{\\"operations\\":[],\\"flowSignal\\":\\"stay\\",\\"spokenReply\\":\\"Noted.\\",\\"clarifyingQuestion\\":null}"
            }
          ]
        }
      }
      """.utf8)
    )

    guard case .responseDone(let response) = event else {
      return XCTFail("Expected response.done")
    }
    XCTAssertEqual(
      OpenAIRealtimeClient.preferredResultText(response: response, deltas: ["Let me ", "record that."]),
      #"{"operations":[],"flowSignal":"stay","spokenReply":"Noted.","clarifyingQuestion":null}"#
    )
    XCTAssertNoThrow(
      try SubmitTurnResultTextDecoder.decode(
        OpenAIRealtimeClient.preferredResultText(response: response, deltas: [])
      )
    )
  }

  func testPreferredResultTextFallsBackToProseWithoutFunctionCall() throws {
    let event = try OpenAIRealtimeServerEvent.decode(
      from: Data("""
      {
        "type": "response.done",
        "response": {
          "id": "resp_test",
          "status": "completed",
          "output": [
            {
              "id": "item_text",
              "type": "message",
              "content": [{"type": "output_text", "text": "Pith realtime smoke ready."}]
            }
          ]
        }
      }
      """.utf8)
    )

    guard case .responseDone(let response) = event else {
      return XCTFail("Expected response.done")
    }
    XCTAssertEqual(
      OpenAIRealtimeClient.preferredResultText(response: response, deltas: []),
      "Pith realtime smoke ready."
    )
  }

  func testRealtimeCoachUsesSubmitTurnFunctionTool() throws {
    XCTAssertTrue(OpenAIRealtimeCoachBrain.defaultInstructions.contains("submit_turn_result function"))

    let toolData = try JSONEncoder.pith.encode(OpenAIRealtimeCoachBrain.submitTurnResultTool)
    let toolJSON = try XCTUnwrap(String(data: toolData, encoding: .utf8))
    XCTAssertTrue(toolJSON.contains(#""name":"submit_turn_result""#))
    XCTAssertTrue(toolJSON.contains(#""operations""#))
    XCTAssertTrue(toolJSON.contains(#""flowSignal""#))
  }
}
