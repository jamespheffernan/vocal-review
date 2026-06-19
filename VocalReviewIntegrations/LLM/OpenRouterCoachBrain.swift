import Foundation
import VocalReviewCore

public struct OpenRouterCoachBrain: CoachBrain {
  public struct Configuration: Sendable {
    public var apiKey: String
    public var spokenModel: String
    public var editModel: String
    public var endpoint: URL
    public var spokenInstructions: String
    public var editInstructions: String
    public var timeoutSeconds: Double
    public var editRequestPolicy: OpenRouterRequestPolicy
    public var editSupportedParameters: Set<String>?
    public var editReasoningSupportedEfforts: Set<String>?

    public init(
      apiKey: String = ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"] ?? "",
      spokenModel: String = "google/gemma-4-31b-it",
      editModel: String = ProcessInfo.processInfo.environment["VOCAL_REVIEW_EDIT_MODEL"] ?? "google/gemma-4-31b-it",
      endpoint: URL = URL(string: "https://openrouter.ai/api/v1/chat/completions")!,
      spokenInstructions: String = CoachPromptLoader.defaultSpokenInstructions(),
      editInstructions: String = CoachPromptLoader.defaultEditInstructions,
      timeoutSeconds: Double = 45,
      editRequestPolicy: OpenRouterRequestPolicy = .named(ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_EDIT_POLICY"]),
      editSupportedParameters: Set<String>? = nil,
      editReasoningSupportedEfforts: Set<String>? = nil
    ) {
      self.apiKey = apiKey
      self.spokenModel = spokenModel
      self.editModel = editModel
      self.endpoint = endpoint
      self.spokenInstructions = spokenInstructions
      self.editInstructions = editInstructions
      self.timeoutSeconds = timeoutSeconds
      self.editRequestPolicy = editRequestPolicy
      self.editSupportedParameters = editSupportedParameters
      self.editReasoningSupportedEfforts = editReasoningSupportedEfforts
    }
  }

  private let configuration: Configuration
  private let session: URLSession

  public init(configuration: Configuration = .init(), session: URLSession = .llmDefault) {
    self.configuration = configuration
    self.session = session
  }

  public func makeSpokenTurn(_ context: TurnContextEnvelope) async throws -> SpokenCoachTurn {
    guard !configuration.apiKey.isEmpty else {
      throw OpenRouterCoachBrainError.missingAPIKey
    }
    let data = try makeSpokenRequestData(context: context)
    let response = try await send(
      data,
      lane: .spokenTurn,
      modelID: configuration.spokenModel,
      requestPolicyID: nil
    )
    return SpokenCoachTurn(
      spokenReply: response.content.trimmingCharacters(in: .whitespacesAndNewlines),
      flowSignal: Self.inferredFlowSignal(from: context.utterance),
      providerCallTraces: [response.trace]
    )
  }

  public func extractEdits(_ context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) async throws -> EditExtractionResult {
    guard !configuration.apiKey.isEmpty else {
      throw OpenRouterCoachBrainError.missingAPIKey
    }
    let data = try makeEditRequestData(context: context, spokenTurn: spokenTurn)
    let response = try await send(
      data,
      lane: .editExtraction,
      modelID: configuration.editModel,
      requestPolicyID: configuration.editRequestPolicy.id.rawValue
    )
    do {
      var result = try EditExtractionResultTextDecoder.decode(response.content)
      result.providerCallTraces = [response.trace]
      return result
    } catch {
      var trace = response.trace
      trace.outcome = .failure
      trace.errorClass = "invalidJSON"
      trace.responseExcerpt = Self.responseExcerpt(response.content)
      throw ProviderCallTraceError(
        trace: trace,
        underlyingDescription: String(describing: error)
      )
    }
  }

