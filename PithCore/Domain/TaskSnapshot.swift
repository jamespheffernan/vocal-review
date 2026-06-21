import Foundation

public struct TaskSnapshot: Codable, Equatable, Identifiable, Sendable {
  public let id: String
  public var name: String
  public var flagged: Bool
  public var completed: Bool
  public var tags: [String]
  public var note: String?
  public var attachmentCount: Int?
  public var added: Date?
  public var modified: Date?
  public var deferDate: Date?
  public var dueDate: Date?
  public var completionDate: Date?
  public var recurrenceRule: String?
  public var recurrenceTemplateDate: Date?
  public var recurrenceInstanceDate: Date?

  public init(
    id: String,
    name: String,
    flagged: Bool = false,
    completed: Bool = false,
    tags: [String] = [],
    note: String? = nil,
    attachmentCount: Int? = nil,
    added: Date? = nil,
    modified: Date? = nil,
    deferDate: Date? = nil,
    dueDate: Date? = nil,
    completionDate: Date? = nil,
    recurrenceRule: String? = nil,
    recurrenceTemplateDate: Date? = nil,
    recurrenceInstanceDate: Date? = nil
  ) {
    self.id = id
    self.name = name
    self.flagged = flagged
    self.completed = completed
    self.tags = tags
    self.note = note
    self.attachmentCount = attachmentCount
    self.added = added
    self.modified = modified
    self.deferDate = deferDate
    self.dueDate = dueDate
    self.completionDate = completionDate
    self.recurrenceRule = recurrenceRule
    self.recurrenceTemplateDate = recurrenceTemplateDate
    self.recurrenceInstanceDate = recurrenceInstanceDate
  }

  public var isRecurring: Bool {
    guard let recurrenceRule else { return false }
    return !recurrenceRule.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
}

public struct OmniFocusTagSnapshot: Codable, Equatable, Identifiable, Sendable {
  public var id: String
  public var name: String
  public var path: String

  public init(id: String, name: String, path: String) {
    self.id = id
    self.name = name
    self.path = path
  }
}

public enum RoutingDestinationKind: String, Codable, CaseIterable, Sendable {
  case project
  case singleActionList
  case reference
  case someday

  public var displayName: String {
    switch self {
    case .project: "Project"
    case .singleActionList: "Single-action list"
    case .reference: "Reference"
    case .someday: "Someday/Maybe"
    }
  }
}

public struct RoutingDestinationSnapshot: Codable, Equatable, Identifiable, Sendable {
  public var id: String
  public var name: String
  public var kind: RoutingDestinationKind
  public var folder: String?
  public var tags: [String]

  public init(
    id: String,
    name: String,
    kind: RoutingDestinationKind,
    folder: String? = nil,
    tags: [String] = []
  ) {
    self.id = id
    self.name = name
    self.kind = kind
    self.folder = folder
    self.tags = tags
  }
}

public struct GitHubRepositorySnapshot: Codable, Equatable, Identifiable, Sendable {
  public var id: String
  public var name: String
  public var owner: String?
  public var path: String?

  public init(
    id: String,
    name: String,
    owner: String? = nil,
    path: String? = nil
  ) {
    self.id = id
    self.name = name
    self.owner = owner
    self.path = path
  }

  public var displayName: String {
    guard let owner, !owner.isEmpty else { return name }
    return "\(owner)/\(name)"
  }
}
