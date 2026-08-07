import Foundation
import PithCore

public protocol OmniFocusClient: Sendable {
  func loadActiveProjects() async throws -> [ProjectSnapshot]
  func loadRoutingDestinations() async throws -> [RoutingDestinationSnapshot]
  func loadRemainingInboxTasks() async throws -> [TaskSnapshot]
  func loadTags() async throws -> [OmniFocusTagSnapshot]
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation
}

public struct OmniFocusAutomationClient: OmniFocusClient, OperationApplier {
  private let runner: any OmniFocusScriptRunner

  public init(runner: any OmniFocusScriptRunner = AppleEventOmniRunner()) {
    self.runner = runner
  }

  public func loadActiveProjects() async throws -> [ProjectSnapshot] {
    let json = try await runner.evaluateJavaScript(Self.loadActiveProjectsScript)
    let payloads = try decode([ProjectPayload].self, from: json)
    let now = Date()
    return payloads.map(\.snapshot).filter { Self.isDueForReview($0, now: now) }
  }

  static func isDueForReview(_ project: ProjectSnapshot, now: Date = Date()) -> Bool {
    guard project.status == .active || project.status == .onHold else {
      return false
    }
    guard let nextReview = project.nextReview else {
      return true
    }
    return nextReview <= now
  }

  static func parseOmniFocusDate(_ value: String) -> Date? {
    OmniFocusDateParser.date(from: value)
  }

  public func loadRoutingDestinations() async throws -> [RoutingDestinationSnapshot] {
    let script = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const isRoutable = project => (
        project.status === Project.Status.Active ||
        project.status === Project.Status.OnHold
      );
      const isSingleActionList = project => (
        project.singletonActionHolder === true ||
        project.defaultSingletonActionHolder === true ||
        project.isSingletonActionHolder === true
      );
      const destinationDTO = project => ({
        id: project.id.primaryKey,
        name: project.name,
        kind: isSingleActionList(project) ? "singleActionList" : "project",
        folder: project.parentFolder ? project.parentFolder.name : null,
        tags: project.task ? project.task.tags.map(tagPath) : []
      });
      const destinations = flattenedProjects
        .filter(isRoutable)
        .map(destinationDTO)
        .sort((a, b) => {
          if (a.kind !== b.kind) {
            return a.kind === "project" ? -1 : 1;
          }
          return a.name.localeCompare(b.name);
        });
      return JSON.stringify(destinations);
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    return try decode([RoutingDestinationPayload].self, from: json).map(\.snapshot)
  }

  public func loadRemainingInboxTasks() async throws -> [TaskSnapshot] {
    let script = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const attachmentCount = task => {
        const keys = ["attachments", "fileAttachments"];
        for (const key of keys) {
          try {
            const value = task[key];
            if (!value) { continue; }
            if (typeof value.length === "number") { return value.length; }
            if (typeof value.count === "number") { return value.count; }
          } catch (_) {}
        }
        return 0;
      };
      const taskDTO = task => ({
        id: task.id.primaryKey,
        name: task.name,
        flagged: task.flagged || task.effectiveFlagged,
        completed: task.completed || task.taskStatus === Task.Status.Completed,
        tags: task.tags.map(tagPath),
        note: task.note || null,
        attachmentCount: attachmentCount(task),
        added: task.added ? task.added.toISOString() : null,
        modified: task.modified ? task.modified.toISOString() : null,
        deferDate: task.deferDate ? task.deferDate.toISOString() : null,
        dueDate: task.dueDate ? task.dueDate.toISOString() : null,
        completionDate: task.completionDate ? task.completionDate.toISOString() : null
      });
      const isUnassignedInboxTask = task => !task.assignedContainer && !task.containingProject;
      const tasks = inbox.filter(task => {
        const status = task.taskStatus;
        return status !== Task.Status.Completed
          && status !== Task.Status.Dropped
          && !task.completed
          && isUnassignedInboxTask(task);
      });
      return JSON.stringify(tasks.map(taskDTO));
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    return try decode([TaskPayload].self, from: json).map(\.snapshot)
  }

  public func loadTags() async throws -> [OmniFocusTagSnapshot] {
    let script = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const tagDTO = tag => ({
        id: tag.id.primaryKey,
        name: tag.name,
        path: tagPath(tag)
      });
      return JSON.stringify(flattenedTags.map(tagDTO));
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    return try decode([TagPayload].self, from: json).map(\.snapshot)
  }

