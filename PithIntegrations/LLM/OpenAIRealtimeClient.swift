import Foundation
import PithCore

public struct OpenAIRealtimePricing: Equatable, Sendable {
  public var textInputPerMillionTokens: Double
  public var textCachedInputPerMillionTokens: Double
  public var textOutputPerMillionTokens: Double
  public var audioInputPerMillionTokens: Double
  public var audioCachedInputPerMillionTokens: Double
  public var audioOutputPerMillionTokens: Double

  public init(
    textInputPerMillionTokens: Double,
    textCachedInputPerMillionTokens: Double,
    textOutputPerMillionTokens: Double,
    audioInputPerMillionTokens: Double,
    audioCachedInputPerMillionTokens: Double,
    audioOutputPerMillionTokens: Double
  ) {
    self.textInputPerMillionTokens = textInputPerMillionTokens
    self.textCachedInputPerMillionTokens = textCachedInputPerMillionTokens
    self.textOutputPerMillionTokens = textOutputPerMillionTokens
    self.audioInputPerMillionTokens = audioInputPerMillionTokens
    self.audioCachedInputPerMillionTokens = audioCachedInputPerMillionTokens
    self.audioOutputPerMillionTokens = audioOutputPerMillionTokens
  }

  public static let gptRealtime2 = OpenAIRealtimePricing(
    textInputPerMillionTokens: 4,
    textCachedInputPerMillionTokens: 0.40,
    textOutputPerMillionTokens: 24,
    audioInputPerMillionTokens: 32,
    audioCachedInputPerMillionTokens: 0.40,
    audioOutputPerMillionTokens: 64
  )
}

public struct OpenAIRealtimeUsage: Codable, Equatable, Sendable {
  public var totalTokens: Int
  public var inputTokens: Int
  public var outputTokens: Int
  public var inputTextTokens: Int
  public var inputAudioTokens: Int
  public var inputImageTokens: Int
  public var cachedTokens: Int
  public var cachedTextTokens: Int
  public var cachedAudioTokens: Int
  public var outputTextTokens: Int
  public var outputAudioTokens: Int

  public init(
    totalTokens: Int = 0,
    inputTokens: Int = 0,
    outputTokens: Int = 0,
    inputTextTokens: Int = 0,
    inputAudioTokens: Int = 0,
    inputImageTokens: Int = 0,
    cachedTokens: Int = 0,
    cachedTextTokens: Int = 0,
    cachedAudioTokens: Int = 0,
    outputTextTokens: Int = 0,
    outputAudioTokens: Int = 0
  ) {
    self.totalTokens = totalTokens
    self.inputTokens = inputTokens
    self.outputTokens = outputTokens
    self.inputTextTokens = inputTextTokens
    self.inputAudioTokens = inputAudioTokens
    self.inputImageTokens = inputImageTokens
    self.cachedTokens = cachedTokens
    self.cachedTextTokens = cachedTextTokens
    self.cachedAudioTokens = cachedAudioTokens
    self.outputTextTokens = outputTextTokens
    self.outputAudioTokens = outputAudioTokens
  }

  private enum CodingKeys: String, CodingKey {
    case totalTokens = "total_tokens"
    case inputTokens = "input_tokens"
    case outputTokens = "output_tokens"
    case inputTokenDetails = "input_token_details"
    case outputTokenDetails = "output_token_details"
  }

  private enum InputTokenDetailsCodingKeys: String, CodingKey {
    case textTokens = "text_tokens"
    case audioTokens = "audio_tokens"
    case imageTokens = "image_tokens"
    case cachedTokens = "cached_tokens"
    case cachedTokensDetails = "cached_tokens_details"
  }

  private enum CachedTokensDetailsCodingKeys: String, CodingKey {
    case textTokens = "text_tokens"
    case audioTokens = "audio_tokens"
  }

  private enum OutputTokenDetailsCodingKeys: String, CodingKey {
    case textTokens = "text_tokens"
    case audioTokens = "audio_tokens"
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    totalTokens = try container.decodeIfPresent(Int.self, forKey: .totalTokens) ?? 0
    inputTokens = try container.decodeIfPresent(Int.self, forKey: .inputTokens) ?? 0
    outputTokens = try container.decodeIfPresent(Int.self, forKey: .outputTokens) ?? 0