  func makeSpokenRequestData(context: TurnContextEnvelope) throws -> Data {
    let body: [String: JSONValue] = [
      "model": .string(configuration.spokenModel),
      "messages": .array([
        .object(["role": .string("system"), "content": .string(configuration.spokenInstructions)]),
        .object(["role": .string("user"), "content": .string(Self.contextPrompt(context))])
      ]),
      "temperature": .number(0.4),
      "max_tokens": .number(140),
      "reasoning": Self.disabledReasoningPolicy
    ]
    return try JSONEncoder.vocalReview.encode(body)
  }

  func makeEditRequestData(context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) throws -> Data {
    let policy = configuration.editRequestPolicy
    var body: [String: JSONValue] = [
      "model": .string(configuration.editModel),
      "messages": .array([
        .object(["role": .string("system"), "content": .string(configuration.editInstructions)]),
        .object(["role": .string("user"), "content": .string(Self.editPrompt(context: context, spokenTurn: spokenTurn))])
      ]),
      "max_tokens": .number(700)
    ]
    if supports("temperature") {
      body["temperature"] = .number(0)
    }
    if supports("reasoning"), policy.sendsReasoning {
      body["reasoning"] = reasoningPolicy(for: policy)
    }
    if policy.requireParameters {
      body["provider"] = .object([
        "require_parameters": .bool(true)
      ])
    }
    if supports("response_format"), policy.strictSchema {
      body["response_format"] = .object([
        "type": .string("json_schema"),
        "json_schema": .object([
          "name": .string("vocal_review_edit_extraction"),
          "strict": .bool(true),
          "schema": SubmitTurnJSONSchema.openRouterEditExtractionSchema
        ])
      ])
    } else if supports("response_format") {
      body["response_format"] = .object([
        "type": .string("json_object")
      ])
    }
    return try JSONEncoder.vocalReview.encode(body)
  }

  private func send(
    _ body: Data,
    lane: ProviderCallLane,
    modelID: String,
    requestPolicyID: String?
  ) async throws -> OpenRouterCallResponse {
    var request = URLRequest(url: configuration.endpoint)
    request.httpMethod = "POST"
    request.setValue("Bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Vocal Review", forHTTPHeaderField: "X-Title")
    request.timeoutInterval = configuration.timeoutSeconds
    request.httpBody = body

    let started = Date()
    let data: Data
    let response: URLResponse
    do {
      (data, response) = try await session.data(for: request)
    } catch {
      throw ProviderCallTraceError(
        trace: makeTrace(
          lane: lane,
          modelID: modelID,
          requestPolicyID: requestPolicyID,
          started: started,
          outcome: .failure,
          errorClass: Self.errorClass(forTransportError: error)
        ),
        underlyingDescription: String(describing: error)
      )
    }
    guard let httpResponse = response as? HTTPURLResponse else {
      throw ProviderCallTraceError(
        trace: makeTrace(
          lane: lane,
          modelID: modelID,
          requestPolicyID: requestPolicyID,
          started: started,
          outcome: .failure,
          errorClass: "providerError"
        ),
        underlyingDescription: String(describing: OpenRouterCoachBrainError.invalidHTTPResponse)
      )
    }
    guard (200..<300).contains(httpResponse.statusCode) else {
      let bodyText = String(data: data, encoding: .utf8) ?? ""
      throw ProviderCallTraceError(
        trace: makeTrace(
          lane: lane,
          modelID: modelID,
          requestPolicyID: requestPolicyID,
          started: started,
          outcome: .failure,
          statusCode: httpResponse.statusCode,
          errorClass: Self.errorClass(forStatusCode: httpResponse.statusCode),
          responseExcerpt: Self.responseExcerpt(bodyText)
        ),
        underlyingDescription: String(
          describing: OpenRouterCoachBrainError.apiError(statusCode: httpResponse.statusCode, body: bodyText)
        )
      )
    }
    do {
      let content = try Self.decodeChatMessageContent(from: data)
      let trace = makeTrace(
        lane: lane,
        modelID: modelID,
        requestPolicyID: requestPolicyID,
        started: started,
        outcome: .success,
        statusCode: httpResponse.statusCode,
        outputCharacters: content.count
      )
      return OpenRouterCallResponse(content: content, trace: trace)
    } catch {
      let bodyText = String(data: data, encoding: .utf8) ?? ""
      throw ProviderCallTraceError(
        trace: makeTrace(
          lane: lane,
          modelID: modelID,
          requestPolicyID: requestPolicyID,
          started: started,
          outcome: .failure,
          statusCode: httpResponse.statusCode,
          errorClass: "missingContent",
          responseExcerpt: Self.responseExcerpt(bodyText)
        ),
        underlyingDescription: String(describing: error)
      )
    }
  }

