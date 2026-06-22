import Foundation

public enum OperationKind: String, Codable, CaseIterable, Sendable {
  case captureInbox
  case archiveReference
  case createNextAction
  case createProject
  case processInboxItem
  case markTaskDone
  case dropTask
  case updateTaskTitle
  case updateProjectTitle
  case applyTags
  case setProjectStatus
  case markProjectReviewed
  case setDeferDate
  case setDueDate
  case addWaitingFor
  case resolveWaitingFor
  case addNote
  case moveToSomeday
  case activateSomeday
  case confirmPending
  case declinePending
  case retract

  public var displayName: String {
    switch self {
    case .captureInbox: "Capture inbox"
    case .archiveReference: "Archive reference"
    case .createNextAction: "Create next action"
    case .createProject: "Create project"
    case .processInboxItem: "Process inbox item"
    case .markTaskDone: "Mark task done"
    case .dropTask: "Drop task"
    case .updateTaskTitle: "Update task title"
    case .updateProjectTitle: "Update project title"
    case .applyTags: "Apply tags"
    case .setProjectStatus: "Set project status"
    case .markProjectReviewed: "Mark project reviewed"
    case .setDeferDate: "Set defer date"
    case .setDueDate: "Set due date"
    case .addWaitingFor: "Create action"
    case .resolveWaitingFor: "Resolve waiting-for"
    case .addNote: "Add project note"
    case .moveToSomeday: "Move to Someday/Maybe"
    case .activateSomeday: "Activate Someday/Maybe"
    case .confirmPending: "Confirm pending change"
    case .declinePending: "Decline pending change"
    case .retract: "Retract"
    }
  }
}
