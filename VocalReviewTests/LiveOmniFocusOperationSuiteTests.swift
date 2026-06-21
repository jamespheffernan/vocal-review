import XCTest
import VocalReviewCore
@testable import VocalReviewIntegrations

final class LiveOmniFocusOperationSuiteTests: XCTestCase {
  private static let liveRunFlagURL = URL(fileURLWithPath: NSTemporaryDirectory())
    .appendingPathComponent("vocal-review-live-omni-tests.enabled")
  private let runner = AppleEventOmniRunner()
  private var client: OmniFocusAutomationClient!
  private var namespace: String!

  override func setUpWithError() throws {
    let liveEnvironmentEnabled = ProcessInfo.processInfo.environment["VOCAL_REVIEW_LIVE_OMNI_TESTS"] == "1"
    let liveFlagEnabled = FileManager.default.fileExists(atPath: Self.liveRunFlagURL.path)
    guard liveEnvironmentEnabled || liveFlagEnabled else {
      throw XCTSkip("Set VOCAL_REVIEW_LIVE_OMNI_TESTS=1 to run destructive-but-cleaned live OmniFocus tests.")
    }
    namespace = "[VocalReview Test \(UUID().uuidString.prefix(8))]"
    client = OmniFocusAutomationClient(runner: runner)
  }

  func testSupportedRawOmniFocusOperationsAgainstSacrificialNamespace() async throws {
    let namespace = try XCTUnwrap(namespace)
    try await cleanup(namespace: namespace)
    do {
      let seed = try await seedNamespace(namespace)
      try await exerciseCreateNextAction(seed)
      try await exerciseAddWaitingFor(seed)
      try await exerciseProcessInboxItem(seed)
      try await exerciseCreateProjectFromInbox(seed)
      try await exerciseTaskMutations(seed)
      try await exerciseProjectMutations(seed)
      let benchmark = try await runBenchmark(namespace: namespace, seed: seed)
      try writeBenchmark(benchmark)
      try await cleanup(namespace: namespace)
      let leftovers = try await leftovers(namespace: namespace)
      XCTAssertEqual(leftovers.projects, [], "Live OmniFocus cleanup left projects behind.")
      XCTAssertEqual(leftovers.tasks, [], "Live OmniFocus cleanup left tasks behind.")
      XCTAssertEqual(leftovers.tags, [], "Live OmniFocus cleanup left tags behind.")
    } catch {
      try? await cleanup(namespace: namespace)
      throw error
    }
  }

  private func exerciseCreateNextAction(_ seed: LiveSeed) async throws {
    let result = try await client.apply(
      StagedOperation(
        ref: "S-live-create-next",
        kind: .createNextAction,
        targetRef: "P1",
        targetID: seed.projectID,
        targetName: seed.projectName,
        targetKind: .project,
        appliedTags: [seed.tagName],
        summary: seed.createdNextActionName,
        needsConfirmation: false
      )
    )

    XCTAssertTrue(result.verified)
    let state = try await taskState(id: try XCTUnwrap(result.externalID))
    XCTAssertTrue(state.exists)
    XCTAssertEqual(state.name, seed.createdNextActionName)
    XCTAssertEqual(state.containingProjectID, seed.projectID)
    XCTAssertTrue(state.tags.contains(seed.tagName))
  }

  private func exerciseAddWaitingFor(_ seed: LiveSeed) async throws {
    let result = try await client.apply(
      StagedOperation(
        ref: "S-live-waiting",
        kind: .addWaitingFor,
        targetRef: "P1",
        targetID: seed.projectID,
        targetName: seed.projectName,
        targetKind: .project,
        summary: seed.waitingActionName,
        needsConfirmation: false
      )
    )

    XCTAssertTrue(result.verified)
    let state = try await taskState(id: try XCTUnwrap(result.externalID))
    XCTAssertTrue(state.exists)
    XCTAssertEqual(state.name, seed.waitingActionName)
    XCTAssertEqual(state.containingProjectID, seed.projectID)
    XCTAssertTrue(state.tags.contains { $0.lowercased().hasPrefix("waiting") })
  }