    if container.contains(.inputTokenDetails) {
      let inputDetails = try container.nestedContainer(
        keyedBy: InputTokenDetailsCodingKeys.self,
        forKey: .inputTokenDetails
      )
      inputTextTokens = try inputDetails.decodeIfPresent(Int.self, forKey: .textTokens) ?? 0
      inputAudioTokens = try inputDetails.decodeIfPresent(Int.self, forKey: .audioTokens) ?? 0
      inputImageTokens = try inputDetails.decodeIfPresent(Int.self, forKey: .imageTokens) ?? 0
      cachedTokens = try inputDetails.decodeIfPresent(Int.self, forKey: .cachedTokens) ?? 0

      if inputDetails.contains(.cachedTokensDetails) {
        let cachedDetails = try inputDetails.nestedContainer(
          keyedBy: CachedTokensDetailsCodingKeys.self,
          forKey: .cachedTokensDetails
        )
        cachedTextTokens = try cachedDetails.decodeIfPresent(Int.self, forKey: .textTokens) ?? 0
        cachedAudioTokens = try cachedDetails.decodeIfPresent(Int.self, forKey: .audioTokens) ?? 0
      } else {
        cachedTextTokens = 0
        cachedAudioTokens = 0
      }
    } else {
      inputTextTokens = 0
      inputAudioTokens = 0
      inputImageTokens = 0
      cachedTokens = 0
      cachedTextTokens = 0
      cachedAudioTokens = 0
    }

    if container.contains(.outputTokenDetails) {
      let outputDetails = try container.nestedContainer(
        keyedBy: OutputTokenDetailsCodingKeys.self,
        forKey: .outputTokenDetails
      )
      outputTextTokens = try outputDetails.decodeIfPresent(Int.self, forKey: .textTokens) ?? 0
      outputAudioTokens = try outputDetails.decodeIfPresent(Int.self, forKey: .audioTokens) ?? 0
    } else {
      outputTextTokens = 0
      outputAudioTokens = 0
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(totalTokens, forKey: .totalTokens)
    try container.encode(inputTokens, forKey: .inputTokens)
    try container.encode(outputTokens, forKey: .outputTokens)

    var inputDetails = container.nestedContainer(
      keyedBy: InputTokenDetailsCodingKeys.self,
      forKey: .inputTokenDetails
    )
    try inputDetails.encode(inputTextTokens, forKey: .textTokens)
    try inputDetails.encode(inputAudioTokens, forKey: .audioTokens)
    try inputDetails.encode(inputImageTokens, forKey: .imageTokens)
    try inputDetails.encode(cachedTokens, forKey: .cachedTokens)

    var cachedDetails = inputDetails.nestedContainer(
      keyedBy: CachedTokensDetailsCodingKeys.self,
      forKey: .cachedTokensDetails
    )
    try cachedDetails.encode(cachedTextTokens, forKey: .textTokens)
    try cachedDetails.encode(cachedAudioTokens, forKey: .audioTokens)

    var outputDetails = container.nestedContainer(
      keyedBy: OutputTokenDetailsCodingKeys.self,
      forKey: .outputTokenDetails
    )
    try outputDetails.encode(outputTextTokens, forKey: .textTokens)
    try outputDetails.encode(outputAudioTokens, forKey: .audioTokens)
  }

  public func estimatedCostUSD(pricing: OpenAIRealtimePricing = .gptRealtime2) -> Double {
    let cachedText = min(cachedTextTokens, inputTextTokens)
    let cachedAudio = min(cachedAudioTokens, inputAudioTokens)
    let uncachedText = max(inputTextTokens - cachedText, 0)
    let uncachedAudio = max(inputAudioTokens - cachedAudio, 0)
    let fallbackCached = max(cachedTokens - cachedText - cachedAudio, 0)

    return perMillion(uncachedText, pricing.textInputPerMillionTokens)
      + perMillion(cachedText + fallbackCached, pricing.textCachedInputPerMillionTokens)
      + perMillion(outputTextTokens, pricing.textOutputPerMillionTokens)
      + perMillion(uncachedAudio, pricing.audioInputPerMillionTokens)
      + perMillion(cachedAudio, pricing.audioCachedInputPerMillionTokens)
      + perMillion(outputAudioTokens, pricing.audioOutputPerMillionTokens)
  }

  private func perMillion(_ tokens: Int, _ rate: Double) -> Double {
    (Double(tokens) / 1_000_000) * rate
  }
}

public struct OpenAIRealtimeTextResult: Equatable, Sendable {
  public var text: String
  public var usage: OpenAIRealtimeUsage?
  public var responseID: String?
  public var eventTypes: [String]

