import Foundation

public enum StagedOperationState: String, Codable, Sendable {
  case pendingConfirmation
  case staged
  case retracted
  case applying
  case applied
  case failed
}

public enum StagedOperationTargetKind: String, Codable, Sendable {
  case project
  case task
  case stagedChange

  public var displayName: String {
    switch self {
    case .project: "Project"
    case .task: "Task"
    case .stagedChange: "Staged change"
    }
  }
}

public struct StagedOperation: Codable, Equatable, Identifiable, Sendable {
  public var id: UUID
  public var ref: String
  public var kind: OperationKind
  public var targetRef: String?
  public var targetID: String?
  public var targetName: String?
  public var targetKind: StagedOperationTargetKind?
  public var targetTags: [String]?
  public var destinationRef: String?
  public var destinationID: String?
  public var destinationName: String?
  public var destinationKind: RoutingDestinationKind?
  public var appliedTags: [String]?
  public var text: String?
  public var date: Date?
  public var status: ProjectStatus?
  public var summary: String
  public var needsConfirmation: Bool
  public var confidence: Double
  public var state: StagedOperationState
  public var sourceFocusID: String?
  public var sourceFocusKind: FocusKind?
  public var createdAt: Date

  public init(
    id: UUID = UUID(),
    ref: String,
    kind: OperationKind,
    targetRef: String?,
    targetID: String? = nil,
    targetName: String? = nil,
    targetKind: StagedOperationTargetKind? = nil,
    targetTags: [String]? = nil,
    destinationRef: String? = nil,
    destinationID: String? = nil,
    destinationName: String? = nil,
    destinationKind: RoutingDestinationKind? = nil,
    appliedTags: [String]? = nil,
    text: String? = nil,
    date: Date? = nil,
    status: ProjectStatus? = nil,
    summary: String,
    needsConfirmation: Bool,
    confidence: Double = 1.0,
    state: StagedOperationState = .staged,
    sourceFocusID: String? = nil,
    sourceFocusKind: FocusKind? = nil,
    createdAt: Date = Date()
  ) {
    self.id = id
    self.ref = ref
    self.kind = kind
    self.targetRef = targetRef
    self.targetID = targetID
    self.targetName = targetName
    self.targetKind = targetKind
    self.targetTags = targetTags
    self.destinationRef = destinationRef
    self.destinationID = destinationID
    self.destinationName = destinationName
    self.destinationKind = destinationKind
    self.appliedTags = appliedTags
    self.text = text
    self.date = date
    self.status = status
    self.summary = summary
    self.needsConfirmation = needsConfirmation
    self.confidence = Self.clampedConfidence(confidence)
    self.state = state
    self.sourceFocusID = sourceFocusID
    self.sourceFocusKind = sourceFocusKind
    self.createdAt = createdAt
  }

  private enum CodingKeys: String, CodingKey {
    case id
    case ref
    case kind
    case targetRef
    case targetID
    case targetName
    case targetKind
    case targetTags
    case destinationRef
    case destinationID
    case destinationName
    case destinationKind
    case appliedTags
    case text
    case date
    case status
    case summary
    case needsConfirmation
    case confidence
    case state
    case sourceFocusID
    case sourceFocusKind
    case createdAt
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decode(UUID.self, forKey: .id)
    ref = try container.decode(String.self, forKey: .ref)
    kind = try container.decode(OperationKind.self, forKey: .kind)
    targetRef = try container.decodeIfPresent(String.self, forKey: .targetRef)
    targetID = try container.decodeIfPresent(String.self, forKey: .targetID)
    targetName = try container.decodeIfPresent(String.self, forKey: .targetName)
    targetKind = try container.decodeIfPresent(StagedOperationTargetKind.self, forKey: .targetKind)
    targetTags = try container.decodeIfPresent([String].self, forKey: .targetTags)
    destinationRef = try container.decodeIfPresent(String.self, forKey: .destinationRef)
    destinationID = try container.decodeIfPresent(String.self, forKey: .destinationID)
    destinationName = try container.decodeIfPresent(String.self, forKey: .destinationName)
    destinationKind = try container.decodeIfPresent(RoutingDestinationKind.self, forKey: .destinationKind)
    appliedTags = try container.decodeIfPresent([String].self, forKey: .appliedTags)
    text = try container.decodeIfPresent(String.self, forKey: .text)
    date = try container.decodeIfPresent(Date.self, forKey: .date)
    status = try container.decodeIfPresent(ProjectStatus.self, forKey: .status)
    summary = try container.decode(String.self, forKey: .summary)
    needsConfirmation = try container.decode(Bool.self, forKey: .needsConfirmation)
    confidence = Self.clampedConfidence(try container.decodeIfPresent(Double.self, forKey: .confidence) ?? 1.0)
    state = try container.decode(StagedOperationState.self, forKey: .state)
    sourceFocusID = try container.decodeIfPresent(String.self, forKey: .sourceFocusID)
    sourceFocusKind = try container.decodeIfPresent(FocusKind.self, forKey: .sourceFocusKind)
    createdAt = try container.decode(Date.self, forKey: .createdAt)
  }