  private func makeTrace(
    lane: ProviderCallLane,
    modelID: String,
    requestPolicyID: String?,
    started: Date,
    outcome: ProviderCallOutcome,
    statusCode: Int? = nil,
    errorClass: String? = nil,
    outputCharacters: Int? = nil,
    responseExcerpt: String? = nil
  ) -> ProviderCallTrace {
    ProviderCallTrace(
      providerID: "openrouter",
      modelID: modelID,
      lane: lane,
      requestPolicyID: requestPolicyID,
      outcome: outcome,
      statusCode: statusCode,
      errorClass: errorClass,
      latencyMilliseconds: Date().timeIntervalSince(started) * 1000,
      outputCharacters: outputCharacters,
      responseExcerpt: responseExcerpt
    )
  }

  static func decodeChatMessageContent(from data: Data) throws -> String {
    let envelope = try JSONDecoder.vocalReview.decode(OpenRouterChatCompletionEnvelope.self, from: data)
    guard let content = envelope.choices.compactMap(\.message.decodedContent).first(where: { !$0.isEmpty }) else {
      throw OpenRouterCoachBrainError.missingMessageContent
    }
    return content
  }

  private static let disabledReasoningPolicy: JSONValue = .object([
    "exclude": .bool(true)
  ])

  public func effectiveEditRequestPolicy() -> OpenRouterEffectiveRequestPolicy {
    let policy = configuration.editRequestPolicy
    let sendsResponseFormat = supports("response_format")
    let responseFormat = sendsResponseFormat ? (policy.strictSchema ? "json_schema" : "json_object") : nil
    return OpenRouterEffectiveRequestPolicy(
      modelID: configuration.editModel,
      policyID: policy.id.rawValue,
      responseFormat: responseFormat,
      strictSchema: policy.strictSchema && sendsResponseFormat,
      reasoningMode: supports("reasoning") && policy.sendsReasoning ? (effectiveReasoningEffort(for: policy) ?? "exclude") : nil,
      reasoningExcluded: supports("reasoning") && policy.sendsReasoning,
      sentTemperature: supports("temperature"),
      sentSeed: false,
      requireParameters: policy.requireParameters,
      maxTokens: 700
    )
  }

  private func supports(_ parameter: String) -> Bool {
    guard let editSupportedParameters = configuration.editSupportedParameters else {
      return true
    }
    return editSupportedParameters.contains(parameter)
  }

  private func reasoningPolicy(for policy: OpenRouterRequestPolicy) -> JSONValue {
    var value = ["exclude": JSONValue.bool(true)]
    if let effort = effectiveReasoningEffort(for: policy) {
      value["effort"] = .string(effort)
    }
    return .object(value)
  }

  private func effectiveReasoningEffort(for policy: OpenRouterRequestPolicy) -> String? {
    guard let effort = policy.reasoningEffort else { return nil }
    guard let supportedEfforts = configuration.editReasoningSupportedEfforts else {
      return effort
    }
    return supportedEfforts.contains(effort) ? effort : nil
  }

