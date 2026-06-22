import Foundation

public enum ReferenceResolver {
  public static func makeFocusContext(for focus: FocusObject) -> LLMFocusContext {
    if focus.kind == .inboxItem, let task = focus.task {
      return LLMFocusContext(
        project: nil,
        tasks: [
          LLMTaskContext(
            ref: "T1",
            id: task.id,
            name: task.name,
            flagged: task.flagged,
            completed: task.completed,
            tags: task.tags,
            note: task.note,
            attachmentCount: task.attachmentCount,
            added: task.added,
            modified: task.modified,
            deferDate: task.deferDate,
            dueDate: task.dueDate,
            completionDate: task.completionDate,
            recurrenceRule: task.recurrenceRule,
            recurrenceTemplateDate: task.recurrenceTemplateDate,
            recurrenceInstanceDate: task.recurrenceInstanceDate
          )
        ],
        recentlyCompletedTasks: [],
        obsidianExcerpt: nil
      )
    }
    guard let project = focus.project else {
      return LLMFocusContext(project: nil, tasks: [], recentlyCompletedTasks: [], obsidianExcerpt: focus.obsidianExcerpt)
    }
    let tasks = project.tasks.prefix(6).enumerated().map { index, task in
      LLMTaskContext(
        ref: "T\(index + 1)",
        id: task.id,
        name: task.name,
        flagged: task.flagged,
        completed: task.completed,
        tags: task.tags,
        note: task.note,
        attachmentCount: task.attachmentCount,
        added: task.added,
        modified: task.modified,
        deferDate: task.deferDate,
        dueDate: task.dueDate,
        completionDate: task.completionDate,
        recurrenceRule: task.recurrenceRule,
        recurrenceTemplateDate: task.recurrenceTemplateDate,
        recurrenceInstanceDate: task.recurrenceInstanceDate
      )
    }
    let recentlyCompletedTasks = project.recentlyCompletedTasks.prefix(5).enumerated().map { index, task in
      LLMTaskContext(
        ref: "C\(index + 1)",
        id: task.id,
        name: task.name,
        flagged: task.flagged,
        completed: task.completed,
        tags: task.tags,
        note: task.note,
        attachmentCount: task.attachmentCount,
        added: task.added,
        modified: task.modified,
        deferDate: task.deferDate,
        dueDate: task.dueDate,
        completionDate: task.completionDate,
        recurrenceRule: task.recurrenceRule,
        recurrenceTemplateDate: task.recurrenceTemplateDate,
        recurrenceInstanceDate: task.recurrenceInstanceDate
      )
    }
    return LLMFocusContext(
      project: LLMProjectContext(
        ref: "P1",
        id: project.id,
        name: project.name,
        folder: project.folder,
        status: project.status,
        remaining: project.remainingTaskCount,
        stalled: project.stalled,
        lastReviewed: project.lastReviewed,
        nextReview: project.nextReview,
        added: project.added,
        modified: project.modified,
        deferDate: project.deferDate,
        dueDate: project.dueDate,
        recentlyCompletedTaskCount: project.recentlyCompletedTaskCount
      ),
      tasks: Array(tasks),
      recentlyCompletedTasks: Array(recentlyCompletedTasks),
      obsidianExcerpt: project.obsidianExcerpt
    )
  }

  public static func stagedContext(from operations: [StagedOperation]) -> [LLMStagedContext] {
    operations
      .filter { $0.state == .staged || $0.state == .pendingConfirmation }
      .map {
        LLMStagedContext(
          ref: $0.ref,
          op: $0.kind,
          title: $0.summary,
          state: $0.state,
          targetKind: $0.targetKind,
          targetID: $0.targetID,
          targetName: $0.targetName,
          sourceFocusID: $0.sourceFocusID,
          sourceFocusKind: $0.sourceFocusKind
        )
      }
  }

  public static func routingContext(from destinations: [RoutingDestinationSnapshot]) -> [LLMRoutingDestinationContext] {
    destinations.enumerated().map { index, destination in
      LLMRoutingDestinationContext(
        ref: "D\(index + 1)",
        id: destination.id,
        name: destination.name,
        kind: destination.kind,
        folder: destination.folder,
        tags: destination.tags
      )
    }
  }
}
