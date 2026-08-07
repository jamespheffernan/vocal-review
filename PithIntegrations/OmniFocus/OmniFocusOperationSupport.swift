import Foundation
import PithCore

public enum OmniFocusOperationSupport {
  public static let rawAdapterSupported: Set<OperationKind> = [
    .createNextAction,
    .createProject,
    .processInboxItem,
    .markTaskDone,
    .dropTask,
    .updateTaskTitle,
    .updateProjectTitle,
    .applyTags,
    .setProjectStatus,
    .markProjectReviewed,
    .setDeferDate,
    .setDueDate,
    .addWaitingFor
  ]

  public static let wrappedByReviewOperationApplier: Set<OperationKind> = [
    .archiveReference,
    .addNote,
    .moveToSomeday
  ]

  public static let internalOnly: Set<OperationKind> = [
    .confirmPending,
    .declinePending,
    .retract
  ]

  public static let unsupported: Set<OperationKind> = [
    .captureInbox,
    .resolveWaitingFor,
    .activateSomeday
  ]

  public static let allClassified: Set<OperationKind> =
    rawAdapterSupported
      .union(wrappedByReviewOperationApplier)
      .union(internalOnly)
      .union(unsupported)
}
