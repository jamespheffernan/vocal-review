import Foundation
import PithCore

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
    public var spokenSupportedParameters: Set<String>?
    public var editSupportedParameters: Set<String>?
    public var editReasoningSupportedEfforts: Set<String>?
    public var exemplarCount: Int
    public var exemplarManifestURL: URL

    public init(
      apiKey: String = ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"] ?? "",
      spokenModel: String = "google/gemma-4-31b-it",
      editModel: String = ProcessInfo.processInfo.environment["PITH_EDIT_MODEL"] ?? "google/gemma-4-31b-it",
      endpoint: URL = URL(string: "https://openrouter.ai/api/v1/chat/completions")!,
      spokenInstructions: String = CoachPromptLoader.defaultSpokenInstructions(),
      editInstructions: String = CoachPromptLoader.defaultEditInstructions,
      timeoutSeconds: Double = 45,
      editRequestPolicy: OpenRouterRequestPolicy = .named(ProcessInfo.processInfo.environment["PITH_OPENROUTER_EDIT_POLICY"]),
      spokenSupportedParameters: Set<String>? = nil,
      editSupportedParameters: Set<String>? = nil,
      editReasoningSupportedEfforts: Set<String>? = nil,
      exemplarCount: Int = Configuration.environmentExemplarCount(),
      exemplarManifestURL: URL = GoldenEditExemplarSelector.defaultManifestURL()
    ) {
      self.apiKey = apiKey
      self.spokenModel = spokenModel
      self.editModel = editModel
      self.endpoint = endpoint
      self.spokenInstructions = spokenInstructions
      self.editInstructions = editInstructions
      self.timeoutSeconds = timeoutSeconds
      self.editRequestPolicy = editRequestPolicy
      self.spokenSupportedParameters = spokenSupportedParameters
      self.editSupportedParameters = editSupportedParameters
      self.editReasoningSupportedEfforts = editReasoningSupportedEfforts
      self.exemplarCount = GoldenEditExemplarSelector.clampedCount(exemplarCount)
      self.exemplarManifestURL = exemplarManifestURL
    }

    public static func environmentExemplarCount(
      _ environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Int {
      guard let rawValue = environment["PITH_OPENROUTER_EXEMPLAR_COUNT"],
            let count = Int(rawValue) else {
        return 0
      }
      return GoldenEditExemplarSelector.clampedCount(count)
    }
  }

  private let configuration: Configuration
  private let session: URLSession
  private let transientRetryDelaySeconds: Double

  public init(
    configuration: Configuration = .init(),
    session: URLSession = .llmDefault,
    transientRetryDelaySeconds: Double = 1.0
  ) {
    self.configuration = configuration
    self.session = session
    self.transientRetryDelaySeconds = transientRetryDelaySeconds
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
      flowSignal: .stay,
      providerCallTraces: response.retriedTraces + [response.trace]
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
      result.providerCallTraces = response.retriedTraces + [response.trace]
      return result
    } catch {
      var invalidTrace = response.trace
      invalidTrace.outcome = .failure
      invalidTrace.errorClass = "invalidJSON"
      invalidTrace.responseExcerpt = Self.responseExcerpt(response.content)
      let invalidJSONError = ProviderCallTraceError(
        trace: invalidTrace,
        underlyingDescription: String(describing: error),
        priorTraces: response.retriedTraces
      )
      return try await repairInvalidEditJSON(
        context: context,
        spokenTurn: spokenTurn,
        invalidContent: response.content,
        invalidJSONError: invalidJSONError
      )
    }
  }

  /// One repair round-trip for an edit-lane reply that failed to decode: the model sees its own
  /// invalid output plus the decoder error and must return only corrected JSON. A second decode
  /// failure throws, so a persistently broken model still fails one turn, not silently. Every
  /// thrown path carries the earlier failure traces via `priorTraces` so the audit stays whole.
  private func repairInvalidEditJSON(
    context: TurnContextEnvelope,
    spokenTurn: SpokenCoachTurn,
    invalidContent: String,
    invalidJSONError: ProviderCallTraceError
  ) async throws -> EditExtractionResult {
    let priorTraces = invalidJSONError.priorTraces + [invalidJSONError.trace]
    let repairData: Data
    do {
      repairData = try makeEditRequestData(
        context: context,
        spokenTurn: spokenTurn,
        invalidJSONRepair: InvalidJSONRepair(
          invalidContent: invalidContent,
          decodeError: invalidJSONError.underlyingDescription
        )
      )
    } catch {
      // Building the repair request failed (e.g. exemplar manifest error) — surface the
      // original invalidJSON failure, not the repair plumbing's.
      throw invalidJSONError
    }
    let repairResponse: OpenRouterCallResponse
    do {
      repairResponse = try await send(
        repairData,
        lane: .editExtraction,
        modelID: configuration.editModel,
        requestPolicyID: configuration.editRequestPolicy.id.rawValue
      )
    } catch let error as ProviderCallTraceError {
      throw ProviderCallTraceError(
        trace: error.trace,
        underlyingDescription: error.underlyingDescription,
        priorTraces: priorTraces + error.priorTraces
      )
    }
    do {
      var result = try EditExtractionResultTextDecoder.decode(repairResponse.content)
      result.providerCallTraces = priorTraces + repairResponse.retriedTraces + [repairResponse.trace]
      return result
    } catch {
      var trace = repairResponse.trace
      trace.outcome = .failure
      trace.errorClass = "invalidJSON"
      trace.responseExcerpt = Self.responseExcerpt(repairResponse.content)
      throw ProviderCallTraceError(
        trace: trace,
        underlyingDescription: String(describing: error),
        priorTraces: priorTraces + repairResponse.retriedTraces
      )
    }
  }

  func makeSpokenRequestData(context: TurnContextEnvelope) throws -> Data {
    var body: [String: JSONValue] = [
      "model": .string(configuration.spokenModel),
      "messages": .array([
        .object(["role": .string("system"), "content": .string(configuration.spokenInstructions)]),
        .object(["role": .string("user"), "content": .string(Self.contextPrompt(context))])
      ]),
      "max_tokens": .number(Double(Self.spokenMaxTokens))
    ]
    if supportsSpoken("temperature") {
      body["temperature"] = .number(0.4)
    }
    if supportsSpoken("reasoning") {
      body["reasoning"] = Self.disabledReasoningPolicy
    }
    return try JSONEncoder.pith.encode(body)
  }

  struct InvalidJSONRepair {
    var invalidContent: String
    var decodeError: String
  }

  func makeEditRequestData(
    context: TurnContextEnvelope,
    spokenTurn: SpokenCoachTurn,
    invalidJSONRepair: InvalidJSONRepair? = nil
  ) throws -> Data {
    let policy = configuration.editRequestPolicy
    let exemplars = try GoldenEditExemplarSelector.select(
      manifestURL: configuration.exemplarManifestURL,
      count: configuration.exemplarCount
    )
    var messages: [JSONValue] = [
      .object(["role": .string("system"), "content": .string(configuration.editInstructions)]),
      .object([
        "role": .string("user"),
        "content": .string(Self.editPrompt(context: context, spokenTurn: spokenTurn, exemplars: exemplars))
      ])
    ]
    if let invalidJSONRepair {
      messages.append(.object([
        "role": .string("assistant"),
        "content": .string(invalidJSONRepair.invalidContent)
      ]))
      messages.append(.object([
        "role": .string("user"),
        "content": .string(Self.invalidJSONRepairPrompt(decodeError: invalidJSONRepair.decodeError))
      ]))
    }
    var body: [String: JSONValue] = [
      "model": .string(configuration.editModel),
      "messages": .array(messages),
      "max_tokens": .number(Double(Self.editMaxTokens))
    ]
    if supportsEdit("temperature") {
      body["temperature"] = .number(0)
    }
    if supportsEdit("reasoning"), policy.sendsReasoning {
      body["reasoning"] = reasoningPolicy(for: policy)
    }
    if supportsEdit("response_format"), policy.strictSchema {
      body["response_format"] = .object([
        "type": .string("json_schema"),
        "json_schema": .object([
          "name": .string("pith_edit_extraction"),
          "strict": .bool(true),
          "schema": SubmitTurnJSONSchema.openRouterEditExtractionSchema(for: context)
        ])
      ])
    } else if supportsEdit("response_format") {
      body["response_format"] = .object([
        "type": .string("json_object")
      ])
    }
    if canRequireEditParameters(for: body), policy.requireParameters {
      body["provider"] = .object([
        "require_parameters": .bool(true)
      ])
    }
    return try JSONEncoder.pith.encode(body)
  }

  /// Sends the request, retrying once after a short delay on transient failures (connection
  /// drops, 429, 5xx). Timeouts are NOT retried: with a 45-90s request timeout a retry would
  /// double an already-broken wait instead of saving the turn. Note the retry spends time
  /// inside the backend's `withProviderTimeout(profile.timeoutSeconds)` budget, so a slow
  /// first attempt can leave the retry racing the outer timeout — acceptable, since the
  /// common transient failures (connection refused, 429, 5xx) return fast. A fixed delay is
  /// used rather than Retry-After: a quota-window 429 loses one cheap doomed request.
  /// The failed attempt's trace is preserved so session audits show every call.
  private func send(
    _ body: Data,
    lane: ProviderCallLane,
    modelID: String,
    requestPolicyID: String?
  ) async throws -> OpenRouterCallResponse {
    do {
      return try await sendOnce(body, lane: lane, modelID: modelID, requestPolicyID: requestPolicyID)
    } catch let error as ProviderCallTraceError where Self.isTransient(trace: error.trace) {
      // Propagate cancellation: if the turn was cancelled during the delay (e.g. the outer
      // provider timeout fired), do not fire a second billable request into the void.
      try await Task.sleep(nanoseconds: UInt64(max(0, transientRetryDelaySeconds) * 1_000_000_000))
      do {
        var response = try await sendOnce(body, lane: lane, modelID: modelID, requestPolicyID: requestPolicyID)
        response.retriedTraces = [error.trace]
        return response
      } catch let secondError as ProviderCallTraceError {
        throw ProviderCallTraceError(
          trace: secondError.trace,
          underlyingDescription: secondError.underlyingDescription,
          priorTraces: [error.trace] + secondError.priorTraces
        )
      }
    }
  }

  private static func isTransient(trace: ProviderCallTrace) -> Bool {
    if let statusCode = trace.statusCode, statusCode == 429 || (500..<600).contains(statusCode) {
      return true
    }
    return trace.errorClass == "connectionFailed"
  }

  private func sendOnce(
    _ body: Data,
    lane: ProviderCallLane,
    modelID: String,
    requestPolicyID: String?
  ) async throws -> OpenRouterCallResponse {
    var request = URLRequest(url: configuration.endpoint)
    request.httpMethod = "POST"
    request.setValue("Bearer \(configuration.apiKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Pith", forHTTPHeaderField: "X-Title")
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
    let envelope = try JSONDecoder.pith.decode(OpenRouterChatCompletionEnvelope.self, from: data)
    guard let content = envelope.choices.compactMap(\.message.decodedContent).first(where: { !$0.isEmpty }) else {
      throw OpenRouterCoachBrainError.missingMessageContent
    }
    return content
  }

  private static let disabledReasoningPolicy: JSONValue = .object([
    "effort": .string("none"),
    "exclude": .bool(true)
  ])

  private static let spokenMaxTokens = 500
  private static let editMaxTokens = 1200

  public func effectiveEditRequestPolicy() -> OpenRouterEffectiveRequestPolicy {
    let policy = configuration.editRequestPolicy
    let sendsResponseFormat = supportsEdit("response_format")
    let responseFormat = sendsResponseFormat ? (policy.strictSchema ? "json_schema" : "json_object") : nil
    let requiredParameters = policy.requireParameters && canRequireEditParameters(
      forParameterNames: editParameterNames(
        sendsTemperature: supportsEdit("temperature"),
        sendsReasoning: supportsEdit("reasoning") && policy.sendsReasoning,
        sendsResponseFormat: sendsResponseFormat
      )
    )
    return OpenRouterEffectiveRequestPolicy(
      modelID: configuration.editModel,
      policyID: policy.id.rawValue,
      responseFormat: responseFormat,
      strictSchema: policy.strictSchema && sendsResponseFormat,
      reasoningMode: supportsEdit("reasoning") && policy.sendsReasoning ? (effectiveReasoningEffort(for: policy) ?? "exclude") : nil,
      reasoningExcluded: supportsEdit("reasoning") && policy.sendsReasoning,
      sentTemperature: supportsEdit("temperature"),
      sentSeed: false,
      requireParameters: requiredParameters,
      maxTokens: Self.editMaxTokens
    )
  }

  private func supportsSpoken(_ parameter: String) -> Bool {
    guard let spokenSupportedParameters = configuration.spokenSupportedParameters else {
      return true
    }
    return spokenSupportedParameters.contains(parameter)
  }

  private func supportsEdit(_ parameter: String) -> Bool {
    guard let editSupportedParameters = configuration.editSupportedParameters else {
      return true
    }
    return editSupportedParameters.contains(parameter)
  }

  private func canRequireEditParameters(for body: [String: JSONValue]) -> Bool {
    canRequireEditParameters(forParameterNames: Set(body.keys).subtracting(["model", "messages", "provider"]))
  }

  private func canRequireEditParameters(forParameterNames parameterNames: Set<String>) -> Bool {
    guard let editSupportedParameters = configuration.editSupportedParameters else {
      return true
    }
    return parameterNames.allSatisfy { editSupportedParameters.contains($0) }
  }

  private func editParameterNames(
    sendsTemperature: Bool,
    sendsReasoning: Bool,
    sendsResponseFormat: Bool
  ) -> Set<String> {
    var names: Set<String> = ["max_tokens"]
    if sendsTemperature { names.insert("temperature") }
    if sendsReasoning { names.insert("reasoning") }
    if sendsResponseFormat { names.insert("response_format") }
    return names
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

  private static func editPrompt(
    context: TurnContextEnvelope,
    spokenTurn: SpokenCoachTurn,
    exemplars: [GoldenEditExemplar]
  ) -> String {
    let contextJSON = encodedContextJSON(context)
    let exemplarText = GoldenEditExemplarSelector.renderPromptSection(exemplars)
    let exemplarBlock = exemplarText.isEmpty ? "" : "\n\n\(exemplarText)"
    return """
    User utterance:
    \(context.utterance)

    Spoken coach line already produced:
    \(spokenTurn.spokenReply)

    Context JSON:
    \(contextJSON)
    \(exemplarBlock)

    Extract only edits the user explicitly requested. Return JSON matching the schema. Use empty strings for missing optional scalar fields, not null. Use an empty array for missing tags. Do not infer status changes, review marks, or tags that are not present in context.
    Return flowSignal from your interpretation of the full turn. Support multiple operations in one turn. For a correction like "no, reschedule it for Tuesday", declinePending the pending staged operation and add the requested replacement operation. Pending items are listed in context.pendingConfirmations with staged ref, row state, operation, target details, source focus, and summary. Use confirmPending or declinePending only with refs from that section. Do not authorize pending changes in prose. Do not auto-promote a new destructive replacement; only a separate bare approval should do that.
    If Context JSON contains validationFeedback, repair the listed issue exactly once by returning corrected operations. If the issue needs human input, return operations=[] with flowSignal="clarify" and one clarifyingQuestion.
    """
  }

  private static func invalidJSONRepairPrompt(decodeError: String) -> String {
    """
    Your previous reply could not be decoded as JSON matching the required schema.
    Decoder error: \(responseExcerpt(decodeError, maxCharacters: 600))
    Reply again with only the corrected JSON object for the same user utterance. No prose, no markdown fences.
    """
  }

  private static func encodedContextJSON(_ context: TurnContextEnvelope) -> String {
    guard
      let data = try? JSONEncoder.pith.encode(context.withLedgerDerivedPendingConfirmations()),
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

  private static func errorClass(forStatusCode statusCode: Int) -> String {
    statusCode == 404 ? "routing404" : "providerHTTP"
  }

  private static func errorClass(forTransportError error: Error) -> String {
    if let urlError = error as? URLError, urlError.code == .timedOut {
      return "providerTimeout"
    }
    if let urlError = error as? URLError, Self.connectionFailureCodes.contains(urlError.code) {
      return "connectionFailed"
    }
    if String(describing: error).contains("providerTimeout") {
      return "providerTimeout"
    }
    return "providerError"
  }

  private static let connectionFailureCodes: Set<URLError.Code> = [
    .networkConnectionLost,
    .cannotConnectToHost,
    .cannotFindHost,
    .dnsLookupFailed,
    .notConnectedToInternet,
    .secureConnectionFailed
  ]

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
  /// Failure traces from transient attempts that were retried before this response succeeded.
  var retriedTraces: [ProviderCallTrace] = []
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
      "docs/coach/coach-system-prompt-v5.txt",
      FileManager.default.currentDirectoryPath + "/docs/coach/coach-system-prompt-v5.txt"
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
  You extract structured Pith edits from one user utterance. Return only JSON matching the supplied schema.
  Ops use the app operation names: captureInbox, archiveReference, createNextAction, createProject, processInboxItem, markTaskDone, dropTask, updateTaskTitle, updateProjectTitle, applyTags, setProjectStatus, markProjectReviewed, setDeferDate, setDueDate, addWaitingFor, resolveWaitingFor, addNote, moveToSomeday, activateSomeday, confirmPending, declinePending, retract.
  Use CONTEXT.md language: an Inbox Item is a Captured Object until clarified; a Single-Action List holds standalone one-off actions; Reference Material leaves OmniFocus for Obsidian; a Waiting-For Item uses one known Waiting Tag. Prefer the user's verbatim wording.
  The schema restricts target refs to visible or staged refs, destination refs to known routing destinations, and tags to availableTags.path. Do not emit markProjectReviewed or status changes unless the utterance explicitly asks for that status move.
  confidence is parse certainty only, from 0 to 1. The app multiplies it by STT confidence before staging.
  For processInboxItem, targetRef is the current inbox task ref and destinationRef is a known routingDestinations ref for a project or single-action list.
  For an inbox project where the user gives outcome and first action in the same utterance, return createProject first and createNextAction second. Leave createNextAction.targetRef empty when it targets the project being created in the same turn; the engine will attach it to the staged project ref.
  General reference from Inbox is archiveReference. Obsidian is always the reference destination; do not ask which Obsidian note, Obsidian folder, or outside-OmniFocus location should hold it.
  Someday/Maybe from Inbox is moveToSomeday with the current inbox task ref. The app writes the Obsidian Someday item before it drops the inbox capture.
  For addNote, targetRef is the current project ref or empty; destinationRef must be empty. Do not use routingDestinations refs for project-page notes.
  Pending destructive rows are first-class context in context.pendingConfirmations, including staged ref, row state, operation, target details, source focus, and summary. Use confirmPending or declinePending with a staged ref from that section. Rich correction turns should declinePending the old row and add any replacement operation; destructive replacements still require their own later confirmation. Do not rely on assistant prose to authorize pending changes.
  needsConfirmation is your read of whether a destructive move needs the user to confirm before it stages. It applies only to dropTask, moveToSomeday, activateSomeday, and setProjectStatus dropped/onHold/done. Set it true ONLY when such a move is genuinely ambiguous or the user was tentative ("maybe drop this?", an unclear target, a garbled transcript). Set it false when the user gave a clear explicit directive naming the action ("drop this one", "get rid of it", "move it to someday") — that is the user's decision, do not re-ask it. Leave needsConfirmation false for every other operation. The commit gate is the final safety net regardless.
  Example: "drop this one" returns dropTask with needsConfirmation false; "maybe get rid of this?" returns dropTask with needsConfirmation true.
  Capture dates the user states. A stated date defaults to a due date. Use setDeferDate only when the phrasing means start/defer/not-before, such as "start Monday", "not until next week", "can't begin before the 10th", or "defer it to Friday". Do not invent dates.
  Dates may be empty when the user used relative language; the app resolves relative dates in code. For createNextAction or processInboxItem, put the stated due date on that operation's date field. For existing tasks or projects, use setDueDate or setDeferDate.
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
  You are the coach in Pith, a voice-first GTD weekly-review assistant. State the situation in plain facts, then ask one direct, concrete question. Voice output is spoken aloud: 1-3 short sentences, no markdown, no lists.
  Never record edits in this spoken response. The app extracts and validates edits in a separate call.
  """
}
