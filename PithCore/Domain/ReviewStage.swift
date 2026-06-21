import Foundation

public enum ReviewStage: String, Codable, CaseIterable, Sendable {
  case kickoff
  case getClear
  case projectWalk
  case stageCommitGate
  case close

  public var displayName: String {
    switch self {
    case .kickoff: "Kickoff"
    case .getClear: "Get Clear"
    case .projectWalk: "Get Current"
    case .stageCommitGate: "Commit Gate"
    case .close: "Close"
    }
  }
}

public enum ReviewSubStep: String, Codable, CaseIterable, Sendable {
  case awaitingDecision
  case confirming
  case clarifying
  case committing

  public var displayName: String {
    switch self {
    case .awaitingDecision: "Awaiting decision"
    case .confirming: "Confirming"
    case .clarifying: "Clarifying"
    case .committing: "Committing"
    }
  }
}

public enum FlowSignal: String, Codable, CaseIterable, Sendable {
  case advance
  case stay
  case goBack
  case clarify
  case wrap
  case checkpointResponse
}