  private func exerciseProcessInboxItem(_ seed: LiveSeed) async throws {
    let result = try await client.apply(
      StagedOperation(
        ref: "S-live-process-inbox",
        kind: .processInboxItem,
        targetRef: "T-inbox",
        targetID: seed.inboxTaskID,
        targetName: seed.inboxTaskName,
        targetKind: .task,
        destinationRef: "D-project",
        destinationID: seed.projectID,
        destinationName: seed.projectName,
        destinationKind: .project,
        appliedTags: [seed.tagName],
        summary: seed.processedInboxTitle,
        needsConfirmation: false
      )
    )

    XCTAssertTrue(result.verified)
    let state = try await taskState(id: seed.inboxTaskID)
    XCTAssertTrue(state.exists)
    XCTAssertEqual(state.name, seed.processedInboxTitle)
    XCTAssertFalse(state.isInboxTask)
    XCTAssertEqual(state.containingProjectID, seed.projectID)
    XCTAssertTrue(state.tags.contains(seed.tagName))
  }

  private func exerciseCreateProjectFromInbox(_ seed: LiveSeed) async throws {
    let result = try await client.apply(
      StagedOperation(
        ref: "S-live-create-project",
        kind: .createProject,
        targetRef: "T-project-inbox",
        targetID: seed.projectInboxTaskID,
        targetName: seed.projectInboxTaskName,
        targetKind: .task,
        appliedTags: [seed.tagName],
        summary: seed.createdProjectName,
        needsConfirmation: false
      )
    )

    XCTAssertTrue(result.verified)
    let project = try await projectState(id: try XCTUnwrap(result.externalID))
    let originalInbox = try await taskState(id: seed.projectInboxTaskID)
    XCTAssertTrue(project.exists)
    XCTAssertEqual(project.name, seed.createdProjectName)
    XCTAssertTrue(project.tags.contains(seed.tagName))
    XCTAssertTrue(originalInbox.isDropped || !originalInbox.isInboxTask)
  }

  private func exerciseTaskMutations(_ seed: LiveSeed) async throws {
    let completion = try await client.apply(
      taskOperation(.markTaskDone, id: seed.completeTaskID, name: seed.completeTaskName, summary: seed.completeTaskName)
    )
    XCTAssertTrue(completion.verified)
    let completedTask = try await taskState(id: seed.completeTaskID)
    XCTAssertTrue(completedTask.completed)

    let drop = try await client.apply(
      taskOperation(.dropTask, id: seed.dropTaskID, name: seed.dropTaskName, summary: seed.dropTaskName)
    )
    XCTAssertTrue(drop.verified)
    let droppedTask = try await taskState(id: seed.dropTaskID)
    XCTAssertTrue(droppedTask.isDropped)

    let renamedTaskTitle = "\(seed.namespace) Renamed task"
    let rename = try await client.apply(
      taskOperation(.updateTaskTitle, id: seed.renameTaskID, name: seed.renameTaskName, appliedTags: [seed.tagName], summary: renamedTaskTitle)
    )
    XCTAssertTrue(rename.verified)
    let renamed = try await taskState(id: seed.renameTaskID)
    XCTAssertEqual(renamed.name, renamedTaskTitle)
    XCTAssertTrue(renamed.tags.contains(seed.tagName))

    let tag = try await client.apply(
      taskOperation(.applyTags, id: seed.tagTaskID, name: seed.tagTaskName, appliedTags: [seed.tagName], summary: "Apply live test tag")
    )
    XCTAssertTrue(tag.verified)
    let taggedTask = try await taskState(id: seed.tagTaskID)
    XCTAssertTrue(taggedTask.tags.contains(seed.tagName))

    let date = try XCTUnwrap(ISO8601DateFormatter().date(from: "2026-07-15T09:00:00Z"))
    let deferDate = try await client.apply(
      taskOperation(.setDeferDate, id: seed.dateTaskID, name: seed.dateTaskName, date: date, summary: "Set defer date")
    )
    XCTAssertTrue(deferDate.verified)
    let deferredTask = try await taskState(id: seed.dateTaskID)
    try assertDate(deferredTask.deferDate, matches: date)

    let dueDate = try await client.apply(
      taskOperation(.setDueDate, id: seed.dateTaskID, name: seed.dateTaskName, date: date, summary: "Set due date")
    )
    XCTAssertTrue(dueDate.verified)
    let dueTask = try await taskState(id: seed.dateTaskID)
    try assertDate(dueTask.dueDate, matches: date)
  }