  public func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    switch operation.kind {
    case .createProject:
      return try await createProject(operation)
    case .createNextAction:
      return try await createNextAction(operation)
    case .processInboxItem:
      return try await processInboxItem(operation)
    case .addWaitingFor:
      return try await createWaitingFor(operation)
    case .markTaskDone:
      return try await markTaskDone(operation)
    case .dropTask:
      return try await dropTask(operation)
    case .updateTaskTitle:
      return try await updateTaskTitle(operation)
    case .updateProjectTitle:
      return try await updateProjectTitle(operation)
    case .applyTags:
      return try await applyTags(operation)
    case .setProjectStatus:
      return try await setProjectStatus(operation)
    case .markProjectReviewed:
      return try await markProjectReviewed(operation)
    case .setDeferDate:
      return try await setDate(operation, keyPath: "deferDate")
    case .setDueDate:
      return try await setDate(operation, keyPath: "dueDate")
    case .archiveReference, .addNote, .moveToSomeday:
      throw OmniFocusAutomationError.unsupportedOperation(operation.kind)
    case .captureInbox, .resolveWaitingFor, .activateSomeday, .confirmPending, .declinePending, .retract:
      throw OmniFocusAutomationError.unsupportedOperation(operation.kind)
    }
  }

  public func applyLabBatch(_ operations: [StagedOperation]) async throws -> [OmniFocusLabBatchResult] {
    let payload = try Self.batchPayloadJSON(for: operations)
    let script = """
    (() => {
      const operations = JSON.parse(\(Self.jsString(payload)));
      const results = [];
      const idsByRef = new Map();
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const tagsByPath = new Map(flattenedTags.map(tag => [tagPath(tag), tag]));
      const resolveTargetID = op => op.targetID || idsByRef.get(op.targetRef) || null;
      const resolveTagRefs = paths => (paths || []).map(path => {
        const tag = tagsByPath.get(path);
        if (!tag) { throw new Error("Tag not found: " + path); }
        return tag;
      });
      const targetTask = id => {
        const project = Project.byIdentifier(id);
        return Task.byIdentifier(id) || (project ? project.task : null);
      };
      const writeTags = (task, paths) => {
        const tagRefs = resolveTagRefs(paths);
        if (tagRefs.length > 0) {
          task.addTags(tagRefs);
        }
      };
      const hasTags = (task, paths) => {
        const refreshedTagPaths = task ? task.tags.map(tagPath) : [];
        return (paths || []).every(path => refreshedTagPaths.includes(path));
      };
      for (const op of operations) {
        try {
          let id = resolveTargetID(op);
          let verified = false;
          if (op.kind === "createNextAction") {
            const projectID = resolveTargetID(op);
            const project = Project.byIdentifier(projectID);
            if (!project) { throw new Error("Project not found: " + projectID); }
            const task = new Task(op.summary, project);
            if (op.date) {
              task.dueDate = new Date(op.date);
            }
            writeTags(task, op.appliedTags);
            id = task.id.primaryKey;
            const refreshed = Task.byIdentifier(id);
            const dueDateMatches = !op.date || (
              refreshed && refreshed.dueDate && Math.abs(refreshed.dueDate.getTime() - new Date(op.date).getTime()) <= 60 * 1000
            );
            verified = refreshed !== null && hasTags(refreshed, op.appliedTags) && dueDateMatches;
          } else if (op.kind === "updateTaskTitle") {
            const task = Task.byIdentifier(id);
            if (!task) { throw new Error("Task not found: " + id); }
            task.name = op.summary;
            writeTags(task, op.appliedTags);
            const refreshed = Task.byIdentifier(id);
            verified = refreshed !== null && refreshed.name === op.summary && hasTags(refreshed, op.appliedTags);
          } else if (op.kind === "applyTags") {
            const task = targetTask(id);
            if (!task) { throw new Error("Target not found: " + id); }
            writeTags(task, op.appliedTags);
            verified = hasTags(targetTask(id), op.appliedTags);
          } else if (op.kind === "setDueDate" || op.kind === "setDeferDate") {
            const target = Project.byIdentifier(id) || Task.byIdentifier(id);
            if (!target) { throw new Error("Target not found: " + id); }
            const keyPath = op.kind === "setDueDate" ? "dueDate" : "deferDate";
            const requestedDate = new Date(op.date || op.createdAt);
            target.task ? target.task[keyPath] = requestedDate : target[keyPath] = requestedDate;
            const refreshed = Project.byIdentifier(id) || Task.byIdentifier(id);
            const writtenDate = refreshed ? (refreshed.task ? refreshed.task[keyPath] : refreshed[keyPath]) : null;
            verified = writtenDate !== null && Math.abs(writtenDate.getTime() - requestedDate.getTime()) <= 60 * 1000;
          } else if (op.kind === "markTaskDone") {
            const task = Task.byIdentifier(id);
            if (!task) { throw new Error("Task not found: " + id); }
            task.markComplete();
            const refreshed = Task.byIdentifier(id);
            verified = refreshed !== null && refreshed.completed === true;
          } else {
            throw new Error("Unsupported lab batch operation: " + op.kind);
          }
          if (op.ref && id) {
            idsByRef.set(op.ref, id);
          }
          results.push({ stagedRef: op.ref, sink: "OmniFocusLabBatch", externalID: id, verified });
        } catch (error) {
          results.push({
            stagedRef: op.ref,
            sink: "OmniFocusLabBatch",
            externalID: null,
            verified: false,
            error: String(error && error.message ? error.message : error)
          });
        }
      }
      return JSON.stringify(results);
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    return try decode([OmniFocusLabBatchResult].self, from: json)
  }

  private func createProject(_ operation: StagedOperation) async throws -> AppliedOperation {
    let title = operation.summary.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !title.isEmpty else {
      throw OmniFocusAutomationError.missingProjectTitle(operation.ref)
    }
    let tagPaths = operation.appliedTags ?? []
    let originalInboxTaskID = operation.targetKind == .task ? operation.targetID : nil
    let stageScript = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const originalInboxTaskID = \(Self.optionalJSString(originalInboxTaskID));
      const project = new Project(\(Self.jsString(title)));
      const tagsByPath = new Map(flattenedTags.map(tag => [tagPath(tag), tag]));
      const tagRefs = desiredTagPaths.map(path => {
        const tag = tagsByPath.get(path);
        if (!tag) { throw new Error("Tag not found: " + path); }
        return tag;
      });
      if (tagRefs.length > 0) {
        project.task.addTags(tagRefs);
      }
      const refreshed = Project.byIdentifier(project.id.primaryKey);
      const refreshedTagPaths = refreshed && refreshed.task ? refreshed.task.tags.map(tagPath) : [];
      if (originalInboxTaskID) {
        const originalTask = Task.byIdentifier(originalInboxTaskID);
        if (originalTask) {
          originalTask.active = false;
        }
      }
      const verified = refreshed !== null
        && refreshed.name === \(Self.jsString(title))
        && desiredTagPaths.every(path => refreshedTagPaths.includes(path));
      return JSON.stringify({ id: project.id.primaryKey, verified });
    })()
    """
    let stagedJSON = try await runner.evaluateJavaScript(stageScript)
    let stagedResult = try decode(WriteResult.self, from: stagedJSON)
    guard stagedResult.verified else {
      return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: stagedResult.id, verified: false)
    }
    guard let originalInboxTaskID else {
      return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: stagedResult.id, verified: true)
    }

    let compactScript = """
    tell application "OmniFocus"
      tell default document
        compact
      end tell
    end tell
    """
    _ = try await runner.executeAppleScript(compactScript)

    let verifyScript = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const project = Project.byIdentifier(\(Self.jsString(stagedResult.id)));
      const projectTagPaths = project && project.task ? project.task.tags.map(tagPath) : [];
      const originalTask = Task.byIdentifier(\(Self.jsString(originalInboxTaskID)));
      const inboxContainsUnassignedTask = inbox.some(candidate => {
        if (candidate.id.primaryKey !== \(Self.jsString(originalInboxTaskID))) { return false; }
        return !candidate.assignedContainer && !candidate.containingProject;
      });
      const originalConsumed = originalTask === null
        || originalTask.taskStatus === Task.Status.Dropped
        || originalTask.dropDate !== null
        || inboxContainsUnassignedTask === false;
      const verified = project !== null
        && project.name === \(Self.jsString(title))
        && desiredTagPaths.every(path => projectTagPaths.includes(path))
        && originalConsumed;
      return JSON.stringify({ id: \(Self.jsString(stagedResult.id)), verified });
    })()
    """
    let verifiedJSON = try await runner.evaluateJavaScript(verifyScript)
    let verifiedResult = try decode(WriteResult.self, from: verifiedJSON)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: verifiedResult.id, verified: verifiedResult.verified)
  }

  private func createNextAction(_ operation: StagedOperation) async throws -> AppliedOperation {
    try await createTask(operation, forcedTagPaths: [], requiresWaitingTag: false)
  }

  private func createWaitingFor(_ operation: StagedOperation) async throws -> AppliedOperation {
    try await createTask(operation, forcedTagPaths: [], requiresWaitingTag: true)
  }

  private func processInboxItem(_ operation: StagedOperation) async throws -> AppliedOperation {
    let taskID = try requireTargetID(operation)
    let destinationID = try requireDestinationID(operation)
    let title = operation.summary
    let tagPaths = operation.appliedTags ?? []
    let requestedDueDate = operation.date.map(ISO8601DateFormatter().string(from:))
    let stageScript = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const requestedDueDate = \(Self.optionalJSString(requestedDueDate));
      const task = Task.byIdentifier(\(Self.jsString(taskID)));
      if (!task) { throw new Error("Task not found: " + \(Self.jsString(taskID))); }
      const destination = Project.byIdentifier(\(Self.jsString(destinationID)));
      if (!destination) { throw new Error("Destination not found: " + \(Self.jsString(destinationID))); }
      task.name = \(Self.jsString(title));
      task.assignedContainer = destination;
      if (requestedDueDate) {
        task.dueDate = new Date(requestedDueDate);
      }
      const tagsByPath = new Map(flattenedTags.map(tag => [tagPath(tag), tag]));
      const tagRefs = desiredTagPaths.map(path => {
        const tag = tagsByPath.get(path);
        if (!tag) { throw new Error("Tag not found: " + path); }
        return tag;
      });
      if (tagRefs.length > 0) {
        task.addTags(tagRefs);
      }
      const refreshed = Task.byIdentifier(\(Self.jsString(taskID)));
      const refreshedTagPaths = refreshed ? refreshed.tags.map(tagPath) : [];
      const dueDateMatches = !requestedDueDate || (
        refreshed && refreshed.dueDate && Math.abs(refreshed.dueDate.getTime() - new Date(requestedDueDate).getTime()) <= 60 * 1000
      );
      const assignedContainerID = refreshed && refreshed.assignedContainer && refreshed.assignedContainer.id
        ? refreshed.assignedContainer.id.primaryKey
        : null;
      const containingProjectID = refreshed && refreshed.containingProject && refreshed.containingProject.id
        ? refreshed.containingProject.id.primaryKey
        : null;
      const verified = refreshed !== null
        && refreshed.name === \(Self.jsString(title))
        && (assignedContainerID === \(Self.jsString(destinationID)) || containingProjectID === \(Self.jsString(destinationID)))
        && desiredTagPaths.every(path => refreshedTagPaths.includes(path))
        && dueDateMatches;
      return JSON.stringify({ id: \(Self.jsString(taskID)), verified });
    })()
    """
    let stagedJSON = try await runner.evaluateJavaScript(stageScript)
    let stagedResult = try decode(WriteResult.self, from: stagedJSON)
    guard stagedResult.verified else {
      return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: stagedResult.id, verified: false)
    }

    let compactScript = """
    tell application "OmniFocus"
      tell default document
        compact
      end tell
    end tell
    """
    _ = try await runner.executeAppleScript(compactScript)

    let verifyScript = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const requestedDueDate = \(Self.optionalJSString(requestedDueDate));
      const task = Task.byIdentifier(\(Self.jsString(taskID)));
      const inboxContainsUnassignedTask = inbox.some(candidate => {
        if (candidate.id.primaryKey !== \(Self.jsString(taskID))) { return false; }
        return !candidate.assignedContainer && !candidate.containingProject;
      });
      const refreshedTagPaths = task ? task.tags.map(tagPath) : [];
      const dueDateMatches = !requestedDueDate || (
        task && task.dueDate && Math.abs(task.dueDate.getTime() - new Date(requestedDueDate).getTime()) <= 60 * 1000
      );
      const assignedContainerID = task && task.assignedContainer && task.assignedContainer.id
        ? task.assignedContainer.id.primaryKey
        : null;
      const containingProjectID = task && task.containingProject && task.containingProject.id
        ? task.containingProject.id.primaryKey
        : null;
      const verified = task !== null
        && task.name === \(Self.jsString(title))
        && inboxContainsUnassignedTask === false
        && (assignedContainerID === \(Self.jsString(destinationID)) || containingProjectID === \(Self.jsString(destinationID)))
        && desiredTagPaths.every(path => refreshedTagPaths.includes(path))
        && dueDateMatches;
      return JSON.stringify({ id: \(Self.jsString(taskID)), verified });
    })()
    """
    let verifiedJSON = try await runner.evaluateJavaScript(verifyScript)
    let verifiedResult = try decode(WriteResult.self, from: verifiedJSON)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: verifiedResult.id, verified: verifiedResult.verified)
  }

  private func createTask(
    _ operation: StagedOperation,
    forcedTagPaths: [String],
    requiresWaitingTag: Bool
  ) async throws -> AppliedOperation {
    let projectID = try requireTargetID(operation)
    let title = operation.summary
    let tagPaths = Self.deduplicated(forcedTagPaths + (operation.appliedTags ?? []))
    let requestedDueDate = operation.date.map(ISO8601DateFormatter().string(from:))
    let script = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const requestedDueDate = \(Self.optionalJSString(requestedDueDate));
      const requiresWaitingTag = \(requiresWaitingTag ? "true" : "false");
      const project = Project.byIdentifier(\(Self.jsString(projectID)));
      if (!project) { throw new Error("Project not found: " + \(Self.jsString(projectID))); }
      const task = new Task(\(Self.jsString(title)), project);
      if (requestedDueDate) {
        task.dueDate = new Date(requestedDueDate);
      }
      const tagsByPath = new Map(flattenedTags.map(tag => [tagPath(tag), tag]));
      if (requiresWaitingTag) {
        const normalize = value => value.trim().toLowerCase().replace(/[-_]+/g, " ");
        const aliases = ["Waiting", "Waiting on", "Waiting for", "Waiting-for"].map(normalize);
        const allowedWaitingSubtypeNames = ["Reply", "Contingency", "Delivery"].map(normalize);
        const isDescendantOf = (tag, ancestor) => {
          let cursor = tag.parent;
          while (cursor) {
            if (cursor === ancestor) { return true; }
            cursor = cursor.parent;
          }
          return false;
        };
        let waitingTag = flattenedTags.find(tag => {
          if (tag.parent) { return false; }
          const path = normalize(tagPath(tag));
          const name = normalize(tag.name);
          return aliases.includes(path) || aliases.includes(name);
        });
        if (!waitingTag) {
          const rootWaitingTags = flattenedTags.filter(tag => !tag.parent && normalize(tag.name).startsWith("waiting"));
          if (rootWaitingTags.length === 1) {
            waitingTag = rootWaitingTags[0];
          }
        }
        if (!waitingTag) { throw new Error("Waiting tag not found"); }
        const requestedWaitingPaths = Array.from(new Set(
          desiredTagPaths
            .map(path => tagsByPath.get(path))
            .filter(tag => tag && (
              tag === waitingTag ||
              (isDescendantOf(tag, waitingTag) && allowedWaitingSubtypeNames.includes(normalize(tag.name)))
            ))
            .map(tagPath)
        ));
        const replacementPaths = requestedWaitingPaths.length > 0 ? requestedWaitingPaths : [tagPath(waitingTag)];
        desiredTagPaths.splice(0, desiredTagPaths.length);
        replacementPaths.forEach(path => desiredTagPaths.push(path));
      }
      const tagRefs = desiredTagPaths.map(path => {
        const tag = tagsByPath.get(path);
        if (!tag) { throw new Error("Tag not found: " + path); }
        return tag;
      });
      if (tagRefs.length > 0) {
        task.addTags(tagRefs);
      }
      const refreshed = Task.byIdentifier(task.id.primaryKey);
      const refreshedTagPaths = refreshed ? refreshed.tags.map(tagPath) : [];
      const dueDateMatches = !requestedDueDate || (
        refreshed && refreshed.dueDate && Math.abs(refreshed.dueDate.getTime() - new Date(requestedDueDate).getTime()) <= 60 * 1000
      );
      const verified = refreshed !== null
        && desiredTagPaths.every(path => refreshedTagPaths.includes(path))
        && dueDateMatches;
      return JSON.stringify({ id: task.id.primaryKey, verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func markTaskDone(_ operation: StagedOperation) async throws -> AppliedOperation {
    let taskID = try requireTargetID(operation)
    let script = """
    (() => {
      const task = Task.byIdentifier(\(Self.jsString(taskID)));
      if (!task) { throw new Error("Task not found: " + \(Self.jsString(taskID))); }
      task.markComplete();
      const verified = Task.byIdentifier(\(Self.jsString(taskID))).completed === true;
      return JSON.stringify({ id: \(Self.jsString(taskID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func dropTask(_ operation: StagedOperation) async throws -> AppliedOperation {
    let taskID = try requireTargetID(operation)
    let script = """
    (() => {
      const task = Task.byIdentifier(\(Self.jsString(taskID)));
      if (!task) { throw new Error("Task not found: " + \(Self.jsString(taskID))); }
      task.active = false;
      const refreshed = Task.byIdentifier(\(Self.jsString(taskID)));
      const verified = refreshed !== null && (refreshed.taskStatus === Task.Status.Dropped || refreshed.dropDate !== null);
      return JSON.stringify({ id: \(Self.jsString(taskID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func updateTaskTitle(_ operation: StagedOperation) async throws -> AppliedOperation {
    let taskID = try requireTargetID(operation)
    let title = operation.summary
    let tagPaths = operation.appliedTags ?? []
    let script = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const task = Task.byIdentifier(\(Self.jsString(taskID)));
      if (!task) { throw new Error("Task not found: " + \(Self.jsString(taskID))); }
      task.name = \(Self.jsString(title));
      const tagsByPath = new Map(flattenedTags.map(tag => [tagPath(tag), tag]));
      const tagRefs = desiredTagPaths.map(path => {
        const tag = tagsByPath.get(path);
        if (!tag) { throw new Error("Tag not found: " + path); }
        return tag;
      });
      if (tagRefs.length > 0) {
        task.addTags(tagRefs);
      }
      const refreshed = Task.byIdentifier(\(Self.jsString(taskID)));
      const refreshedTagPaths = refreshed ? refreshed.tags.map(tagPath) : [];
      const verified = refreshed !== null
        && refreshed.name === \(Self.jsString(title))
        && desiredTagPaths.every(path => refreshedTagPaths.includes(path));
      return JSON.stringify({ id: \(Self.jsString(taskID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func updateProjectTitle(_ operation: StagedOperation) async throws -> AppliedOperation {
    let projectID = try requireTargetID(operation)
    let title = operation.summary
    let script = """
    (() => {
      const project = Project.byIdentifier(\(Self.jsString(projectID)));
      if (!project) { throw new Error("Project not found: " + \(Self.jsString(projectID))); }
      project.name = \(Self.jsString(title));
      if (project.task) {
        project.task.name = \(Self.jsString(title));
      }
      const refreshed = Project.byIdentifier(\(Self.jsString(projectID)));
      const verified = refreshed !== null
        && refreshed.name === \(Self.jsString(title))
        && (!refreshed.task || refreshed.task.name === \(Self.jsString(title)));
      return JSON.stringify({ id: \(Self.jsString(projectID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func applyTags(_ operation: StagedOperation) async throws -> AppliedOperation {
    let targetID = try requireTargetID(operation)
    let tagPaths = operation.appliedTags ?? []
    let script = """
    (() => {
      const tagPath = tag => {
        const names = [];
        let cursor = tag;
        while (cursor) {
          names.unshift(cursor.name);
          cursor = cursor.parent;
        }
        return names.join(" : ");
      };
      const desiredTagPaths = \(Self.jsStringArray(tagPaths));
      const project = Project.byIdentifier(\(Self.jsString(targetID)));
      const target = Task.byIdentifier(\(Self.jsString(targetID))) || (project ? project.task : null);
      if (!target) { throw new Error("Target not found: " + \(Self.jsString(targetID))); }
      const tagsByPath = new Map(flattenedTags.map(tag => [tagPath(tag), tag]));
      const tagRefs = desiredTagPaths.map(path => {
        const tag = tagsByPath.get(path);
        if (!tag) { throw new Error("Tag not found: " + path); }
        return tag;
      });
      if (tagRefs.length > 0) {
        target.addTags(tagRefs);
      }
      const refreshedProject = Project.byIdentifier(\(Self.jsString(targetID)));
      const refreshed = Task.byIdentifier(\(Self.jsString(targetID))) || (refreshedProject ? refreshedProject.task : null);
      const refreshedTagPaths = refreshed ? refreshed.tags.map(tagPath) : [];
      const verified = refreshed !== null && desiredTagPaths.every(path => refreshedTagPaths.includes(path));
      return JSON.stringify({ id: \(Self.jsString(targetID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func setProjectStatus(_ operation: StagedOperation, status overrideStatus: ProjectStatus? = nil) async throws -> AppliedOperation {
    let projectID = try requireTargetID(operation)
    let status = overrideStatus ?? operation.status ?? statusFromSummary(operation.summary)
    let statusExpression = Self.projectStatusExpression(status)
    let script = """
    (() => {
      const project = Project.byIdentifier(\(Self.jsString(projectID)));
      if (!project) { throw new Error("Project not found: " + \(Self.jsString(projectID))); }
      project.status = \(statusExpression);
      const verified = Project.byIdentifier(\(Self.jsString(projectID))).status === \(statusExpression);
      return JSON.stringify({ id: \(Self.jsString(projectID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func markProjectReviewed(_ operation: StagedOperation) async throws -> AppliedOperation {
    let projectID = try requireTargetID(operation)
    let script = """
    (() => {
      const project = Project.byIdentifier(\(Self.jsString(projectID)));
      if (!project) { throw new Error("Project not found: " + \(Self.jsString(projectID))); }
      const reviewDate = new Date();
      project.lastReviewDate = reviewDate;
      const refreshed = Project.byIdentifier(\(Self.jsString(projectID)));
      const verified = refreshed !== null
        && refreshed.lastReviewDate !== null
        && refreshed.nextReviewDate !== null
        && Math.abs(refreshed.lastReviewDate.getTime() - reviewDate.getTime()) <= 1000
        && refreshed.nextReviewDate.getTime() > refreshed.lastReviewDate.getTime();
      return JSON.stringify({ id: \(Self.jsString(projectID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func setDate(_ operation: StagedOperation, keyPath: String) async throws -> AppliedOperation {
    let targetID = try requireTargetID(operation)
    let date = operation.date ?? operation.createdAt
    let isoDate = ISO8601DateFormatter().string(from: date)
    let script = """
    (() => {
      const target = Project.byIdentifier(\(Self.jsString(targetID))) || Task.byIdentifier(\(Self.jsString(targetID)));
      if (!target) { throw new Error("Target not found: " + \(Self.jsString(targetID))); }
      const requestedDate = new Date(\(Self.jsString(isoDate)));
      target.task ? target.task.\(keyPath) = requestedDate : target.\(keyPath) = requestedDate;
      const refreshed = Project.byIdentifier(\(Self.jsString(targetID))) || Task.byIdentifier(\(Self.jsString(targetID)));
      const writtenDate = refreshed ? (refreshed.task ? refreshed.task.\(keyPath) : refreshed.\(keyPath)) : null;
      const verified = writtenDate !== null
        && Math.abs(writtenDate.getTime() - requestedDate.getTime()) <= 60 * 1000;
      return JSON.stringify({ id: \(Self.jsString(targetID)), verified });
    })()
    """
    let json = try await runner.evaluateJavaScript(script)
    let result = try decode(WriteResult.self, from: json)
    return AppliedOperation(stagedRef: operation.ref, sink: "OmniFocus", externalID: result.id, verified: result.verified)
  }

  private func requireTargetID(_ operation: StagedOperation) throws -> String {
    guard let targetID = operation.targetID, !targetID.isEmpty else {
      throw OmniFocusAutomationError.missingTargetID(operation.ref)
    }
    return targetID
  }

  private func requireDestinationID(_ operation: StagedOperation) throws -> String {
    guard let destinationID = operation.destinationID, !destinationID.isEmpty else {
      throw OmniFocusAutomationError.missingDestinationID(operation.ref)
    }
    return destinationID
  }

  private func decode<T: Decodable>(_ type: T.Type, from json: String) throws -> T {
    guard let data = json.data(using: .utf8) else {
      throw OmniFocusAutomationError.invalidJSON(json)
    }
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return try decoder.decode(T.self, from: data)
  }

  private static func batchPayloadJSON(for operations: [StagedOperation]) throws -> String {
    let formatter = ISO8601DateFormatter()
    let payloads = operations.map { operation in
      LabBatchOperationPayload(
        ref: operation.ref,
        kind: operation.kind.rawValue,
        targetRef: operation.targetRef,
        targetID: operation.targetID,
        appliedTags: operation.appliedTags,
        date: operation.date.map(formatter.string(from:)),
        status: operation.status?.rawValue,
        summary: operation.summary,
        createdAt: formatter.string(from: operation.createdAt)
      )
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try encoder.encode(payloads)
    return String(data: data, encoding: .utf8) ?? "[]"
  }

  private func statusFromSummary(_ summary: String) -> ProjectStatus {
    let normalized = summary.lowercased()
    if normalized.contains("drop") { return .dropped }
    if normalized.contains("done") || normalized.contains("complete") { return .done }
    if normalized.contains("hold") { return .onHold }
    return .active
  }

  private static func projectStatusExpression(_ status: ProjectStatus) -> String {
    switch status {
    case .active: "Project.Status.Active"
    case .onHold: "Project.Status.OnHold"
    case .dropped: "Project.Status.Dropped"
    case .done: "Project.Status.Done"
    }
  }

  private static func jsString(_ value: String) -> String {
    let data = try? JSONEncoder().encode(value)
    return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
  }

  private static func appleScriptString(_ value: String) -> String {
    value
      .replacingOccurrences(of: "\\", with: "\\\\")
      .replacingOccurrences(of: "\"", with: "\\\"")
  }

  private static func optionalJSString(_ value: String?) -> String {
    guard let value else { return "null" }
    return jsString(value)
  }

  private static func jsStringArray(_ values: [String]) -> String {
    let data = try? JSONEncoder().encode(values)
    return data.flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
  }

  private static func deduplicated(_ values: [String]) -> [String] {
    var seen: Set<String> = []
    var output: [String] = []
    for value in values where !seen.contains(value) {
      seen.insert(value)
      output.append(value)
    }
    return output
  }

  private static let loadActiveProjectsScript = """
  (() => {
    const now = new Date();
    const tagPath = tag => {
      const names = [];
      let cursor = tag;
      while (cursor) {
        names.unshift(cursor.name);
        cursor = cursor.parent;
      }
      return names.join(" : ");
    };
    const attachmentCount = task => {
      const keys = ["attachments", "fileAttachments"];
      for (const key of keys) {
        try {
          const value = task[key];
          if (!value) { continue; }
          if (typeof value.length === "number") { return value.length; }
          if (typeof value.count === "number") { return value.count; }
        } catch (_) {}
      }
      return 0;
    };
    const statusString = project => {
      if (project.status === Project.Status.Active) { return "active"; }
      if (project.status === Project.Status.OnHold) { return "onHold"; }
      if (project.status === Project.Status.Dropped) { return "dropped"; }
      if (project.status === Project.Status.Done) { return "done"; }
      return "active";
    };
    const recurrenceRule = task => {
      try {
        if (task.repetitionRule) { return String(task.repetitionRule); }
      } catch (_) {}
      return null;
    };
    const recurrenceInstanceDate = task => {
      const rule = recurrenceRule(task);
      if (!rule) { return null; }
      if (task.deferDate) { return task.deferDate.toISOString(); }
      if (task.dueDate) { return task.dueDate.toISOString(); }
      return null;
    };
    const taskDTO = task => ({
      id: task.id.primaryKey,
      name: task.name,
      flagged: task.flagged || task.effectiveFlagged,
      completed: task.completed || task.taskStatus === Task.Status.Completed,
      tags: task.tags.map(tagPath),
      note: task.note || null,
      attachmentCount: attachmentCount(task),
      added: task.added ? task.added.toISOString() : null,
      modified: task.modified ? task.modified.toISOString() : null,
      deferDate: task.deferDate ? task.deferDate.toISOString() : null,
      dueDate: task.dueDate ? task.dueDate.toISOString() : null,
      completionDate: task.completionDate ? task.completionDate.toISOString() : null,
      recurrenceRule: recurrenceRule(task),
      recurrenceTemplateDate: recurrenceRule(task) && task.added ? task.added.toISOString() : null,
      recurrenceInstanceDate: recurrenceInstanceDate(task)
    });
    const remainingTasks = project => project.flattenedTasks.filter(task => {
      const status = task.taskStatus;
      return status !== Task.Status.Completed && status !== Task.Status.Dropped && !task.completed;
    });
    const recentCompletedTasks = project => project.flattenedTasks
      .filter(task => task.completed && task.completionDate)
      .sort((a, b) => b.completionDate - a.completionDate)
      .slice(0, 5);
    const projects = flattenedProjects.filter(project => {
      const reviewIsDue = !project.nextReviewDate || project.nextReviewDate <= now;
      return (project.status === Project.Status.Active || project.status === Project.Status.OnHold) && reviewIsDue;
    }).map(project => {
      const tasks = remainingTasks(project);
      return {
        id: project.id.primaryKey,
        name: project.name,
        omnifocusNote: project.note || (project.task ? project.task.note : null),
        folder: project.parentFolder ? project.parentFolder.name : null,
        status: statusString(project),
        remainingTaskCount: tasks.length,
        lastReviewed: project.lastReviewDate ? project.lastReviewDate.toISOString() : null,
        nextReview: project.nextReviewDate ? project.nextReviewDate.toISOString() : null,
        added: project.task.added ? project.task.added.toISOString() : null,
        modified: project.task.modified ? project.task.modified.toISOString() : null,
        deferDate: project.task.deferDate ? project.task.deferDate.toISOString() : null,
        dueDate: project.task.dueDate ? project.task.dueDate.toISOString() : null,
        recentlyCompletedTaskCount: recentCompletedTasks(project).length,
        stalled: project.nextTask === null,
        tasks: tasks.map(taskDTO),
        recentlyCompletedTasks: recentCompletedTasks(project).map(taskDTO),
        obsidianExcerpt: null
      };
    });
    return JSON.stringify(projects);
  })()
  """
}

public struct OmniFocusLabBatchResult: Codable, Equatable, Sendable {
  public var stagedRef: String
  public var sink: String
  public var externalID: String?
  public var verified: Bool
  public var error: String?
}

private struct LabBatchOperationPayload: Encodable {
  var ref: String
  var kind: String
  var targetRef: String?
  var targetID: String?
  var appliedTags: [String]?
  var date: String?
  var status: String?
  var summary: String
  var createdAt: String
}

public enum OmniFocusAutomationError: Error {
  case missingTargetID(String)
  case missingDestinationID(String)
  case missingProjectTitle(String)
  case invalidJSON(String)
  case unsupportedOperation(OperationKind)
}

extension OmniFocusAutomationError: LocalizedError {
  public var errorDescription: String? {
    switch self {
    case .missingTargetID(let stagedRef):
      return "Staged change \(stagedRef) is missing an OmniFocus target. Retract it and restage the decision."
    case .missingDestinationID(let stagedRef):
      return "Staged change \(stagedRef) is missing an OmniFocus destination. Retract it and restage the decision."
    case .missingProjectTitle(let stagedRef):
      return "Staged change \(stagedRef) is missing a project name. Retract it and restage the decision."
    case .invalidJSON(let payload):
      return "OmniFocus returned data Pith could not read: \(payload)"
    case .unsupportedOperation(let operation):
      return "\(operation.displayName) is not supported by the OmniFocus adapter yet."
    }
  }
}

private struct TaskPayload: Decodable {
  var id: String
  var name: String
  var flagged: Bool
  var completed: Bool
  var tags: [String]
  var note: String?
  var attachmentCount: Int?
  var added: String?
  var modified: String?
  var deferDate: String?
  var dueDate: String?
  var completionDate: String?
  var recurrenceRule: String?
  var recurrenceTemplateDate: String?
  var recurrenceInstanceDate: String?

  var snapshot: TaskSnapshot {
    TaskSnapshot(
      id: id,
      name: name,
      flagged: flagged,
      completed: completed,
      tags: tags,
      note: note,
      attachmentCount: attachmentCount,
      added: added.flatMap(Self.date),
      modified: modified.flatMap(Self.date),
      deferDate: deferDate.flatMap(Self.date),
      dueDate: dueDate.flatMap(Self.date),
      completionDate: completionDate.flatMap(Self.date),
      recurrenceRule: recurrenceRule,
      recurrenceTemplateDate: recurrenceTemplateDate.flatMap(Self.date),
      recurrenceInstanceDate: recurrenceInstanceDate.flatMap(Self.date)
    )
  }

  private static func date(_ value: String) -> Date? {
    OmniFocusDateParser.date(from: value)
  }
}

private struct ProjectPayload: Decodable {
  var id: String
  var name: String
  var omnifocusNote: String?
  var folder: String?
  var status: ProjectStatus
  var remainingTaskCount: Int
  var lastReviewed: String?
  var nextReview: String?
  var added: String?
  var modified: String?
  var deferDate: String?
  var dueDate: String?
  var recentlyCompletedTaskCount: Int?
  var stalled: Bool
  var tasks: [TaskPayload]
  var recentlyCompletedTasks: [TaskPayload]?
  var obsidianExcerpt: String?

  var snapshot: ProjectSnapshot {
    ProjectSnapshot(
      id: id,
      name: name,
      folder: folder,
      status: status,
      remainingTaskCount: remainingTaskCount,
      lastReviewed: lastReviewed.flatMap { OmniFocusDateParser.date(from: $0) },
      nextReview: nextReview.flatMap { OmniFocusDateParser.date(from: $0) },
      added: added.flatMap { OmniFocusDateParser.date(from: $0) },
      modified: modified.flatMap { OmniFocusDateParser.date(from: $0) },
      deferDate: deferDate.flatMap { OmniFocusDateParser.date(from: $0) },
      dueDate: dueDate.flatMap { OmniFocusDateParser.date(from: $0) },
      recentlyCompletedTaskCount: recentlyCompletedTaskCount ?? 0,
      stalled: stalled,
      tasks: tasks.map(\.snapshot),
      recentlyCompletedTasks: recentlyCompletedTasks?.map(\.snapshot) ?? [],
      omnifocusNote: omnifocusNote,
      obsidianExcerpt: obsidianExcerpt
    )
  }
}

private enum OmniFocusDateParser {
  static func date(from value: String) -> Date? {
    let fractionalFormatter = ISO8601DateFormatter()
    fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = fractionalFormatter.date(from: value) {
      return date
    }
    return ISO8601DateFormatter().date(from: value)
  }
}

private struct TagPayload: Decodable {
  var id: String
  var name: String
  var path: String

  var snapshot: OmniFocusTagSnapshot {
    OmniFocusTagSnapshot(id: id, name: name, path: path)
  }
}

private struct RoutingDestinationPayload: Decodable {
  var id: String
  var name: String
  var kind: RoutingDestinationKind
  var folder: String?
  var tags: [String]?

  var snapshot: RoutingDestinationSnapshot {
    RoutingDestinationSnapshot(
      id: id,
      name: name,
      kind: kind,
      folder: folder,
      tags: tags ?? []
    )
  }
}

private struct WriteResult: Decodable {
  var id: String
  var verified: Bool
}
