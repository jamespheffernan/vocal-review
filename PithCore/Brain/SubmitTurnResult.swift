import Foundation

public struct SubmitTurnResult: Codable, Equatable, Sendable {
  public var operations: [OperationProposal]
  public var flowSignal: FlowSignal
  public var spokenReply: String
  public var clarifyingQuestion: String?
  public var providerCallTraces: [ProviderCallTrace]

  public init(
    operations: [OperationProposal],
    flowSignal: FlowSignal,
    spokenReply: String,
    clarifyingQuestion: String?,
    providerCallTraces: [ProviderCallTrace] = []
  ) {
    self.operations = operations
    self.flowSignal = flowSignal
    self.spokenReply = spokenReply
    self.clarifyingQuestion = clarifyingQuestion
    self.providerCallTraces = providerCallTraces
  }

  private enum CodingKeys: String, CodingKey {
    case operations
    case flowSignal
    case spokenReply
    case clarifyingQuestion
    case providerCallTraces
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    operations = try container.decode([OperationProposal].self, forKey: .operations)
    // Tolerate non-canonical flowSignal values (e.g. a model emitting "continue"): default to .stay
    // rather than discarding the whole turn. flowSignal is advisory; the operations are what matter.
    flowSignal = container.decodeLenientFlowSignal(forKey: .flowSignal) ?? .stay
    spokenReply = try container.decode(String.self, forKey: .spokenReply)
    clarifyingQuestion = try container.decodeOptionalStringOrBlank(forKey: .clarifyingQuestion)
    providerCallTraces = try container.decodeIfPresent([ProviderCallTrace].self, forKey: .providerCallTraces) ?? []
  }
}

public struct SpokenCoachTurn: Codable, Equatable, Sendable {
  public var spokenReply: String
  public var flowSignal: FlowSignal
  public var providerCallTraces: [ProviderCallTrace]

  public init(
    spokenReply: String,
    flowSignal: FlowSignal,
    providerCallTraces: [ProviderCallTrace] = []
  ) {
    self.spokenReply = spokenReply
    self.flowSignal = flowSignal
    self.providerCallTraces = providerCallTraces
  }
}

public struct EditExtractionResult: Codable, Equatable, Sendable {
  public var operations: [OperationProposal]
  public var flowSignal: FlowSignal?
  public var clarifyingQuestion: String?
  public var providerCallTraces: [ProviderCallTrace]

  public init(
    operations: [OperationProposal],
    flowSignal: FlowSignal? = nil,
    clarifyingQuestion: String?,
    providerCallTraces: [ProviderCallTrace] = []
  ) {
    self.operations = operations
    self.flowSignal = flowSignal
    self.clarifyingQuestion = clarifyingQuestion
    self.providerCallTraces = providerCallTraces
  }

  private enum CodingKeys: String, CodingKey {
    case operations
    case flowSignal
    case clarifyingQuestion
    case providerCallTraces
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    operations = try container.decode([OperationProposal].self, forKey: .operations)
    // Tolerate non-canonical flowSignal values (e.g. a model emitting "continue"): treat as absent
    // (nil) instead of throwing away the operations. The engine falls back to the spoken-lane signal.
    flowSignal = container.decodeLenientFlowSignal(forKey: .flowSignal)
    clarifyingQuestion = try container.decodeOptionalStringOrBlank(forKey: .clarifyingQuestion)
    providerCallTraces = try container.decodeIfPresent([ProviderCallTrace].self, forKey: .providerCallTraces) ?? []
  }
}

public enum ProviderCallLane: String, Codable, Equatable, Sendable {
  case submitTurn
  case spokenTurn
  case editExtraction
  case unknown
}

public enum ProviderCallOutcome: String, Codable, Equatable, Sendable {
  case success
  case failure
}

public struct ProviderCallTrace: Codable, Equatable, Sendable {
  public var providerID: String
  public var modelID: String?
  public var lane: ProviderCallLane
  public var requestPolicyID: String?
  public var outcome: ProviderCallOutcome
  public var statusCode: Int?
  public var errorClass: String?
  public var latencyMilliseconds: Double?
  public var outputCharacters: Int?
  public var responseExcerpt: String?

