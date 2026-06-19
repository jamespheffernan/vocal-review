import Foundation

public enum ProjectStatus: String, Codable, CaseIterable, Sendable {
  case active
  case onHold
  case dropped
  case done

  public var displayName: String {
    switch self {
    case .active: "Active"
    case .onHold: "On hold"
    case .dropped: "Dropped"
    case .done: "Done"
    }
  }

  public var isDestructiveForReview: Bool {
    switch self {
    case .active: false
    case .onHold, .dropped, .done: true
    }
  }
}

