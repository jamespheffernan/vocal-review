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
  public var latencyMilliseconds: Double
  public var outcome: ProviderTraceOutcome
  public var outputCharacters: Int?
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
    latencyMilliseconds: Double,
    outcome: ProviderTraceOutcome,
    outputCharacters: Int? = nil,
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
    self.latencyMilliseconds = latencyMilliseconds
    self.outcome = outcome
    self.outputCharacters = outputCharacters
    self.errorDescription = errorDescription
  }

  public var eventMetadata: [String: String] {
    [
      "profileID": profileID,
      "providerID": providerID,
      "component": component.rawValue,
      "modelID": modelID ?? "",
      "promptVersion": promptVersion,
      "schemaVersion": schemaVersion,
      "latencyMilliseconds": String(format: "%.1f", latencyMilliseconds),
      "outcome": outcome.rawValue,
      "outputCharacters": outputCharacters.map(String.init) ?? "",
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