  public init(
    text: String,
    usage: OpenAIRealtimeUsage?,
    responseID: String?,
    eventTypes: [String]
  ) {
    self.text = text
    self.usage = usage
    self.responseID = responseID
    self.eventTypes = eventTypes
  }
}

public struct OpenAIRealtimeFunctionTool: Encodable, Sendable {
  public var type = "function"
  public var name: String
  public var description: String
  public var parameters: JSONValue

  public init(name: String, description: String, parameters: JSONValue) {
    self.name = name
    self.description = description
    self.parameters = parameters
  }
}

public struct OpenAIRealtimeResponse: Decodable, Equatable, Sendable {
  public var id: String?
  public var status: String?
  public var output: [OpenAIRealtimeOutputItem]
  public var usage: OpenAIRealtimeUsage?

  private enum CodingKeys: String, CodingKey {
    case id
    case status
    case output
    case usage
  }

  public var outputText: String {
    output
      .flatMap { $0.content ?? [] }
      .compactMap(\.text)
      .joined()
  }

  public func functionCallArguments(named name: String) -> String? {
    output.first {
      $0.type == "function_call" && $0.name == name
    }?.arguments
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decodeIfPresent(String.self, forKey: .id)
    status = try container.decodeIfPresent(String.self, forKey: .status)
    output = try container.decodeIfPresent([OpenAIRealtimeOutputItem].self, forKey: .output) ?? []
    usage = try container.decodeIfPresent(OpenAIRealtimeUsage.self, forKey: .usage)
  }
}

public struct OpenAIRealtimeOutputItem: Decodable, Equatable, Sendable {
  public var id: String?
  public var type: String?
  public var role: String?
  public var name: String?
  public var arguments: String?
  public var callID: String?
  public var content: [OpenAIRealtimeContentPart]?

  private enum CodingKeys: String, CodingKey {
    case id
    case type
    case role
    case name
    case arguments
    case callID = "call_id"
    case content
  }
}

public struct OpenAIRealtimeContentPart: Decodable, Equatable, Sendable {
  public var type: String?
  public var text: String?
  public var transcript: String?

  private enum CodingKeys: String, CodingKey {
    case type
    case text
    case transcript
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    type = try container.decodeIfPresent(String.self, forKey: .type)
    transcript = try container.decodeIfPresent(String.self, forKey: .transcript)
    text = try container.decodeIfPresent(String.self, forKey: .text)
      ?? transcript
  }
}

public struct OpenAIRealtimeErrorEvent: Decodable, Equatable, Sendable {
  public var type: String?
  public var code: String?
  public var message: String
  public var param: String?
  public var eventID: String?

  private enum CodingKeys: String, CodingKey {
    case type
    case code
    case message
    case param
    case eventID = "event_id"
  }
}

public struct OpenAIRealtimeAudioDeltaEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var itemID: String?
  public var outputIndex: Int?
  public var contentIndex: Int?
  public var delta: String

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case itemID = "item_id"
    case outputIndex = "output_index"
    case contentIndex = "content_index"
    case delta
  }
}

public struct OpenAIRealtimeAudioDoneEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var itemID: String?
  public var outputIndex: Int?
  public var contentIndex: Int?

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case itemID = "item_id"
    case outputIndex = "output_index"
    case contentIndex = "content_index"
  }
}

public struct OpenAIRealtimeTranscriptDeltaEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var itemID: String?
  public var outputIndex: Int?
  public var contentIndex: Int?
  public var delta: String

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case itemID = "item_id"
    case outputIndex = "output_index"
    case contentIndex = "content_index"
    case delta
  }
}

public struct OpenAIRealtimeTranscriptDoneEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var itemID: String?
  public var outputIndex: Int?
  public var contentIndex: Int?
  public var transcript: String?

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case itemID = "item_id"
    case outputIndex = "output_index"
    case contentIndex = "content_index"
    case transcript
  }
}

public struct OpenAIRealtimeInputTranscriptDeltaEvent: Decodable, Equatable, Sendable {
  public var itemID: String?
  public var contentIndex: Int?
  public var delta: String

  private enum CodingKeys: String, CodingKey {
    case itemID = "item_id"
    case contentIndex = "content_index"
    case delta
  }
}

public struct OpenAIRealtimeInputTranscriptCompletedEvent: Decodable, Equatable, Sendable {
  public var itemID: String?
  public var contentIndex: Int?
  public var transcript: String

  private enum CodingKeys: String, CodingKey {
    case itemID = "item_id"
    case contentIndex = "content_index"
    case transcript
  }
}

public struct OpenAIRealtimeOutputItemEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var outputIndex: Int?
  public var item: OpenAIRealtimeOutputItem

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case outputIndex = "output_index"
    case item
  }
}

