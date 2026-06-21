import Foundation

public struct ProjectSnapshot: Codable, Equatable, Identifiable, Sendable {
  public let id: String
  public var name: String
  public var folder: String?
  public var status: ProjectStatus
  public var remainingTaskCount: Int
  public var lastReviewed: Date?
  public var nextReview: Date?
  public var added: Date?
  public var modified: Date?
  public var deferDate: Date?
  public var dueDate: Date?
  public var recentlyCompletedTaskCount: Int
  public var stalled: Bool
  public var tasks: [TaskSnapshot]
  public var recentlyCompletedTasks: [TaskSnapshot]
  public var omnifocusNote: String?
  public var obsidianExcerpt: String?

  private enum CodingKeys: String, CodingKey {
    case id
    case name
    case folder
    case status
    case remainingTaskCount
    case lastReviewed
    case nextReview
    case added
    case modified
    case deferDate
    case dueDate
    case recentlyCompletedTaskCount
    case stalled
    case tasks
    case recentlyCompletedTasks
    case omnifocusNote
    case obsidianExcerpt
  }

  public init(
    id: String,
    name: String,
    folder: String? = nil,
    status: ProjectStatus = .active,
    remainingTaskCount: Int,
    lastReviewed: Date? = nil,
    nextReview: Date? = nil,
    added: Date? = nil,
    modified: Date? = nil,
    deferDate: Date? = nil,
    dueDate: Date? = nil,
    recentlyCompletedTaskCount: Int = 0,
    stalled: Bool = false,
    tasks: [TaskSnapshot] = [],
    recentlyCompletedTasks: [TaskSnapshot] = [],
    omnifocusNote: String? = nil,
    obsidianExcerpt: String? = nil
  ) {
    self.id = id
    self.name = name
    self.folder = folder
    self.status = status
    self.remainingTaskCount = remainingTaskCount
    self.lastReviewed = lastReviewed
    self.nextReview = nextReview
    self.added = added
    self.modified = modified
    self.deferDate = deferDate
    self.dueDate = dueDate
    self.recentlyCompletedTaskCount = recentlyCompletedTaskCount
    self.stalled = stalled
    self.tasks = tasks
    self.recentlyCompletedTasks = recentlyCompletedTasks
    self.omnifocusNote = omnifocusNote
    self.obsidianExcerpt = obsidianExcerpt
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decode(String.self, forKey: .id)
    name = try container.decode(String.self, forKey: .name)
    folder = try container.decodeIfPresent(String.self, forKey: .folder)
    status = try container.decodeIfPresent(ProjectStatus.self, forKey: .status) ?? .active
    remainingTaskCount = try container.decode(Int.self, forKey: .remainingTaskCount)
    lastReviewed = try container.decodeIfPresent(Date.self, forKey: .lastReviewed)
    nextReview = try container.decodeIfPresent(Date.self, forKey: .nextReview)
    added = try container.decodeIfPresent(Date.self, forKey: .added)
    modified = try container.decodeIfPresent(Date.self, forKey: .modified)
    deferDate = try container.decodeIfPresent(Date.self, forKey: .deferDate)
    dueDate = try container.decodeIfPresent(Date.self, forKey: .dueDate)
    recentlyCompletedTaskCount = try container.decodeIfPresent(Int.self, forKey: .recentlyCompletedTaskCount) ?? 0
    stalled = try container.decodeIfPresent(Bool.self, forKey: .stalled) ?? false
    tasks = try container.decodeIfPresent([TaskSnapshot].self, forKey: .tasks) ?? []
    recentlyCompletedTasks = try container.decodeIfPresent([TaskSnapshot].self, forKey: .recentlyCompletedTasks) ?? []
    omnifocusNote = try container.decodeIfPresent(String.self, forKey: .omnifocusNote)
    obsidianExcerpt = try container.decodeIfPresent(String.self, forKey: .obsidianExcerpt)
  }
}