  private func exerciseProjectMutations(_ seed: LiveSeed) async throws {
    let renamedProjectTitle = "\(seed.namespace) Renamed project"
    let rename = try await client.apply(
      projectOperation(.updateProjectTitle, id: seed.renameProjectID, name: seed.renameProjectName, summary: renamedProjectTitle)
    )
    XCTAssertTrue(rename.verified)
    let renamedProject = try await projectState(id: seed.renameProjectID)
    XCTAssertEqual(renamedProject.name, renamedProjectTitle)

    let tag = try await client.apply(
      projectOperation(.applyTags, id: seed.tagProjectID, name: seed.tagProjectName, appliedTags: [seed.tagName], summary: "Apply live test tag")
    )
    XCTAssertTrue(tag.verified)
    let taggedProject = try await projectState(id: seed.tagProjectID)
    XCTAssertTrue(taggedProject.tags.contains(seed.tagName))

    let statusCases: [(String, ProjectStatus, String)] = [
      (seed.activeStatusProjectID, .active, "active"),
      (seed.onHoldStatusProjectID, .onHold, "onHold"),
      (seed.droppedStatusProjectID, .dropped, "dropped"),
      (seed.doneStatusProjectID, .done, "done")
    ]
    for (projectID, status, expectedStatus) in statusCases {
      let result = try await client.apply(
        projectOperation(.setProjectStatus, id: projectID, name: seed.statusProjectName, status: status, summary: "Set \(status.rawValue)")
      )
      XCTAssertTrue(result.verified)
      let project = try await projectState(id: projectID)
      XCTAssertEqual(project.status, expectedStatus)
    }

    let date = try XCTUnwrap(ISO8601DateFormatter().date(from: "2026-08-20T09:00:00Z"))
    let deferDate = try await client.apply(
      projectOperation(.setDeferDate, id: seed.dateProjectID, name: seed.dateProjectName, date: date, summary: "Set defer date")
    )
    XCTAssertTrue(deferDate.verified)
    let deferredProject = try await projectState(id: seed.dateProjectID)
    try assertDate(deferredProject.deferDate, matches: date)

    let dueDate = try await client.apply(
      projectOperation(.setDueDate, id: seed.dateProjectID, name: seed.dateProjectName, date: date, summary: "Set due date")
    )
    XCTAssertTrue(dueDate.verified)
    let dueProject = try await projectState(id: seed.dateProjectID)
    try assertDate(dueProject.dueDate, matches: date)

    let reviewed = try await client.apply(
      projectOperation(.markProjectReviewed, id: seed.reviewedProjectID, name: seed.reviewedProjectName, summary: "Mark reviewed")
    )
    XCTAssertTrue(reviewed.verified)
    let reviewedProject = try await projectState(id: seed.reviewedProjectID)
    let lastReviewed = try XCTUnwrap(reviewedProject.lastReviewed.flatMap(Self.iso8601Date))
    let nextReview = try XCTUnwrap(reviewedProject.nextReview.flatMap(Self.iso8601Date))
    XCTAssertGreaterThan(nextReview, lastReviewed)
  }