  private static func clampedConfidence(_ value: Double) -> Double {
    min(max(value, 0), 1)
  }
}

public extension StagedOperation {
  var isActive: Bool {
    state == .staged || state == .pendingConfirmation
  }
}

/// A single-field correction the user makes by clicking a staged row in the rail. Each case is one
/// edit; the rail commits one per interaction (type a new title, pick tags, pick a date, …).
public enum StagedOperationEdit: Equatable, Sendable {
  case title(String)
  case tags([String])            // full set of tag PATHS chosen from availableTags; empty clears
  case dueDate(Date?)            // nil clears
  case deferDate(Date?)          // nil clears
  case destination(id: String)   // a routing destination's real id
  case projectStatus(ProjectStatus)
}

public struct StagedOperationDetail: Equatable, Identifiable, Sendable {
  public var label: String
  public var value: String

  public var id: String {
    "\(label):\(value)"
  }

  public init(label: String, value: String) {
    self.label = label
    self.value = value
  }
}

public extension StagedOperation {
  var exactDetailRows: [StagedOperationDetail] {
    var rows: [StagedOperationDetail] = [
      .init(label: "Stage ref", value: ref),
      .init(label: "Target", value: targetDescription),
      .init(label: "Confidence", value: formattedConfidence)
    ]

    switch kind {
    case .captureInbox:
      rows.append(.init(label: "Inbox item", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Defer date", value: "none"))
      rows.append(.init(label: "Due date", value: "none"))
    case .archiveReference:
      rows.append(.init(label: "Obsidian action", value: "Archive inbox item as reference"))
      rows.append(.init(label: "Reference title", value: summary))
      rows.append(.init(label: "Current inbox title", value: targetName ?? "missing"))
      rows.append(.init(label: "OmniFocus action", value: "Drop original inbox capture after Obsidian write verifies"))
    case .createNextAction:
      rows.append(.init(label: "New action title", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Defer date", value: "none"))
      rows.append(.init(label: "Due date", value: formattedDate ?? "none"))
    case .createProject:
      rows.append(.init(label: "OmniFocus action", value: "Create new project at commit"))
      rows.append(.init(label: "New project name", value: summary))
      if targetKind == .task {
        rows.append(.init(label: "Inbox cleanup", value: "Drop original inbox capture after project creation verifies"))
      }
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Defer date", value: "none"))
      rows.append(.init(label: "Due date", value: "none"))
      rows.append(.init(label: "Commit timing", value: "not created until commit gate"))
    case .processInboxItem:
      rows.append(.init(label: "OmniFocus action", value: "Transform and route inbox item"))
      rows.append(.init(label: "Current inbox title", value: targetName ?? "missing"))
      rows.append(.init(label: "New action title", value: summary))
      rows.append(.init(label: "Destination", value: destinationDescription))
      rows.append(.init(label: "Target tags", value: existingTagsDescription))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: formattedDate.map { "due date \($0)" } ?? "none"))
    case .markTaskDone:
      rows.append(.init(label: "OmniFocus action", value: "Mark task complete"))
      rows.append(.init(label: "Task title", value: targetName ?? summary))
      rows.append(.init(label: "Target tags", value: existingTagsDescription))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "completion date at commit"))
    case .dropTask:
      rows.append(.init(label: "OmniFocus action", value: "Drop task"))
      rows.append(.init(label: "Task title", value: targetName ?? summary))
      rows.append(.init(label: "Target tags", value: existingTagsDescription))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "drop date at commit"))
    case .updateTaskTitle:
      rows.append(.init(label: "OmniFocus action", value: "Update task title"))
      rows.append(.init(label: "Current title", value: targetName ?? "missing"))
      rows.append(.init(label: "New title", value: summary))
      rows.append(.init(label: "Target tags", value: existingTagsDescription))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .updateProjectTitle:
      rows.append(.init(label: "OmniFocus action", value: "Update project title"))
      rows.append(.init(label: "Current title", value: targetName ?? "missing"))
      rows.append(.init(label: "New title", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .applyTags:
      rows.append(.init(label: "OmniFocus action", value: "Apply tags"))
      rows.append(.init(label: "Item title", value: targetName ?? summary))
      rows.append(.init(label: "Existing tags", value: existingTagsDescription))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .setProjectStatus:
      rows.append(.init(label: "Project status", value: status?.displayName ?? "missing"))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .markProjectReviewed:
      rows.append(.init(label: "Review date", value: "commit time"))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "last review only"))
    case .setDeferDate:
      rows.append(.init(label: "Defer date", value: formattedDate ?? "missing"))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Due date", value: "unchanged"))
    case .setDueDate:
      rows.append(.init(label: "Due date", value: formattedDate ?? "missing"))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Defer date", value: "unchanged"))
    case .addWaitingFor:
      rows.append(.init(label: "New action title", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Defer date", value: "none"))
      rows.append(.init(label: "Due date", value: "none"))
    case .resolveWaitingFor:
      rows.append(.init(label: "Resolution", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .addNote:
      rows.append(.init(label: "Note text", value: text ?? summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .moveToSomeday:
      rows.append(.init(label: "OmniFocus status", value: "Dropped at commit"))
      rows.append(.init(label: "Obsidian route", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .activateSomeday:
      rows.append(.init(label: "Activation", value: summary))
      rows.append(.init(label: "Tags applied", value: appliedTagsDescription))
      rows.append(.init(label: "Dates changed", value: "none"))
    case .confirmPending:
      rows.append(.init(label: "Confirms", value: targetRef ?? "pending staged change"))
    case .declinePending:
      rows.append(.init(label: "Declines", value: targetRef ?? "pending staged change"))
    case .retract:
      rows.append(.init(label: "Retracts", value: targetRef ?? "latest staged change"))
    }

    if needsConfirmation || state == .pendingConfirmation {
      rows.append(.init(label: "Confirmation", value: "required before staging commit"))
    }
    return rows
  }

  private var targetDescription: String {
    let kind = targetKind?.displayName ?? "Target"
    let name = targetName ?? targetRef ?? "none"
    guard let targetID, !targetID.isEmpty else {
      return "\(kind): \(name)"
    }
    return "\(kind): \(name) (\(targetID))"
  }

  private var destinationDescription: String {
    let kind = destinationKind?.displayName ?? "Destination"
    let name = destinationName ?? destinationRef ?? "missing"
    guard let destinationID, !destinationID.isEmpty else {
      return "\(kind): \(name)"
    }
    return "\(kind): \(name) (\(destinationID))"
  }

  private var existingTagsDescription: String {
    guard let targetTags, !targetTags.isEmpty else {
      return "none"
    }
    return targetTags.joined(separator: ", ")
  }

  private var appliedTagsDescription: String {
    guard let appliedTags, !appliedTags.isEmpty else {
      return "none"
    }
    return appliedTags.joined(separator: ", ")
  }

  private var formattedDate: String? {
    guard let date else { return nil }
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
  }

  private var formattedConfidence: String {
    String(format: "%.3f", confidence)
  }
}
