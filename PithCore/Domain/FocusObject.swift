import Foundation

public enum FocusKind: String, Codable, Sendable {
  case project
  case inboxItem
  case waitingFor
  case somedayItem
  case calendarEvent
  case none
}

public struct FocusObject: Codable, Equatable, Sendable {
  public var kind: FocusKind
  public var project: ProjectSnapshot?
  public var task: TaskSnapshot?
  public var title: String?
  public var obsidianExcerpt: String?

  public init(
    kind: FocusKind,
    project: ProjectSnapshot? = nil,
    task: TaskSnapshot? = nil,
    title: String? = nil,
    obsidianExcerpt: String? = nil
  ) {
    self.kind = kind
    self.project = project
    self.task = task
    self.title = title
    self.obsidianExcerpt = obsidianExcerpt
  }

  public static func project(_ project: ProjectSnapshot) -> FocusObject {
    FocusObject(
      kind: .project,
      project: project,
      title: project.name,
      obsidianExcerpt: project.obsidianExcerpt
    )
  }

  public static func inboxItem(_ task: TaskSnapshot) -> FocusObject {
    FocusObject(
      kind: .inboxItem,
      task: task,
      title: task.name
    )
  }
}
