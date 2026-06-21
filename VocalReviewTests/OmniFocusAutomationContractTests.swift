import XCTest
import VocalReviewCore
@testable import VocalReviewIntegrations

final class OmniFocusAutomationContractTests: XCTestCase {
  func testEveryOperationKindHasExplicitSupportClassification() {
    XCTAssertEqual(OmniFocusOperationSupport.allClassified, Set(OperationKind.allCases))
    XCTAssertTrue(OmniFocusOperationSupport.rawAdapterSupported.isDisjoint(with: OmniFocusOperationSupport.wrappedByReviewOperationApplier))
    XCTAssertTrue(OmniFocusOperationSupport.rawAdapterSupported.isDisjoint(with: OmniFocusOperationSupport.internalOnly))
    XCTAssertTrue(OmniFocusOperationSupport.rawAdapterSupported.isDisjoint(with: OmniFocusOperationSupport.unsupported))
    XCTAssertTrue(OmniFocusOperationSupport.wrappedByReviewOperationApplier.isDisjoint(with: OmniFocusOperationSupport.internalOnly))
    XCTAssertTrue(OmniFocusOperationSupport.wrappedByReviewOperationApplier.isDisjoint(with: OmniFocusOperationSupport.unsupported))
  }

  func testRawAdapterUnsupportedOperationsFailExplicitly() async throws {
    let rawUnsupported = OmniFocusOperationSupport.wrappedByReviewOperationApplier
      .union(OmniFocusOperationSupport.internalOnly)
      .union(OmniFocusOperationSupport.unsupported)

    for operationKind in rawUnsupported.sorted(by: { $0.rawValue < $1.rawValue }) {
      let client = OmniFocusAutomationClient(runner: ContractOmniScriptRunner(javaScriptResult: #"{"id":"unused","verified":true}"#))
      let operation = StagedOperation(
        ref: "S-\(operationKind.rawValue)",
        kind: operationKind,
        targetRef: "P1",
        targetID: "p1",
        targetName: "Contract project",
        targetKind: .project,
        summary: "Contract summary",
        needsConfirmation: false
      )

      do {
        _ = try await client.apply(operation)
        XCTFail("\(operationKind.rawValue) unexpectedly reached the raw OmniFocus adapter")
      } catch OmniFocusAutomationError.unsupportedOperation(let actualOperationKind) {
        XCTAssertEqual(actualOperationKind, operationKind)
      } catch {
        XCTFail("\(operationKind.rawValue) failed with the wrong error: \(error)")
      }
    }
  }

  func testCreateNextActionWritesTaskUnderProjectWithTagsAndVerifies() async throws {
    let runner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_created","verified":true}"#)
    let client = OmniFocusAutomationClient(runner: runner)

    let result = try await client.apply(
      StagedOperation(
        ref: "S1",
        kind: .createNextAction,
        targetRef: "P1",
        targetID: "p1",
        targetName: "Vocal Review installed-app trust repair",
        targetKind: .project,
        appliedTags: ["Computer"],
        summary: "Email the installed-app proof notes",
        needsConfirmation: false
      )
    )

    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)
    XCTAssertEqual(result.externalID, "t_created")
    XCTAssertTrue(result.verified)
    XCTAssertTrue(script.contains(#"const project = Project.byIdentifier("p1");"#))
    XCTAssertTrue(script.contains(#"const task = new Task("Email the installed-app proof notes", project);"#))
    XCTAssertTrue(script.contains(#"const desiredTagPaths = ["Computer"];"#))
    XCTAssertTrue(script.contains("task.addTags(tagRefs);"))
    XCTAssertTrue(script.contains("Task.byIdentifier(task.id.primaryKey)"))
    XCTAssertTrue(script.contains("desiredTagPaths.every(path => refreshedTagPaths.includes(path))"))
  }

  func testProcessInboxItemTransformsRoutesCompactsAndVerifiesInboxRemoval() async throws {
    let runner = ContractOmniScriptRunner(javaScriptResults: [
      #"{"id":"inbox_1","verified":true}"#,
      #"{"id":"inbox_1","verified":true}"#
    ])
    let client = OmniFocusAutomationClient(runner: runner)

    let result = try await client.apply(
      StagedOperation(
        ref: "S2",
        kind: .processInboxItem,
        targetRef: "T1",
        targetID: "inbox_1",
        targetName: "hotel receipt",
        targetKind: .task,
        destinationRef: "D1",
        destinationID: "p_travel",
        destinationName: "Travel admin",
        destinationKind: .project,
        appliedTags: ["Email"],
        summary: "Search Gmail for the hotel receipt",
        needsConfirmation: false
      )
    )

    let scripts = await runner.javaScripts()
    let stageScript = try XCTUnwrap(scripts.first)
    let verifyScript = try XCTUnwrap(scripts.last)
    let recordedAppleScript = await runner.lastAppleScript()
    let appleScript = try XCTUnwrap(recordedAppleScript)
    XCTAssertEqual(result.externalID, "inbox_1")
    XCTAssertTrue(result.verified)
    XCTAssertEqual(scripts.count, 2)
    XCTAssertTrue(stageScript.contains(#"task.name = "Search Gmail for the hotel receipt";"#))
    XCTAssertTrue(stageScript.contains("task.assignedContainer = destination;"))
    XCTAssertTrue(stageScript.contains(#"const desiredTagPaths = ["Email"];"#))
    XCTAssertTrue(appleScript.contains("compact"))
    XCTAssertTrue(verifyScript.contains("inboxContainsUnassignedTask === false"))
    XCTAssertTrue(verifyScript.contains(#"(assignedContainerID === "p_travel" || containingProjectID === "p_travel")"#))
  }

  func testCreateProjectWritesProjectTagsAndConsumesOriginalInboxTask() async throws {
    let runner = ContractOmniScriptRunner(javaScriptResults: [
      #"{"id":"p_created","verified":true}"#,
      #"{"id":"p_created","verified":true}"#
    ])
    let client = OmniFocusAutomationClient(runner: runner)

    let result = try await client.apply(
      StagedOperation(
        ref: "S3",
        kind: .createProject,
        targetRef: "T1",
        targetID: "inbox_1",
        targetName: "Plan client offsite",
        targetKind: .task,
        appliedTags: ["Deep Work"],
        summary: "Plan client offsite",
        needsConfirmation: false
      )
    )

    let scripts = await runner.javaScripts()
    let stageScript = try XCTUnwrap(scripts.first)
    let verifyScript = try XCTUnwrap(scripts.last)
    let recordedAppleScript = await runner.lastAppleScript()
    let appleScript = try XCTUnwrap(recordedAppleScript)
    XCTAssertEqual(result.externalID, "p_created")
    XCTAssertTrue(result.verified)
    XCTAssertEqual(scripts.count, 2)
    XCTAssertTrue(stageScript.contains(#"const project = new Project("Plan client offsite");"#))
    XCTAssertTrue(stageScript.contains("project.task.addTags(tagRefs);"))
    XCTAssertTrue(stageScript.contains(#"const originalInboxTaskID = "inbox_1";"#))
    XCTAssertTrue(stageScript.contains("originalTask.active = false;"))
    XCTAssertTrue(appleScript.contains("compact"))
    XCTAssertTrue(verifyScript.contains(#"const project = Project.byIdentifier("p_created");"#))
    XCTAssertTrue(verifyScript.contains("const originalConsumed = originalTask === null"))
    XCTAssertTrue(verifyScript.contains("inboxContainsUnassignedTask === false"))
  }

  func testTaskCompletionAndDropWriteDifferentOmniFocusStates() async throws {
    let completeRunner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_done","verified":true}"#)
    let completeClient = OmniFocusAutomationClient(runner: completeRunner)
    _ = try await completeClient.apply(taskOperation(.markTaskDone, targetID: "t_done", summary: "Call Manon"))

    let recordedCompleteScript = await completeRunner.lastJavaScript()
    let completeScript = try XCTUnwrap(recordedCompleteScript)
    XCTAssertTrue(completeScript.contains(#"const task = Task.byIdentifier("t_done");"#))
    XCTAssertTrue(completeScript.contains("task.markComplete();"))
    XCTAssertTrue(completeScript.contains(#"Task.byIdentifier("t_done").completed === true"#))

    let dropRunner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_drop","verified":true}"#)
    let dropClient = OmniFocusAutomationClient(runner: dropRunner)
    _ = try await dropClient.apply(taskOperation(.dropTask, targetID: "t_drop", summary: "Remove old task"))

    let recordedDropScript = await dropRunner.lastJavaScript()
    let dropScript = try XCTUnwrap(recordedDropScript)
    XCTAssertTrue(dropScript.contains(#"const task = Task.byIdentifier("t_drop");"#))
    XCTAssertTrue(dropScript.contains("task.active = false;"))
    XCTAssertTrue(dropScript.contains("refreshed.taskStatus === Task.Status.Dropped || refreshed.dropDate !== null"))
  }

  func testTaskAndProjectRenamesUpdateCanonicalTitlesAndVerify() async throws {
    let taskRunner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_rename","verified":true}"#)
    let taskClient = OmniFocusAutomationClient(runner: taskRunner)
    _ = try await taskClient.apply(
      taskOperation(
        .updateTaskTitle,
        targetID: "t_rename",
        appliedTags: ["Email"],
        summary: "Email Priya for attendee list"
      )
    )

    let recordedTaskScript = await taskRunner.lastJavaScript()
    let taskScript = try XCTUnwrap(recordedTaskScript)
    XCTAssertTrue(taskScript.contains(#"task.name = "Email Priya for attendee list";"#))
    XCTAssertTrue(taskScript.contains(#"const desiredTagPaths = ["Email"];"#))
    XCTAssertTrue(taskScript.contains(#"refreshed.name === "Email Priya for attendee list""#))

    let projectRunner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"p_rename","verified":true}"#)
    let projectClient = OmniFocusAutomationClient(runner: projectRunner)
    _ = try await projectClient.apply(
      projectOperation(
        .updateProjectTitle,
        targetID: "p_rename",
        summary: "Evaluate Matter as a Read Review Solution"
      )
    )

    let recordedProjectScript = await projectRunner.lastJavaScript()
    let projectScript = try XCTUnwrap(recordedProjectScript)
    XCTAssertTrue(projectScript.contains(#"project.name = "Evaluate Matter as a Read Review Solution";"#))
    XCTAssertTrue(projectScript.contains(#"project.task.name = "Evaluate Matter as a Read Review Solution";"#))
    XCTAssertTrue(projectScript.contains(#"refreshed.name === "Evaluate Matter as a Read Review Solution""#))
  }

  func testApplyTagsTargetsExistingTaskOrProjectAndNeverCreatesTags() async throws {
    let runner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_tag","verified":true}"#)
    let client = OmniFocusAutomationClient(runner: runner)

    _ = try await client.apply(
      taskOperation(
        .applyTags,
        targetID: "t_tag",
        appliedTags: ["Deep Work", "Agendas : Manon"],
        summary: "Apply tags"
      )
    )

    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)
    XCTAssertTrue(script.contains(#"const desiredTagPaths = ["Deep Work","Agendas : Manon"];"#))
    XCTAssertTrue(script.contains(#"const target = Task.byIdentifier("t_tag") || (project ? project.task : null);"#))
    XCTAssertTrue(script.contains("target.addTags(tagRefs);"))
    XCTAssertTrue(script.contains("desiredTagPaths.every(path => refreshedTagPaths.includes(path))"))
    XCTAssertFalse(script.contains("new Tag"))
  }

  func testProjectStatusSupportsEveryProjectStatusAndUsesOmniFocusConstants() async throws {
    let cases: [(ProjectStatus, String)] = [
      (.active, "Project.Status.Active"),
      (.onHold, "Project.Status.OnHold"),
      (.dropped, "Project.Status.Dropped"),
      (.done, "Project.Status.Done")
    ]

    for (status, expression) in cases {
      let runner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"p_status","verified":true}"#)
      let client = OmniFocusAutomationClient(runner: runner)
      _ = try await client.apply(
        projectOperation(
          .setProjectStatus,
          targetID: "p_status",
          status: status,
          summary: "Set \(status.rawValue)"
        )
      )

      let recordedScript = await runner.lastJavaScript()
      let script = try XCTUnwrap(recordedScript)
      XCTAssertTrue(script.contains("project.status = \(expression);"), status.rawValue)
      XCTAssertTrue(script.contains("Project.byIdentifier(\"p_status\").status === \(expression)"), status.rawValue)
    }
  }

  func testDateOperationsSetTaskOrProjectDatesAndVerifyRequestedValue() async throws {
    let date = Date(timeIntervalSince1970: 1_803_859_200)

    let deferRunner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_defer","verified":true}"#)
    let deferClient = OmniFocusAutomationClient(runner: deferRunner)
    _ = try await deferClient.apply(
      taskOperation(.setDeferDate, targetID: "t_defer", date: date, summary: "Set defer date")
    )

    let recordedDeferScript = await deferRunner.lastJavaScript()
    let deferScript = try XCTUnwrap(recordedDeferScript)
    XCTAssertTrue(deferScript.contains(#"const requestedDate = new Date("2027-03-01T00:00:00Z");"#))
    XCTAssertTrue(deferScript.contains("deferDate = requestedDate"))
    XCTAssertTrue(deferScript.contains("const writtenDate = refreshed ? (refreshed.task ? refreshed.task.deferDate : refreshed.deferDate) : null;"))
    XCTAssertTrue(deferScript.contains("Math.abs(writtenDate.getTime() - requestedDate.getTime()) <= 60 * 1000"))

    let dueRunner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"p_due","verified":true}"#)
    let dueClient = OmniFocusAutomationClient(runner: dueRunner)
    _ = try await dueClient.apply(
      projectOperation(.setDueDate, targetID: "p_due", date: date, summary: "Set due date")
    )

    let recordedDueScript = await dueRunner.lastJavaScript()
    let dueScript = try XCTUnwrap(recordedDueScript)
    XCTAssertTrue(dueScript.contains(#"const requestedDate = new Date("2027-03-01T00:00:00Z");"#))
    XCTAssertTrue(dueScript.contains("dueDate = requestedDate"))
    XCTAssertTrue(dueScript.contains("const writtenDate = refreshed ? (refreshed.task ? refreshed.task.dueDate : refreshed.dueDate) : null;"))
    XCTAssertTrue(dueScript.contains("Math.abs(writtenDate.getTime() - requestedDate.getTime()) <= 60 * 1000"))
  }

  func testMarkProjectReviewedUsesJavaScriptLastReviewDateAndVerifiesWrite() async throws {
    let runner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"p_review","verified":true}"#)
    let client = OmniFocusAutomationClient(runner: runner)

    let result = try await client.apply(
      projectOperation(.markProjectReviewed, targetID: "p_review", summary: "Mark reviewed")
    )

    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)
    XCTAssertEqual(result.externalID, "p_review")
    XCTAssertTrue(result.verified)
    XCTAssertTrue(script.contains(#"const project = Project.byIdentifier("p_review");"#))
    XCTAssertTrue(script.contains("project.lastReviewDate = reviewDate;"))
    XCTAssertTrue(script.contains("refreshed.nextReviewDate !== null"))
    XCTAssertTrue(script.contains("Math.abs(refreshed.lastReviewDate.getTime() - reviewDate.getTime()) <= 1000"))
    XCTAssertTrue(script.contains("refreshed.nextReviewDate.getTime() > refreshed.lastReviewDate.getTime()"))
  }

  func testAddWaitingForCreatesTaskAndConvergesToExistingWaitingTagOnly() async throws {
    let runner = ContractOmniScriptRunner(javaScriptResult: #"{"id":"t_waiting","verified":true}"#)
    let client = OmniFocusAutomationClient(runner: runner)

    _ = try await client.apply(
      projectOperation(
        .addWaitingFor,
        targetID: "p_waiting",
        appliedTags: ["Computer", "Waiting on : Reply"],
        summary: "Waiting for Manon to confirm the installed-app proof"
      )
    )

    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)
    XCTAssertTrue(script.contains(#"const task = new Task("Waiting for Manon to confirm the installed-app proof", project);"#))
    XCTAssertTrue(script.contains(#"const requiresWaitingTag = true;"#))
    XCTAssertTrue(script.contains(#"const aliases = ["Waiting", "Waiting on", "Waiting for", "Waiting-for"].map(normalize);"#))
    XCTAssertTrue(script.contains(#"const allowedWaitingSubtypeNames = ["Reply", "Contingency", "Delivery"].map(normalize);"#))
    XCTAssertTrue(script.contains("desiredTagPaths.splice(0, desiredTagPaths.length);"))
    XCTAssertFalse(script.contains("new Tag"))
  }

  func testLabBatchWriterUsesOneJavaScriptInvocationAndReturnsPerOperationResults() async throws {
    let runner = ContractOmniScriptRunner(
      javaScriptResult: #"[{"stagedRef":"S-create","sink":"OmniFocusLabBatch","externalID":"t_created","verified":true},{"stagedRef":"S-done","sink":"OmniFocusLabBatch","externalID":"t_created","verified":true}]"#
    )
    let client = OmniFocusAutomationClient(runner: runner)

    let results = try await client.applyLabBatch([
      StagedOperation(
        ref: "S-create",
        kind: .createNextAction,
        targetRef: "P1",
        targetID: "p1",
        targetName: "Contract project",
        targetKind: .project,
        appliedTags: ["Computer"],
        summary: "Batch-created task",
        needsConfirmation: false
      ),
      StagedOperation(
        ref: "S-done",
        kind: .markTaskDone,
        targetRef: "S-create",
        targetKind: .task,
        summary: "Complete batch-created task",
        needsConfirmation: false
      )
    ])

    let scripts = await runner.javaScripts()
    let script = try XCTUnwrap(scripts.first)
    XCTAssertEqual(scripts.count, 1)
    XCTAssertEqual(results.map(\.stagedRef), ["S-create", "S-done"])
    XCTAssertEqual(results.map(\.externalID), ["t_created", "t_created"])
    XCTAssertEqual(results.map(\.verified), [true, true])
    XCTAssertTrue(script.contains("const operations = JSON.parse"))
    XCTAssertTrue(script.contains(#"\"kind\":\"createNextAction\""#))
    XCTAssertTrue(script.contains("idsByRef.set(op.ref, id);"))
    XCTAssertTrue(script.contains("idsByRef.get(op.targetRef)"))
    XCTAssertTrue(script.contains(#"sink: "OmniFocusLabBatch""#))
  }

  private func taskOperation(
    _ kind: OperationKind,
    targetID: String,
    appliedTags: [String]? = nil,
    date: Date? = nil,
    summary: String
  ) -> StagedOperation {
    StagedOperation(
      ref: "S-\(kind.rawValue)",
      kind: kind,
      targetRef: "T1",
      targetID: targetID,
      targetName: "Contract task",
      targetKind: .task,
      appliedTags: appliedTags,
      date: date,
      summary: summary,
      needsConfirmation: false
    )
  }

  private func projectOperation(
    _ kind: OperationKind,
    targetID: String,
    appliedTags: [String]? = nil,
    date: Date? = nil,
    status: ProjectStatus? = nil,
    summary: String
  ) -> StagedOperation {
    StagedOperation(
      ref: "S-\(kind.rawValue)",
      kind: kind,
      targetRef: "P1",
      targetID: targetID,
      targetName: "Contract project",
      targetKind: .project,
      appliedTags: appliedTags,
      date: date,
      status: status,
      summary: summary,
      needsConfirmation: false
    )
  }
}

private actor ContractOmniScriptRunner: OmniFocusScriptRunner {
  private var javaScriptResults: [String]
  private var appleScriptResults: [String]
  private var javaScriptCalls: [String] = []
  private var appleScriptCalls: [String] = []

  init(javaScriptResult: String, appleScriptResults: [String] = []) {
    self.javaScriptResults = [javaScriptResult]
    self.appleScriptResults = appleScriptResults
  }

  init(javaScriptResults: [String], appleScriptResults: [String] = []) {
    self.javaScriptResults = javaScriptResults
    self.appleScriptResults = appleScriptResults
  }

  func evaluateJavaScript(_ source: String) async throws -> String {
    javaScriptCalls.append(source)
    if javaScriptResults.count > 1 {
      return javaScriptResults.removeFirst()
    }
    return javaScriptResults.first ?? ""
  }

  func executeAppleScript(_ source: String) async throws -> String {
    appleScriptCalls.append(source)
    if appleScriptResults.count > 1 {
      return appleScriptResults.removeFirst()
    }
    return appleScriptResults.first ?? ""
  }

  func lastJavaScript() -> String? {
    javaScriptCalls.last
  }

  func javaScripts() -> [String] {
    javaScriptCalls
  }

  func lastAppleScript() -> String? {
    appleScriptCalls.last
  }
}
