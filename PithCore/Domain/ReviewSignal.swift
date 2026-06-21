import Foundation

public enum ReviewSignalKind: String, Codable, Sendable {
  case blockedBy
  case sharedContext
  case sharedWaitingOn
  case orphan
  case duplicate
  case aggregate
  case recurringActionFreshness
  case twoMinuteAction
}

public struct ReviewSignal: Codable, Equatable, Sendable {
  public var kind: ReviewSignalKind
  public var text: String
  public var projectRefs: [String]

  public init(kind: ReviewSignalKind, text: String, projectRefs: [String] = []) {
    self.kind = kind
    self.text = text
    self.projectRefs = projectRefs
  }

  public var signalLine: String {
    "SIGNAL: \(text)"
  }
}