  private func runBenchmark(namespace: String, seed: LiveSeed) async throws -> OmniFocusWriteBenchmark {
    var cases: [OmniFocusWriteBenchmark.CaseResult] = []
    cases.append(
      try await benchmarkCreateTasks(
        name: "oneWrite",
        namespace: namespace,
        projectID: seed.projectID,
        tagName: seed.tagName,
        count: 1
      )
    )
    cases.append(
      try await benchmarkCreateTasksBatch(
        name: "oneWriteBatch",
        namespace: namespace,
        projectID: seed.projectID,
        tagName: seed.tagName,
        count: 1
      )
    )
    cases.append(
      try await benchmarkCreateTasks(
        name: "tenWrites",
        namespace: namespace,
        projectID: seed.projectID,
        tagName: seed.tagName,
        count: 10
      )
    )
    cases.append(
      try await benchmarkCreateTasksBatch(
        name: "tenWritesBatch",
        namespace: namespace,
        projectID: seed.projectID,
        tagName: seed.tagName,
        count: 10
      )
    )
    cases.append(
      try await benchmarkCreateTasks(
        name: "oneHundredWrites",
        namespace: namespace,
        projectID: seed.projectID,
        tagName: seed.tagName,
        count: 100
      )
    )
    cases.append(
      try await benchmarkCreateTasksBatch(
        name: "oneHundredWritesBatch",
        namespace: namespace,
        projectID: seed.projectID,
        tagName: seed.tagName,
        count: 100
      )
    )
    cases.append(try await benchmarkMixedSequence(namespace: namespace, seed: seed))
    cases.append(try await benchmarkMixedBatch(namespace: namespace, seed: seed))

    return OmniFocusWriteBenchmark(
      schemaVersion: 1,
      generatedAt: ISO8601DateFormatter().string(from: Date()),
      namespace: namespace,
      adapter: "AppleEventOmniRunner.evaluateJavaScript",
      liveMode: true,
      outputPath: Self.benchmarkOutputURL().path,
      cases: cases,
      notes: [
        "Live benchmark is gated by scripts/run-omni-operation-suite.sh --live.",
        "Batch cases use the lab-only supported Omni Automation batch writer; sequential cases use the current per-operation Apple Event path.",
        "All benchmark objects share the sacrificial namespace and are removed by the live suite cleanup."
      ]
    )
  }

  private func benchmarkCreateTasks(
    name: String,
    namespace: String,
    projectID: String,
    tagName: String,
    count: Int
  ) async throws -> OmniFocusWriteBenchmark.CaseResult {
    let start = Date()
    var verified = 0
    for index in 0..<count {
      let result = try await client.apply(
        StagedOperation(
          ref: "S-live-benchmark-\(name)-\(index)",
          kind: .createNextAction,
          targetRef: "P-live-benchmark",
          targetID: projectID,
          targetName: "Benchmark project",
          targetKind: .project,
          appliedTags: [tagName],
          summary: "\(namespace) Benchmark \(name) \(index)",
          needsConfirmation: false
        )
      )
      if result.verified {
        verified += 1
      }
    }
    return OmniFocusWriteBenchmark.CaseResult(
      name: name,
      operationCount: count,
      verifiedCount: verified,
      durationSeconds: Date().timeIntervalSince(start),
      mode: "sequentialCurrentAdapter",
      trueBatch: false
    )
  }

  private func benchmarkCreateTasksBatch(
    name: String,
    namespace: String,
    projectID: String,
    tagName: String,
    count: Int
  ) async throws -> OmniFocusWriteBenchmark.CaseResult {
    let operations = (0..<count).map { index in
      StagedOperation(
        ref: "S-live-benchmark-\(name)-\(index)",
        kind: .createNextAction,
        targetRef: "P-live-benchmark",
        targetID: projectID,
        targetName: "Benchmark project",
        targetKind: .project,
        appliedTags: [tagName],
        summary: "\(namespace) Benchmark \(name) \(index)",
        needsConfirmation: false
      )
    }
    let start = Date()
    let results = try await client.applyLabBatch(operations)
    return OmniFocusWriteBenchmark.CaseResult(
      name: name,
      operationCount: count,
      verifiedCount: results.filter(\.verified).count,
      durationSeconds: Date().timeIntervalSince(start),
      mode: "labBatchOmniAutomation",
      trueBatch: true
    )
  }