public struct OpenAIRealtimeFunctionCallArgumentsDeltaEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var itemID: String?
  public var outputIndex: Int?
  public var delta: String

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case itemID = "item_id"
    case outputIndex = "output_index"
    case delta
  }
}

public struct OpenAIRealtimeFunctionCallArgumentsDoneEvent: Decodable, Equatable, Sendable {
  public var responseID: String?
  public var itemID: String?
  public var outputIndex: Int?
  public var callID: String?
  public var name: String?
  public var arguments: String?
  public var item: OpenAIRealtimeOutputItem?

  private enum CodingKeys: String, CodingKey {
    case responseID = "response_id"
    case itemID = "item_id"
    case outputIndex = "output_index"
    case callID = "call_id"
    case name
    case arguments
    case item
  }
}

public struct OpenAIRealtimeInputAudioBufferCommittedEvent: Decodable, Equatable, Sendable {
  public var itemID: String?
  public var previousItemID: String?

  private enum CodingKeys: String, CodingKey {
    case itemID = "item_id"
    case previousItemID = "previous_item_id"
  }
}

public struct OpenAIRealtimeInputAudioSpeechEvent: Decodable, Equatable, Sendable {
  public var audioStartMS: Int?
  public var audioEndMS: Int?
  public var itemID: String?

  private enum CodingKeys: String, CodingKey {
    case audioStartMS = "audio_start_ms"
    case audioEndMS = "audio_end_ms"
    case itemID = "item_id"
  }
}

public enum OpenAIRealtimeServerEvent: Equatable, Sendable {
  case responseOutputTextDelta(String)
  case responseOutputAudioDelta(OpenAIRealtimeAudioDeltaEvent)
  case responseOutputAudioDone(OpenAIRealtimeAudioDoneEvent)
  case responseOutputAudioTranscriptDelta(OpenAIRealtimeTranscriptDeltaEvent)
  case responseOutputAudioTranscriptDone(OpenAIRealtimeTranscriptDoneEvent)
  case conversationInputAudioTranscriptDelta(OpenAIRealtimeInputTranscriptDeltaEvent)
  case conversationInputAudioTranscriptCompleted(OpenAIRealtimeInputTranscriptCompletedEvent)
  case responseOutputItemAdded(OpenAIRealtimeOutputItemEvent)
  case responseOutputItemDone(OpenAIRealtimeOutputItemEvent)
  case responseFunctionCallArgumentsDelta(OpenAIRealtimeFunctionCallArgumentsDeltaEvent)
  case responseFunctionCallArgumentsDone(OpenAIRealtimeFunctionCallArgumentsDoneEvent)
  case inputAudioBufferCommitted(OpenAIRealtimeInputAudioBufferCommittedEvent)
  case inputAudioBufferCleared
  case inputAudioBufferSpeechStarted(OpenAIRealtimeInputAudioSpeechEvent)
  case inputAudioBufferSpeechStopped(OpenAIRealtimeInputAudioSpeechEvent)
  case responseCreated(responseID: String?)
  case sessionReady(type: String)
  case rateLimitsUpdated
  case responseDone(OpenAIRealtimeResponse)
  case error(OpenAIRealtimeErrorEvent)
  case unknown(type: String)

  public var type: String {
    switch self {
    case .responseOutputTextDelta:
      return "response.output_text.delta"
    case .responseOutputAudioDelta:
      return "response.output_audio.delta"
    case .responseOutputAudioDone:
      return "response.output_audio.done"
    case .responseOutputAudioTranscriptDelta:
      return "response.output_audio_transcript.delta"
    case .responseOutputAudioTranscriptDone:
      return "response.output_audio_transcript.done"
    case .conversationInputAudioTranscriptDelta:
      return "conversation.item.input_audio_transcription.delta"
    case .conversationInputAudioTranscriptCompleted:
      return "conversation.item.input_audio_transcription.completed"
    case .responseOutputItemAdded:
      return "response.output_item.added"
    case .responseOutputItemDone:
      return "response.output_item.done"
    case .responseFunctionCallArgumentsDelta:
      return "response.function_call_arguments.delta"
    case .responseFunctionCallArgumentsDone:
      return "response.function_call_arguments.done"
    case .inputAudioBufferCommitted:
      return "input_audio_buffer.committed"
    case .inputAudioBufferCleared:
      return "input_audio_buffer.cleared"
    case .inputAudioBufferSpeechStarted:
      return "input_audio_buffer.speech_started"
    case .inputAudioBufferSpeechStopped:
      return "input_audio_buffer.speech_stopped"
    case .responseCreated:
      return "response.created"
    case .sessionReady(let type):
      return type
    case .rateLimitsUpdated:
      return "rate_limits.updated"
    case .responseDone:
      return "response.done"
    case .error:
      return "error"
    case .unknown(let type):
      return type
    }
  }