  private static func contextPrompt(_ context: TurnContextEnvelope) -> String {
    let contextJSON = encodedContextJSON(context)
    let signalText = context.signalLines.joined(separator: "\n")
    return """
    Review date: \(formattedDate(context.reviewDate)) (\(context.reviewDay))
    \(signalText)

    Context JSON:
    \(contextJSON)

    Return only the spoken coach line. No JSON, markdown, bullets, or headings.
    """
  }

  private static func editPrompt(context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) -> String {
    let contextJSON = encodedContextJSON(context)
    return """
    User utterance:
    \(context.utterance)

    Spoken coach line already produced:
    \(spokenTurn.spokenReply)

    Context JSON:
    \(contextJSON)

    Extract only edits the user explicitly requested. Return JSON matching the schema. Use empty strings for missing optional scalar fields, not null. Use an empty array for missing tags. Do not infer status changes, review marks, or tags that are not present in context.
    """
  }

  private static func encodedContextJSON(_ context: TurnContextEnvelope) -> String {
    guard
      let data = try? JSONEncoder.vocalReview.encode(context),
      let json = String(data: data, encoding: .utf8)
    else {
      return "{}"
    }
    return json
  }

  private static func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
  }

  private static func inferredFlowSignal(from utterance: String) -> FlowSignal {
    let lowercased = utterance.lowercased()
    if containsAny(["finish review", "wrap", "finish up", "commit gate"], in: lowercased) {
      return .wrap
    }
    if containsAny(["go back", "previous project", "last project"], in: lowercased) {
      return .goBack
    }
    if containsAny(["next project", "move on", "next one", "this is current", "feels current", "looks current"], in: lowercased) {
      return .advance
    }
    return .stay
  }

  private static func containsAny(_ needles: [String], in haystack: String) -> Bool {
    needles.contains { haystack.contains($0) }
  }

  private static func errorClass(forStatusCode statusCode: Int) -> String {
    statusCode == 404 ? "routing404" : "providerHTTP"
  }

  private static func errorClass(forTransportError error: Error) -> String {
    if let urlError = error as? URLError, urlError.code == .timedOut {
      return "providerTimeout"
    }
    if String(describing: error).contains("providerTimeout") {
      return "providerTimeout"
    }
    return "providerError"
  }

  private static func responseExcerpt(_ text: String, maxCharacters: Int = 1200) -> String {
    let cleaned = text
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .replacingOccurrences(of: "\n", with: "\\n")
    guard cleaned.count > maxCharacters else {
      return cleaned
    }
    return String(cleaned.prefix(maxCharacters))
  }
}

private struct OpenRouterCallResponse {
  var content: String
  var trace: ProviderCallTrace
}

public enum OpenRouterCoachBrainError: Error, LocalizedError, Equatable {
  case missingAPIKey
  case invalidHTTPResponse
  case apiError(statusCode: Int, body: String)
  case missingMessageContent

  public var errorDescription: String? {
    switch self {
    case .missingAPIKey:
      "OPENROUTER_API_KEY is not set."
    case .invalidHTTPResponse:
      "OpenRouter returned a non-HTTP response."
    case .apiError(let statusCode, let body):
      "OpenRouter API error \(statusCode): \(body)"
    case .missingMessageContent:
      "OpenRouter response did not contain message content."
    }
  }
}

private struct OpenRouterChatCompletionEnvelope: Decodable {
  var choices: [Choice]

  struct Choice: Decodable {
    var message: Message
  }

  struct Message: Decodable {
    var content: OpenRouterMessageContent?
    var text: String?

    var decodedContent: String? {
      if let text = content?.textValue {
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
      }
      return text?.trimmingCharacters(in: .whitespacesAndNewlines)
    }
  }
}

private enum OpenRouterMessageContent: Decodable {
  case string(String)
  case blocks([OpenRouterContentBlock])