  private func benchmarkMixedSequence(namespace: String, seed: LiveSeed) async throws -> OmniFocusWriteBenchmark.CaseResult {
    let start = Date()
    let taskName = "\(namespace) Benchmark mixed task"
    let create = try await client.apply(
      StagedOperation(
        ref: "S-live-benchmark-mixed-create",
        kind: .createNextAction,
        targetRef: "P-live-benchmark",
        targetID: seed.projectID,
        targetName: seed.projectName,
        targetKind: .project,
        appliedTags: [seed.tagName],
        summary: taskName,
        needsConfirmation: false
      )
    )
    let taskID = try XCTUnwrap(create.externalID)
    let dueDate = try XCTUnwrap(ISO8601DateFormatter().date(from: "2026-09-15T09:00:00Z"))
    let results = [
      create,
      try await client.apply(
        taskOperation(
          .updateTaskTitle,
          id: taskID,
          name: taskName,
          appliedTags: [seed.tagName],
          summary: "\(namespace) Benchmark mixed renamed task"
        )
      ),
      try await client.apply(
        taskOperation(.setDueDate, id: taskID, name: taskName, date: dueDate, summary: "Set benchmark due date")
      ),
      try await client.apply(
        taskOperation(.applyTags, id: taskID, name: taskName, appliedTags: [seed.tagName], summary: "Apply benchmark tag")
      ),
      try await client.apply(
        taskOperation(.markTaskDone, id: taskID, name: taskName, summary: "Complete benchmark task")
      )
    ]
    return OmniFocusWriteBenchmark.CaseResult(
      name: "mixedSequence",
      operationCount: results.count,
      verifiedCount: results.filter(\.verified).count,
      durationSeconds: Date().timeIntervalSince(start),
      mode: "sequentialCurrentAdapter",
      trueBatch: false
    )
  }

  private func benchmarkMixedBatch(namespace: String, seed: LiveSeed) async throws -> OmniFocusWriteBenchmark.CaseResult {
    let taskName = "\(namespace) Benchmark mixed batch task"
    let dueDate = try XCTUnwrap(ISO8601DateFormatter().date(from: "2026-09-15T09:00:00Z"))
    let operations = [
      StagedOperation(
        ref: "S-live-benchmark-mixed-batch-create",
        kind: .createNextAction,
        targetRef: "P-live-benchmark",
        targetID: seed.projectID,
        targetName: seed.projectName,
        targetKind: .project,
        appliedTags: [seed.tagName],
        summary: taskName,
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S-live-benchmark-mixed-batch-rename",
        kind: .updateTaskTitle,
        targetRef: "S-live-benchmark-mixed-batch-create",
        targetKind: .task,
        appliedTags: [seed.tagName],
        summary: "\(namespace) Benchmark mixed batch renamed task",
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S-live-benchmark-mixed-batch-due",
        kind: .setDueDate,
        targetRef: "S-live-benchmark-mixed-batch-create",
        targetKind: .task,
        date: dueDate,
        summary: "Set benchmark batch due date",
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S-live-benchmark-mixed-batch-tag",
        kind: .applyTags,
        targetRef: "S-live-benchmark-mixed-batch-create",
        targetKind: .task,
        appliedTags: [seed.tagName],
        summary: "Apply benchmark batch tag",
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S-live-benchmark-mixed-batch-done",
        kind: .markTaskDone,
        targetRef: "S-live-benchmark-mixed-batch-create",
        targetKind: .task,
        summary: "Complete benchmark batch task",
        needsConfirmation: false
      )
    ]
    let start = Date()
    let results = try await client.applyLabBatch(operations)
    return OmniFocusWriteBenchmark.CaseResult(
      name: "mixedBatch",
      operationCount: results.count,
      verifiedCount: results.filter(\.verified).count,
      durationSeconds: Date().timeIntervalSince(start),
      mode: "labBatchOmniAutomation",
      trueBatch: true
    )
  }

  private func taskOperation(
    _ kind: OperationKind,
    id: String,
    name: String,
    appliedTags: [String]? = nil,
    date: Date? = nil,
    summary: String
  ) -> StagedOperation {
    StagedOperation(
      ref: "S-live-\(kind.rawValue)",
      kind: kind,
      targetRef: "T-live",
      targetID: id,
      targetName: name,
      targetKind: .task,
      appliedTags: appliedTags,
      date: date,
      summary: summary,
      needsConfirmation: false
    )
  }

