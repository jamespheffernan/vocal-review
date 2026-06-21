import Foundation

public struct OpenRouterRequestPolicy: Codable, Equatable, Sendable {
  public enum ID: String, Codable, CaseIterable, Sendable {
    case strictExcludeReasoning = "strict-exclude-reasoning"
    case strictLowReasoning = "strict-low-reasoning"
    case strictMediumReasoning = "strict-medium-reasoning"
    case schemaNoReasoningParam = "schema-no-reasoning-param"
    case jsonModeFallback = "json-mode-fallback"
  }

  public var id: ID

  public init(id: ID = .strictExcludeReasoning) {
    self.id = id
  }

  public static var defaultEdit: OpenRouterRequestPolicy {
    OpenRouterRequestPolicy(id: .strictExcludeReasoning)
  }

  public static func named(_ rawValue: String?) -> OpenRouterRequestPolicy {
    guard
      let rawValue,
      let id = ID(rawValue: rawValue.trimmingCharacters(in: .whitespacesAndNewlines))
    else {
      return .defaultEdit
    }
    return OpenRouterRequestPolicy(id: id)
  }

  public var strictSchema: Bool {
    id != .jsonModeFallback
  }

  public var requireParameters: Bool {
    id != .jsonModeFallback
  }

  public var reasoningEffort: String? {
    switch id {
    case .strictLowReasoning:
      "low"
    case .strictMediumReasoning:
      "medium"
    default:
      nil
    }
  }

  public var sendsReasoning: Bool {
    switch id {
    case .schemaNoReasoningParam, .jsonModeFallback:
      false
    default:
      true
    }
  }
}

public struct OpenRouterEffectiveRequestPolicy: Codable, Equatable, Sendable {
  public var modelID: String
  public var policyID: String
  public var responseFormat: String?
  public var strictSchema: Bool
  public var reasoningMode: String?
  public var reasoningExcluded: Bool
  public var sentTemperature: Bool
  public var sentSeed: Bool
  public var requireParameters: Bool
  public var maxTokens: Int

  public init(
    modelID: String,
    policyID: String,
    responseFormat: String?,
    strictSchema: Bool,
    reasoningMode: String?,
    reasoningExcluded: Bool,
    sentTemperature: Bool,
    sentSeed: Bool,
    requireParameters: Bool,
    maxTokens: Int
  ) {
    self.modelID = modelID
    self.policyID = policyID
    self.responseFormat = responseFormat
    self.strictSchema = strictSchema
    self.reasoningMode = reasoningMode
    self.reasoningExcluded = reasoningExcluded
    self.sentTemperature = sentTemperature
    self.sentSeed = sentSeed
    self.requireParameters = requireParameters
    self.maxTokens = maxTokens
  }
}
