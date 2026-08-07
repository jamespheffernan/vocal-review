import Foundation

public struct OpenAIRealtimeSessionUpdateClientEvent: Encodable, Sendable {
  public var type = "session.update"
  public var session: OpenAIRealtimeSessionConfiguration

  public init(session: OpenAIRealtimeSessionConfiguration) {
    self.session = session
  }
}

public struct OpenAIRealtimeSessionConfiguration: Encodable, Sendable {
  public var type = "realtime"
  public var model: String
  public var instructions: String
  public var outputModalities: [String]
  public var audio: OpenAIRealtimeAudioConfiguration?
  public var reasoning: OpenAIRealtimeReasoningConfiguration?
  public var tools: [OpenAIRealtimeFunctionTool]
  public var toolChoice: String

  private enum CodingKeys: String, CodingKey {
    case type
    case model
    case instructions
    case outputModalities = "output_modalities"
    case audio
    case reasoning
    case tools
    case toolChoice = "tool_choice"
  }

  public init(
    model: String,
    instructions: String,
    voice: String = "marin",
    outputModalities: [String] = ["audio"],
    turnDetection: JSONValue? = .object(["type": .string("semantic_vad")]),
    inputTranscriptionModel: String? = "gpt-4o-mini-transcribe",
    reasoning: OpenAIRealtimeReasoningConfiguration? = .init(effort: "low"),
    tools: [OpenAIRealtimeFunctionTool] = [],
    toolChoice: String = "auto"
  ) {
    self.model = model
    self.instructions = instructions
    self.outputModalities = outputModalities
    audio = OpenAIRealtimeAudioConfiguration(
      voice: voice,
      turnDetection: turnDetection,
      inputTranscriptionModel: inputTranscriptionModel
    )
    self.reasoning = reasoning
    self.tools = tools
    self.toolChoice = toolChoice
  }
}

public struct OpenAIRealtimeAudioConfiguration: Encodable, Sendable {
  public var input: Input
  public var output: Output

  public init(
    voice: String,
    turnDetection: JSONValue?,
    inputTranscriptionModel: String?
  ) {
    input = Input(turnDetection: turnDetection, transcriptionModel: inputTranscriptionModel)
    output = Output(voice: voice)
  }

  public struct Input: Encodable, Sendable {
    public var format: Format
    public var turnDetection: JSONValue?
    public var transcription: JSONValue?

    private enum CodingKeys: String, CodingKey {
      case format
      case turnDetection = "turn_detection"
      case transcription
    }

    public init(turnDetection: JSONValue?, transcriptionModel: String?) {
      format = Format(type: "audio/pcm", rate: 24_000)
      self.turnDetection = turnDetection
      transcription = transcriptionModel.map { .object(["model": .string($0)]) }
    }
  }

  public struct Output: Encodable, Sendable {
    public var format: Format
    public var voice: String

    public init(voice: String) {
      format = Format(type: "audio/pcm", rate: 24_000)
      self.voice = voice
    }
  }

  public struct Format: Encodable, Sendable {
    public var type: String
    public var rate: Int?
  }
}

public struct OpenAIRealtimeReasoningConfiguration: Encodable, Sendable {
  public var effort: String

  public init(effort: String) {
    self.effort = effort
  }
}

public struct OpenAIRealtimeConversationTextClientEvent: Encodable, Sendable {
  public var type = "conversation.item.create"
  public var item: Item

  public init(text: String, role: String = "user") {
    item = Item(text: text, role: role)
  }

  public struct Item: Encodable, Sendable {
    public var type = "message"
    public var role: String
    public var content: [Content]

    public init(text: String, role: String) {
      self.role = role
      content = [Content(text: text)]
    }
  }

  public struct Content: Encodable, Sendable {
    public var type = "input_text"
    public var text: String

    public init(text: String) {
      self.text = text
    }
  }
}

public struct OpenAIRealtimeFunctionCallOutputClientEvent: Encodable, Sendable {
  public var type = "conversation.item.create"
  public var item: Item

  public init(callID: String, output: String) {
    item = Item(callID: callID, output: output)
  }

  public struct Item: Encodable, Sendable {
    public var type = "function_call_output"
    public var callID: String
    public var output: String

    private enum CodingKeys: String, CodingKey {
      case type
      case callID = "call_id"
      case output
    }

    public init(callID: String, output: String) {
      self.callID = callID
      self.output = output
    }
  }
}

public struct OpenAIRealtimeInputAudioAppendClientEvent: Encodable, Sendable {
  public var type = "input_audio_buffer.append"
  public var audio: String

  public init(pcm16Data: Data) {
    audio = pcm16Data.base64EncodedString()
  }
}

public struct OpenAIRealtimeInputAudioCommitClientEvent: Encodable, Sendable {
  public var type = "input_audio_buffer.commit"
  public init() {}
}

public struct OpenAIRealtimeInputAudioClearClientEvent: Encodable, Sendable {
  public var type = "input_audio_buffer.clear"
  public init() {}
}

public struct OpenAIRealtimeResponseCreateClientEvent: Encodable, Sendable {
  public var type = "response.create"
  public var response: Response

  public init(
    instructions: String? = nil,
    outputModalities: [String] = ["audio"],
    toolChoice: String? = nil,
    input: [JSONValue]? = nil
  ) {
    response = Response(
      instructions: instructions,
      outputModalities: outputModalities,
      toolChoice: toolChoice,
      input: input
    )
  }

  public struct Response: Encodable, Sendable {
    public var instructions: String?
    public var outputModalities: [String]
    public var toolChoice: String?
    public var input: [JSONValue]?

    private enum CodingKeys: String, CodingKey {
      case instructions
      case outputModalities = "output_modalities"
      case toolChoice = "tool_choice"
      case input
    }
  }
}

public struct OpenAIRealtimeResponseCancelClientEvent: Encodable, Sendable {
  public var type = "response.cancel"
  public init() {}
}