  public static func decode(from data: Data) throws -> OpenAIRealtimeServerEvent {
    let rawType = try JSONDecoder.pith.decode(OpenAIRealtimeEventType.self, from: data)
    switch rawType.type {
    case "session.created", "session.updated":
      return .sessionReady(type: rawType.type)
    case "response.created":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeResponseCreatedEvent.self, from: data)
      return .responseCreated(responseID: event.response?.id)
    case "response.output_text.delta", "response.text.delta":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeTextDeltaEvent.self, from: data)
      return .responseOutputTextDelta(event.delta)
    case "response.output_audio.delta":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeAudioDeltaEvent.self, from: data)
      return .responseOutputAudioDelta(event)
    case "response.output_audio.done":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeAudioDoneEvent.self, from: data)
      return .responseOutputAudioDone(event)
    case "response.output_audio_transcript.delta":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeTranscriptDeltaEvent.self, from: data)
      return .responseOutputAudioTranscriptDelta(event)
    case "response.output_audio_transcript.done":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeTranscriptDoneEvent.self, from: data)
      return .responseOutputAudioTranscriptDone(event)
    case "conversation.item.input_audio_transcription.delta":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeInputTranscriptDeltaEvent.self, from: data)
      return .conversationInputAudioTranscriptDelta(event)
    case "conversation.item.input_audio_transcription.completed":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeInputTranscriptCompletedEvent.self, from: data)
      return .conversationInputAudioTranscriptCompleted(event)
    case "response.output_item.added":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeOutputItemEvent.self, from: data)
      return .responseOutputItemAdded(event)
    case "response.output_item.done":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeOutputItemEvent.self, from: data)
      return .responseOutputItemDone(event)
    case "response.function_call_arguments.delta":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeFunctionCallArgumentsDeltaEvent.self, from: data)
      return .responseFunctionCallArgumentsDelta(event)
    case "response.function_call_arguments.done":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeFunctionCallArgumentsDoneEvent.self, from: data)
      return .responseFunctionCallArgumentsDone(event)
    case "input_audio_buffer.committed":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeInputAudioBufferCommittedEvent.self, from: data)
      return .inputAudioBufferCommitted(event)
    case "input_audio_buffer.cleared":
      return .inputAudioBufferCleared
    case "input_audio_buffer.speech_started":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeInputAudioSpeechEvent.self, from: data)
      return .inputAudioBufferSpeechStarted(event)
    case "input_audio_buffer.speech_stopped":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeInputAudioSpeechEvent.self, from: data)
      return .inputAudioBufferSpeechStopped(event)
    case "rate_limits.updated":
      return .rateLimitsUpdated
    case "response.done":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeResponseDoneEvent.self, from: data)
      return .responseDone(event.response)
    case "error":
      let event = try JSONDecoder.pith.decode(OpenAIRealtimeWrappedErrorEvent.self, from: data)
      return .error(event.error)
    default:
      return .unknown(type: rawType.type)
    }
  }
}

public struct OpenAIRealtimeClient {
  public struct Configuration: Sendable {
    public var apiKey: String
    public var model: String
    public var endpointBaseURL: URL
    public var instructions: String
    public var reasoningEffort: String
    public var safetyIdentifier: String?
    public var timeoutSeconds: Double
    public var tools: [OpenAIRealtimeFunctionTool]
    public var toolChoice: String?

    public init(
      apiKey: String = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? "",
      model: String = "gpt-realtime-2",
      endpointBaseURL: URL = URL(string: "wss://api.openai.com/v1/realtime")!,
      instructions: String = "Reply concisely.",
      reasoningEffort: String = "low",
      safetyIdentifier: String? = nil,
      timeoutSeconds: Double = 30
    ) {
      self.apiKey = apiKey
      self.model = model
      self.endpointBaseURL = endpointBaseURL
      self.instructions = instructions
      self.reasoningEffort = reasoningEffort
      self.safetyIdentifier = safetyIdentifier
      self.timeoutSeconds = timeoutSeconds
      tools = []
      toolChoice = nil
    }
  }

  private let configuration: Configuration
  private let session: URLSession

  public init(configuration: Configuration = Configuration(), session: URLSession = .llmDefault) {
    self.configuration = configuration
    self.session = session
  }