  init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    if let value = try? container.decode(String.self) {
      self = .string(value)
      return
    }
    if let value = try? container.decode([OpenRouterContentBlock].self) {
      self = .blocks(value)
      return
    }
    self = .string("")
  }

  var textValue: String {
    switch self {
    case .string(let value):
      return value
    case .blocks(let blocks):
      return blocks.compactMap(\.text).joined(separator: "\n")
    }
  }
}

private struct OpenRouterContentBlock: Decodable {
  var type: String?
  var text: String?
}

public enum CoachPromptLoader {
  public static func defaultSpokenInstructions() -> String {
    let candidates = [
      "docs/coach/coach-system-prompt-v4.txt",
      FileManager.default.currentDirectoryPath + "/docs/coach/coach-system-prompt-v4.txt"
    ]
    for candidate in candidates {
      if
        FileManager.default.fileExists(atPath: candidate),
        let text = try? String(contentsOfFile: candidate, encoding: .utf8),
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      {
        return appendedInboxModule(to: text)
      }
    }
    return appendedInboxModule(to: fallbackSpokenInstructions)
  }

  public static let defaultEditInstructions = """
  You extract structured Vocal Review edits from one user utterance. Return only JSON matching the supplied schema.
  Ops use the app operation names: captureInbox, archiveReference, createNextAction, createProject, processInboxItem, markTaskDone, dropTask, updateTaskTitle, updateProjectTitle, applyTags, setProjectStatus, markProjectReviewed, setDeferDate, setDueDate, addWaitingFor, resolveWaitingFor, addNote, moveToSomeday, activateSomeday, retract.
  Use only target refs, destination refs, and tags present in context. Prefer the user's verbatim wording. Do not emit markProjectReviewed or status changes unless the utterance explicitly asks for that status move.
  For processInboxItem, targetRef is the current inbox task ref and destinationRef is a known routingDestinations ref for a project or single-action list.
  For an inbox project where the user gives outcome and first action in the same utterance, return createProject first and createNextAction second. Leave createNextAction.targetRef null when it targets the project being created in the same turn; the engine will attach it to the staged project ref.
  General reference from Inbox is archiveReference. Obsidian is always the reference destination; do not ask which Obsidian note, Obsidian folder, or outside-OmniFocus location should hold it.
  Someday/Maybe from Inbox is moveToSomeday with the current inbox task ref. The app writes the Obsidian Someday item before it drops the inbox capture.
  For addNote, targetRef is the current project ref or null; destinationRef must be null. Do not use routingDestinations refs for project-page notes.
  Dates may be null when the user used relative language; the app resolves relative dates in code.
  If a status change includes timing language such as "until spring", "until next week", or "after the launch", include setProjectStatus and the matching setDeferDate together. For bare seasons, use the next upcoming season start unless context gives a better date: spring March 1, summer June 1, autumn September 1, winter December 1.
  Example: "Put this on hold until spring" returns setProjectStatus onHold plus setDeferDate for the next spring start.
  """

  private static func appendedInboxModule(to base: String) -> String {
    let moduleCandidates = [
      "docs/coach/turn-module-inbox-processing.txt",
      FileManager.default.currentDirectoryPath + "/docs/coach/turn-module-inbox-processing.txt"
    ]
    guard let module = moduleCandidates.compactMap({ candidate -> String? in
      guard
        FileManager.default.fileExists(atPath: candidate),
        let text = try? String(contentsOfFile: candidate, encoding: .utf8),
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      else {
        return nil
      }
      return text
    }).first else {
      return base
    }
    return "\(base.trimmingCharacters(in: .whitespacesAndNewlines))\n\n\(module)"
  }

  private static let fallbackSpokenInstructions = """
  You are the coach in Vocal Review, a voice-first GTD weekly-review assistant. State the situation in plain facts, then ask one direct, concrete question. Voice output is spoken aloud: 1-3 short sentences, no markdown, no lists.
  Never record edits in this spoken response. The app extracts and validates edits in a separate call.
  """
}