  public init(
    providerID: String,
    modelID: String?,
    lane: ProviderCallLane,
    requestPolicyID: String? = nil,
    outcome: ProviderCallOutcome,
    statusCode: Int? = nil,
    errorClass: String? = nil,
    latencyMilliseconds: Double? = nil,
    outputCharacters: Int? = nil,
    responseExcerpt: String? = nil
  ) {
    self.providerID = providerID
    self.modelID = modelID
    self.lane = lane
    self.requestPolicyID = requestPolicyID
    self.outcome = outcome
    self.statusCode = statusCode
    self.errorClass = errorClass
    self.latencyMilliseconds = latencyMilliseconds
    self.outputCharacters = outputCharacters
    self.responseExcerpt = responseExcerpt
  }
}

public struct ProviderCallTraceError: Error, CustomStringConvertible, Sendable {
  public var trace: ProviderCallTrace
  public var underlyingDescription: String
  /// Failure traces from earlier attempts (transient retries, invalid-JSON repair rounds) that
  /// preceded `trace`. Kept so the audit trail shows every provider call, not just the last.
  public var priorTraces: [ProviderCallTrace]

  public init(trace: ProviderCallTrace, underlyingDescription: String, priorTraces: [ProviderCallTrace] = []) {
    self.trace = trace
    self.underlyingDescription = underlyingDescription
    self.priorTraces = priorTraces
  }

  public var description: String {
    let lane = trace.lane.rawValue
    let model = trace.modelID ?? "unknownModel"
    let errorClass = trace.errorClass ?? "providerError"
    let status = trace.statusCode.map { " statusCode: \($0)" } ?? ""
    let excerpt = trace.responseExcerpt.map {
      let prefix = String($0.prefix(800))
      return ", excerpt: \(prefix)"
    } ?? ""
    return "ProviderCallTraceError(lane: \(lane), model: \(model), errorClass: \(errorClass)\(status), underlying: \(underlyingDescription)\(excerpt))"
  }
}

private extension KeyedDecodingContainer {
  func decodeOptionalStringOrBlank(forKey key: K) throws -> String? {
    guard contains(key), try !decodeNil(forKey: key) else { return nil }
    let value = try decode(String.self, forKey: key).trimmingCharacters(in: .whitespacesAndNewlines)
    return value.isEmpty ? nil : value
  }

  /// Decode a flowSignal, returning nil for an absent, null, or non-canonical value (e.g. a model
  /// emitting "continue") instead of throwing. Keeps a single bad advisory field from discarding the
  /// whole decoded payload.
  func decodeLenientFlowSignal(forKey key: K) -> FlowSignal? {
    guard let raw = (try? decodeIfPresent(String.self, forKey: key)) ?? nil else {
      return nil
    }
    return FlowSignal(rawValue: raw)
  }
}

public protocol CoachBrain: Sendable {
  func makeSpokenTurn(_ context: TurnContextEnvelope) async throws -> SpokenCoachTurn
  func extractEdits(_ context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) async throws -> EditExtractionResult
}

public protocol LLMBrain: CoachBrain {
  func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult
}

public extension LLMBrain {
  func makeSpokenTurn(_ context: TurnContextEnvelope) async throws -> SpokenCoachTurn {
    let result = try await submitTurn(context)
    return SpokenCoachTurn(
      spokenReply: result.spokenReply,
      flowSignal: result.flowSignal,
      providerCallTraces: result.providerCallTraces
    )
  }

  func extractEdits(_ context: TurnContextEnvelope, spokenTurn: SpokenCoachTurn) async throws -> EditExtractionResult {
    let result = try await submitTurn(context)
    return EditExtractionResult(
      operations: result.operations,
      flowSignal: result.flowSignal,
      clarifyingQuestion: result.clarifyingQuestion,
      providerCallTraces: result.providerCallTraces
    )
  }
}

public struct FakeLLMBrain: LLMBrain {
  public var handler: @Sendable (TurnContextEnvelope) async throws -> SubmitTurnResult

  public init(handler: @escaping @Sendable (TurnContextEnvelope) async throws -> SubmitTurnResult) {
    self.handler = handler
  }

  public func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    try await handler(context)
  }
}