  public func runTextResponse(prompt: String) async throws -> OpenAIRealtimeTextResult {
    guard !configuration.apiKey.isEmpty else {
      throw OpenAIRealtimeClientError.missingAPIKey
    }
    guard !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      throw OpenAIRealtimeClientError.emptyPrompt
    }

    let task = session.webSocketTask(with: request())
    task.resume()
    defer {
      task.cancel(with: .normalClosure, reason: nil)
    }

    try await send(SessionUpdateEvent(configuration: configuration), to: task)
    try await send(ConversationItemCreateEvent(text: prompt), to: task)
    try await send(ResponseCreateEvent(), to: task)

    return try await receiveTextResult(from: task)
  }

  private func request() -> URLRequest {
    var components = URLComponents(url: configuration.endpointBaseURL, resolvingAgainstBaseURL: false)!
    components.queryItems = [URLQueryItem(name: "model", value: configuration.model)]

    var request = URLRequest(url: components.url!)
    request.setValue("Bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
    if let safetyIdentifier = configuration.safetyIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines),
       !safetyIdentifier.isEmpty {
      request.setValue(safetyIdentifier, forHTTPHeaderField: "OpenAI-Safety-Identifier")
    }
    return request
  }

  private func send<T: Encodable>(_ event: T, to task: URLSessionWebSocketTask) async throws {
    let data = try JSONEncoder.pith.encode(event)
    guard let string = String(data: data, encoding: .utf8) else {
      throw OpenAIRealtimeClientError.invalidEventEncoding
    }
    try await task.send(.string(string))
  }

  private func receiveTextResult(from task: URLSessionWebSocketTask) async throws -> OpenAIRealtimeTextResult {
    let deadline = Date().addingTimeInterval(configuration.timeoutSeconds)
    var eventTypes: [String] = []
    var deltas: [String] = []

    while Date() < deadline {
      let remaining = max(deadline.timeIntervalSinceNow, 0.1)
      let message = try await receiveMessage(from: task, timeoutSeconds: remaining)
      let data = try data(from: message)
      let event = try OpenAIRealtimeServerEvent.decode(from: data)
      eventTypes.append(event.type)

      switch event {
      case .responseOutputTextDelta(let delta):
        deltas.append(delta)
      case .responseDone(let response):
        return OpenAIRealtimeTextResult(
          text: Self.preferredResultText(response: response, deltas: deltas),
          usage: response.usage,
          responseID: response.id,
          eventTypes: eventTypes
        )
      case .error(let error):
        throw OpenAIRealtimeClientError.apiError(error.message)
      case .responseOutputAudioDelta,
           .responseOutputAudioDone,
           .responseOutputAudioTranscriptDelta,
           .responseOutputAudioTranscriptDone,
           .conversationInputAudioTranscriptDelta,
           .conversationInputAudioTranscriptCompleted,
           .responseOutputItemAdded,
           .responseOutputItemDone,
           .responseFunctionCallArgumentsDelta,
           .responseFunctionCallArgumentsDone,
           .inputAudioBufferCommitted,
           .inputAudioBufferCleared,
           .inputAudioBufferSpeechStarted,
           .inputAudioBufferSpeechStopped,
           .responseCreated,
           .sessionReady,
           .rateLimitsUpdated,
           .unknown:
        continue
      }
    }

    throw OpenAIRealtimeClientError.timeout
  }

  /// The submit-turn contract puts the payload in the submit_turn_result function call, so its
  /// arguments win whenever present — the model sometimes narrates prose text BEFORE calling
  /// the tool, and preferring that prose fed the decoder garbage (real-data-dry-run turn
  /// failures). Text output is the fallback for tool-less calls (realtime-smoke).
  static func preferredResultText(response: OpenAIRealtimeResponse, deltas: [String]) -> String {
    if let arguments = response.functionCallArguments(named: "submit_turn_result"),
       !arguments.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      return arguments
    }
    return response.outputText.isEmpty ? deltas.joined() : response.outputText
  }

  private func receiveMessage(
    from task: URLSessionWebSocketTask,
    timeoutSeconds: Double
  ) async throws -> URLSessionWebSocketTask.Message {
    try await withThrowingTaskGroup(of: URLSessionWebSocketTask.Message.self) { group in
      group.addTask {
        try await task.receive()
      }
      group.addTask {
        let nanoseconds = UInt64(max(timeoutSeconds, 0.1) * 1_000_000_000)
        try await Task.sleep(nanoseconds: nanoseconds)
        throw OpenAIRealtimeClientError.timeout
      }
      let message = try await group.next()!
      group.cancelAll()
      return message
    }
  }

  private func data(from message: URLSessionWebSocketTask.Message) throws -> Data {
    switch message {
    case .data(let data):
      return data
    case .string(let string):
      guard let data = string.data(using: .utf8) else {
        throw OpenAIRealtimeClientError.invalidEventEncoding
      }
      return data
    @unknown default:
      throw OpenAIRealtimeClientError.unsupportedMessage
    }
  }
}