  private func projectOperation(
    _ kind: OperationKind,
    id: String,
    name: String,
    appliedTags: [String]? = nil,
    date: Date? = nil,
    status: ProjectStatus? = nil,
    summary: String
  ) -> StagedOperation {
    StagedOperation(
      ref: "S-live-\(kind.rawValue)",
      kind: kind,
      targetRef: "P-live",
      targetID: id,
      targetName: name,
      targetKind: .project,
      appliedTags: appliedTags,
      date: date,
      status: status,
      summary: summary,
      needsConfirmation: false
    )
  }

  private func seedNamespace(_ namespace: String) async throws -> LiveSeed {
    try await decode(
      LiveSeed.self,
      from: runner.evaluateJavaScript(
        """
        (() => {
          const namespace = \(jsString(namespace));
          const tagName = namespace + " Tag";
          const tag = new Tag(tagName);
          const waitingAliases = ["Waiting", "Waiting on", "Waiting for", "Waiting-for"];
          const normalize = value => value.trim().toLowerCase().replace(/[-_]+/g, " ");
          let waitingTagCreated = false;
          const existingWaiting = flattenedTags.find(tag => !tag.parent && waitingAliases.map(normalize).includes(normalize(tag.name)));
          if (!existingWaiting) {
            new Tag("Waiting " + namespace);
            waitingTagCreated = true;
          }
          const makeProject = suffix => new Project(namespace + " " + suffix);
          const makeTask = (suffix, project) => new Task(namespace + " " + suffix, project);
          const project = makeProject("Primary project");
          const completeTask = makeTask("Complete task", project);
          const dropTask = makeTask("Drop task", project);
          const renameTask = makeTask("Rename task", project);
          const tagTask = makeTask("Tag task", project);
          const dateTask = makeTask("Date task", project);
          const renameProject = makeProject("Rename project");
          const tagProject = makeProject("Tag project");
          const dateProject = makeProject("Date project");
          const reviewedProject = makeProject("Reviewed project");
          const activeStatusProject = makeProject("Status active project");
          const onHoldStatusProject = makeProject("Status on hold project");
          const droppedStatusProject = makeProject("Status dropped project");
          const doneStatusProject = makeProject("Status done project");
          const inboxTask = new Task(namespace + " Inbox receipt");
          const projectInboxTask = new Task(namespace + " Inbox project outcome");
          return JSON.stringify({
            namespace,
            tagName,
            waitingTagCreated,
            projectID: project.id.primaryKey,
            projectName: project.name,
            completeTaskID: completeTask.id.primaryKey,
            completeTaskName: completeTask.name,
            dropTaskID: dropTask.id.primaryKey,
            dropTaskName: dropTask.name,
            renameTaskID: renameTask.id.primaryKey,
            renameTaskName: renameTask.name,
            tagTaskID: tagTask.id.primaryKey,
            tagTaskName: tagTask.name,
            dateTaskID: dateTask.id.primaryKey,
            dateTaskName: dateTask.name,
            renameProjectID: renameProject.id.primaryKey,
            renameProjectName: renameProject.name,
            tagProjectID: tagProject.id.primaryKey,
            tagProjectName: tagProject.name,
            dateProjectID: dateProject.id.primaryKey,
            dateProjectName: dateProject.name,
            reviewedProjectID: reviewedProject.id.primaryKey,
            reviewedProjectName: reviewedProject.name,
            activeStatusProjectID: activeStatusProject.id.primaryKey,
            onHoldStatusProjectID: onHoldStatusProject.id.primaryKey,
            droppedStatusProjectID: droppedStatusProject.id.primaryKey,
            doneStatusProjectID: doneStatusProject.id.primaryKey,
            statusProjectName: namespace + " Status project",
            inboxTaskID: inboxTask.id.primaryKey,
            inboxTaskName: inboxTask.name,
            projectInboxTaskID: projectInboxTask.id.primaryKey,
            projectInboxTaskName: projectInboxTask.name,
            createdNextActionName: namespace + " Created next action",
            waitingActionName: namespace + " Waiting for Manon",
            processedInboxTitle: namespace + " Search Gmail for the hotel receipt",
            createdProjectName: namespace + " Created project"
          });
        })()
        """
      )
    )
  }

