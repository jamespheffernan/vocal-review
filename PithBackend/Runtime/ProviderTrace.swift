import Foundation

public struct ProviderTrace: Codable, Equatable, Identifiable, Sendable {
  public var id: UUID
  public var date: Date
  public var profileID: String
  public var providerID: String
  public var component: ProviderTraceComponent
  public var modelID: String?
  public var promptVersion: String
  public var schemaVersion: String
  public var requestPolicyID: String?
  public var statusCode: Int?
  public var errorClass: String?
  public var latencyMilliseconds: Double
  public var outcome: ProviderTraceOutcome
  public var outputCharacters: Int?
  public var responseExcerpt: String?
  public var errorDescription: String?

  public init(
    id: UUID = UUID(),
    date: Date = Date(),
    profileID: String,
    providerID: String,
    component: ProviderTraceComponent,
    modelID: String?,
    promptVersion: String,
    schemaVersion: String,
    requestPolicyID: String? = nil,
    statusCode: Int? = nil,
    errorClass: String? = nil,
    latencyMilliseconds: Double,
    outcome: ProviderTraceOutcome,
    outputCharacters: Int? = nil,
    responseExcerpt: String? = nil,
    errorDescription: String? = nil
  ) {
    self.id = id
    self.date = date
    self.profileID = profileID
    self.providerID = providerID
    self.component = component
    self.modelID = modelID
    self.promptVersion = promptVersion
    self.schemaVersion = schemaVersion
    self.requestPolicyID = requestPolicyID
    self.statusCode = statusCode
    self.errorClass = errorClass
    self.latencyMilliseconds = latencyMilliseconds
    self.outcome = outcome
    self.outputCharacters = outputCharacters
    self.responseExcerpt = responseExcerpt
    self.errorDescription = errorDescription
  }

  public var eventMetadata: [String: String] {
    [
      "profileID": profileID,
      "providerID": providerID,
      "component": component.rawValue,
      "modelID": modelID ?? "",
      "requestPolicyID": requestPolicyID ?? "",
      "promptVersion": promptVersion,
      "schemaVersion": schemaVersion,
      "statusCode": statusCode.map(String.init) ?? "",
      "errorClass": errorClass ?? "",
      "latencyMilliseconds": String(format: "%.1f", latencyMilliseconds),
      "outcome": outcome.rawValue,
      "outputCharacters": outputCharacters.map(String.init) ?? "",
      "responseExcerpt": responseExcerpt ?? "",
      "error": errorDescription ?? ""
    ]
  }
}

public enum ProviderTraceComponent: String, Codable, Equatable, Sendable {
  case submitTurn
  case spokenTurn
  case editExtraction
  case transcription
  case synthesis
}

public enum ProviderTraceOutcome: String, Codable, Equatable, Sendable {
  case success
  case failure
}

public actor ProviderTraceRecorder {
  private var traces: [ProviderTrace] = []

  public init() {}

  public func record(_ trace: ProviderTrace) {
    traces.append(trace)
  }

  public func drain() -> [ProviderTrace] {
    let drained = traces
    traces.removeAll()
    return drained
  }
}