public enum OpenAIRealtimeClientError: Error, Equatable, LocalizedError {
  case missingAPIKey
  case emptyPrompt
  case invalidEventEncoding
  case unsupportedMessage
  case timeout
  case apiError(String)

  public var errorDescription: String? {
    switch self {
    case .missingAPIKey:
      "Missing OPENAI_API_KEY."
    case .emptyPrompt:
      "Realtime prompt is empty."
    case .invalidEventEncoding:
      "Could not encode or decode a Realtime event."
    case .unsupportedMessage:
      "Realtime WebSocket returned an unsupported message type."
    case .timeout:
      "Timed out waiting for a Realtime response."
    case .apiError(let message):
      "Realtime API error: \(message)"
    }
  }
}

public struct OpenAIRealtimeCoachBrain: LLMBrain {
  public struct Configuration: Sendable {
    public var apiKey: String
    public var model: String
    public var instructions: String
    public var reasoningEffort: String
    public var timeoutSeconds: Double

    public init(
      apiKey: String = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? "",
      model: String = "gpt-realtime-2",
      instructions: String = OpenAIRealtimeCoachBrain.defaultInstructions,
      reasoningEffort: String = "low",
      timeoutSeconds: Double = 60
    ) {
      self.apiKey = apiKey
      self.model = model
      self.instructions = instructions
      self.reasoningEffort = reasoningEffort
      self.timeoutSeconds = timeoutSeconds
    }
  }

  private let configuration: Configuration
  private let clientSession: URLSession

  public init(configuration: Configuration = Configuration(), session: URLSession = .llmDefault) {
    self.configuration = configuration
    clientSession = session
  }

  public static let defaultInstructions: String = {
    return """
    \(SubmitTurnPrompt.defaultInstructions)

    [REALTIME TOOL CONTRACT]
    Call the submit_turn_result function exactly once with the complete submit_turn result. Do not answer directly.
    """
  }()

  static let submitTurnResultTool = OpenAIRealtimeFunctionTool(
    name: "submit_turn_result",
    description: "Return the complete Pith submit_turn result for the current review turn.",
    parameters: SubmitTurnJSONSchema.schema
  )

  public func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    guard !configuration.apiKey.isEmpty else {
      throw OpenAIRealtimeClientError.missingAPIKey
    }