  private func taskState(id: String) async throws -> LiveTaskState {
    try await decode(
      LiveTaskState.self,
      from: runner.evaluateJavaScript(
        """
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
          const id = \(jsString(id));
          const task = Task.byIdentifier(id);
          const inboxContainsUnassignedTask = inbox.some(candidate => {
            if (candidate.id.primaryKey !== id) { return false; }
            return !candidate.assignedContainer && !candidate.containingProject;
          });
          const status = task ? task.taskStatus : null;
          return JSON.stringify({
            exists: task !== null,
            name: task ? task.name : null,
            completed: task ? (task.completed || task.taskStatus === Task.Status.Completed) : false,
            isDropped: task ? (task.taskStatus === Task.Status.Dropped || task.dropDate !== null) : false,
            isInboxTask: inboxContainsUnassignedTask,
            tags: task ? task.tags.map(tagPath) : [],
            assignedContainerID: task && task.assignedContainer && task.assignedContainer.id ? task.assignedContainer.id.primaryKey : null,
            containingProjectID: task && task.containingProject && task.containingProject.id ? task.containingProject.id.primaryKey : null,
            deferDate: task && task.deferDate ? task.deferDate.toISOString() : null,
            dueDate: task && task.dueDate ? task.dueDate.toISOString() : null,
            status: status === Task.Status.Completed ? "completed" : (status === Task.Status.Dropped ? "dropped" : "active")
          });
        })()
        """
      )
    )
  }

  private func projectState(id: String) async throws -> LiveProjectState {
    try await decode(
      LiveProjectState.self,
      from: runner.evaluateJavaScript(
        """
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
          const statusString = project => {
            if (project.status === Project.Status.Active) { return "active"; }
            if (project.status === Project.Status.OnHold) { return "onHold"; }
            if (project.status === Project.Status.Dropped) { return "dropped"; }
            if (project.status === Project.Status.Done) { return "done"; }
            return "unknown";
          };
          const project = Project.byIdentifier(\(jsString(id)));
          return JSON.stringify({
            exists: project !== null,
            name: project ? project.name : null,
            status: project ? statusString(project) : null,
            tags: project && project.task ? project.task.tags.map(tagPath) : [],
            deferDate: project && project.task && project.task.deferDate ? project.task.deferDate.toISOString() : null,
            dueDate: project && project.task && project.task.dueDate ? project.task.dueDate.toISOString() : null,
            lastReviewed: project && project.lastReviewDate ? project.lastReviewDate.toISOString() : null,
            nextReview: project && project.nextReviewDate ? project.nextReviewDate.toISOString() : null
          });
        })()
        """
      )
    )
  }

  private func leftovers(namespace: String) async throws -> LiveLeftovers {
    try await decode(
      LiveLeftovers.self,
      from: runner.evaluateJavaScript(
        """
        (() => {
          const namespace = \(jsString(namespace));
          const byName = item => item.name && item.name.includes(namespace);
          return JSON.stringify({
            projects: flattenedProjects.filter(byName).map(project => project.name),
            tasks: flattenedTasks.filter(byName).map(task => task.name),
            tags: flattenedTags.filter(byName).map(tag => tag.name)
          });
        })()
        """
      )
    )
  }

  private func cleanup(namespace: String) async throws {
    _ = try await runner.executeAppleScript(
      """
      tell application "OmniFocus"
        tell default document
          try
            delete (flattened tasks whose name contains "\(appleScriptString(namespace))")
          end try
          try
            delete (flattened projects whose name contains "\(appleScriptString(namespace))")
          end try
          try
            delete (flattened tasks whose name contains "\(appleScriptString(namespace))")
          end try
          try
            delete (flattened tags whose name contains "\(appleScriptString(namespace))")
          end try
          try
            compact
          end try
        end tell
      end tell
      """
    )
  }