    let contextData = try JSONEncoder.pith.encode(context.withLedgerDerivedPendingConfirmations())
    let contextJSON = String(data: contextData, encoding: .utf8) ?? "{}"
    var clientConfiguration = OpenAIRealtimeClient.Configuration(
      apiKey: configuration.apiKey,
      model: configuration.model,
      instructions: configuration.instructions,
      reasoningEffort: configuration.reasoningEffort,
      timeoutSeconds: configuration.timeoutSeconds
    )
    clientConfiguration.tools = [Self.submitTurnResultTool]
    clientConfiguration.toolChoice = "required"
    let client = OpenAIRealtimeClient(configuration: clientConfiguration, session: clientSession)
    let start = Date()
    do {
      let result = try await client.runTextResponse(prompt: contextJSON)
      var decoded: SubmitTurnResult
      do {
        decoded = try SubmitTurnResultTextDecoder.decode(result.text)
      } catch {
        throw ProviderCallTraceError(
          trace: providerTrace(
            outcome: .failure,
            latencyMilliseconds: Date().timeIntervalSince(start) * 1000,
            outputCharacters: result.text.count,
            responseExcerpt: traceExcerpt(result: result, includeText: true),
            errorClass: realtimeErrorClass(for: error)
          ),
          underlyingDescription: error.localizedDescription
        )
      }
      decoded.providerCallTraces.append(
        providerTrace(
          outcome: .success,
          latencyMilliseconds: Date().timeIntervalSince(start) * 1000,
          outputCharacters: result.text.count,
          responseExcerpt: traceExcerpt(result: result, includeText: false),
          errorClass: nil
        )
      )
      return decoded
    } catch {
      if let traceError = error as? ProviderCallTraceError {
        throw traceError
      }
      throw ProviderCallTraceError(
        trace: providerTrace(
          outcome: .failure,
          latencyMilliseconds: Date().timeIntervalSince(start) * 1000,
          outputCharacters: nil,
          responseExcerpt: nil,
          errorClass: realtimeErrorClass(for: error)
        ),
        underlyingDescription: error.localizedDescription
      )
    }
  }

  private func providerTrace(
    outcome: ProviderCallOutcome,
    latencyMilliseconds: Double,
    outputCharacters: Int?,
    responseExcerpt: String?,
    errorClass: String?
  ) -> ProviderCallTrace {
    ProviderCallTrace(
      providerID: "openai-realtime",
      modelID: configuration.model,
      lane: .submitTurn,
      requestPolicyID: "reasoning-\(configuration.reasoningEffort)",
      outcome: outcome,
      errorClass: errorClass,
      latencyMilliseconds: latencyMilliseconds,
      outputCharacters: outputCharacters,
      responseExcerpt: responseExcerpt
    )
  }

  private func traceExcerpt(result: OpenAIRealtimeTextResult, includeText: Bool) -> String {
    var fields = [
      "responseID=\(result.responseID ?? "")"
    ]
    if let usage = result.usage {
      fields.append("totalTokens=\(usage.totalTokens)")
      fields.append("inputTextTokens=\(usage.inputTextTokens)")
      fields.append("inputAudioTokens=\(usage.inputAudioTokens)")
      fields.append("outputTextTokens=\(usage.outputTextTokens)")
      fields.append("outputAudioTokens=\(usage.outputAudioTokens)")
      fields.append("estimatedCostUSD=\(String(format: "%.6f", usage.estimatedCostUSD(pricing: .gptRealtime2)))")
    }
    fields.append("events=\(result.eventTypes.joined(separator: ","))")
    if includeText {
      fields.append("text=\(String(result.text.prefix(500)))")
    }
    return fields.joined(separator: " ")
  }

  private func realtimeErrorClass(for error: Error) -> String {
    if error is SubmitTurnResultTextDecodingError {
      return "invalidJSON"
    }
    if error is OpenAIRealtimeClientError {
      return "realtimeClientError"
    }
    return "providerError"
  }
}

private struct OpenAIRealtimeEventType: Decodable {
  var type: String
}

private struct OpenAIRealtimeTextDeltaEvent: Decodable {
  var delta: String
}

private struct OpenAIRealtimeResponseCreatedEvent: Decodable {
  var response: OpenAIRealtimeResponse?
}

private struct OpenAIRealtimeResponseDoneEvent: Decodable {
  var response: OpenAIRealtimeResponse
}

private struct OpenAIRealtimeWrappedErrorEvent: Decodable {
  var error: OpenAIRealtimeErrorEvent
}

private struct SessionUpdateEvent: Encodable {
  var type = "session.update"
  var session: SessionConfiguration

  init(configuration: OpenAIRealtimeClient.Configuration) {
    session = SessionConfiguration(configuration: configuration)
  }
}

private struct SessionConfiguration: Encodable {
  var type = "realtime"
  var model: String
  var instructions: String
  var outputModalities: [String]
  var reasoning: ReasoningConfiguration
  var tools: [OpenAIRealtimeFunctionTool]
  var toolChoice: String?

  private enum CodingKeys: String, CodingKey {
    case type
    case model
    case instructions
    case outputModalities = "output_modalities"
    case reasoning
    case tools
    case toolChoice = "tool_choice"
  }

  init(configuration: OpenAIRealtimeClient.Configuration) {
    model = configuration.model
    instructions = configuration.instructions
    outputModalities = ["text"]
    reasoning = ReasoningConfiguration(effort: configuration.reasoningEffort)
    tools = configuration.tools
    toolChoice = configuration.toolChoice
  }
}

private struct ReasoningConfiguration: Encodable {
  var effort: String
}

private struct ConversationItemCreateEvent: Encodable {
  var type = "conversation.item.create"
  var item: ConversationItem

  init(text: String) {
    item = ConversationItem(text: text)
  }
}

private struct ConversationItem: Encodable {
  var type = "message"
  var role = "user"
  var content: [ConversationContentPart]

  init(text: String) {
    content = [ConversationContentPart(text: text)]
  }
}

private struct ConversationContentPart: Encodable {
  var type = "input_text"
  var text: String
}

private struct ResponseCreateEvent: Encodable {
  var type = "response.create"
  var response = ResponseConfiguration()
}

private struct ResponseConfiguration: Encodable {
  var outputModalities = ["text"]

  private enum CodingKeys: String, CodingKey {
    case outputModalities = "output_modalities"
  }
}