  private func decode<T: Decodable>(_ type: T.Type, from json: String) throws -> T {
    let data = try XCTUnwrap(json.data(using: .utf8), "OmniFocus returned non-UTF8 JSON.")
    return try JSONDecoder().decode(type, from: data)
  }

  private func writeBenchmark(_ benchmark: OmniFocusWriteBenchmark) throws {
    let url = Self.benchmarkOutputURL()
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    try encoder.encode(benchmark).write(to: url, options: .atomic)
  }

  private static func benchmarkOutputURL() -> URL {
    if let path = ProcessInfo.processInfo.environment["VOCAL_REVIEW_OMNI_BENCHMARK_PATH"], !path.isEmpty {
      return URL(fileURLWithPath: path)
    }
    return URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("docs/review-artifacts/omnifocus-write-benchmark.json")
  }

  private func assertDate(_ actual: String?, matches expected: Date) throws {
    let actualDate = try XCTUnwrap(actual.flatMap(Self.iso8601Date))
    XCTAssertLessThanOrEqual(abs(actualDate.timeIntervalSince(expected)), 60)
  }

  private static func iso8601Date(from value: String) -> Date? {
    let fractionalFormatter = ISO8601DateFormatter()
    fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = fractionalFormatter.date(from: value) {
      return date
    }
    return ISO8601DateFormatter().date(from: value)
  }

  private func jsString(_ value: String) -> String {
    let data = try? JSONEncoder().encode(value)
    return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
  }

  private func appleScriptString(_ value: String) -> String {
    value
      .replacingOccurrences(of: "\\", with: "\\\\")
      .replacingOccurrences(of: "\"", with: "\\\"")
  }
}

private struct LiveSeed: Decodable {
  var namespace: String
  var tagName: String
  var waitingTagCreated: Bool
  var projectID: String
  var projectName: String
  var completeTaskID: String
  var completeTaskName: String
  var dropTaskID: String
  var dropTaskName: String
  var renameTaskID: String
  var renameTaskName: String
  var tagTaskID: String
  var tagTaskName: String
  var dateTaskID: String
  var dateTaskName: String
  var renameProjectID: String
  var renameProjectName: String
  var tagProjectID: String
  var tagProjectName: String
  var dateProjectID: String
  var dateProjectName: String
  var reviewedProjectID: String
  var reviewedProjectName: String
  var activeStatusProjectID: String
  var onHoldStatusProjectID: String
  var droppedStatusProjectID: String
  var doneStatusProjectID: String
  var statusProjectName: String
  var inboxTaskID: String
  var inboxTaskName: String
  var projectInboxTaskID: String
  var projectInboxTaskName: String
  var createdNextActionName: String
  var waitingActionName: String
  var processedInboxTitle: String
  var createdProjectName: String
}

private struct LiveTaskState: Decodable {
  var exists: Bool
  var name: String?
  var completed: Bool
  var isDropped: Bool
  var isInboxTask: Bool
  var tags: [String]
  var assignedContainerID: String?
  var containingProjectID: String?
  var deferDate: String?
  var dueDate: String?
  var status: String
}

private struct LiveProjectState: Decodable {
  var exists: Bool
  var name: String?
  var status: String?
  var tags: [String]
  var deferDate: String?
  var dueDate: String?
  var lastReviewed: String?
  var nextReview: String?
}

private struct LiveLeftovers: Decodable {
  var projects: [String]
  var tasks: [String]
  var tags: [String]
}

private struct OmniFocusWriteBenchmark: Encodable {
  var schemaVersion: Int
  var generatedAt: String
  var namespace: String
  var adapter: String
  var liveMode: Bool
  var outputPath: String
  var cases: [CaseResult]
  var notes: [String]

  struct CaseResult: Encodable {
    var name: String
    var operationCount: Int
    var verifiedCount: Int
    var durationSeconds: TimeInterval
    var mode: String
    var trueBatch: Bool
  }
}
