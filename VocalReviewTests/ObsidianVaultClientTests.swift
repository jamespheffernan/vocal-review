import XCTest
import VocalReviewCore
@testable import VocalReviewIntegrations

final class OmniFocusAutomationClientTests: XCTestCase {
  func testCreateProjectWritesProjectWithTagsAndVerifies() async throws {
    let runner = RecordingOmniScriptRunner(
      javaScriptResults: [
        #"{"id":"p_created","verified":true}"#,
        #"{"id":"p_created","verified":true}"#
      ]
    )
    let client = OmniFocusAutomationClient(runner: runner)
    let operation = StagedOperation(
      ref: "S1",
      kind: .createProject,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan client offsite",
      targetKind: .task,
      appliedTags: ["Deep Work"],
      summary: "Plan client offsite",
      needsConfirmation: false
    )

    let result = try await client.apply(operation)
    let scripts = await runner.javaScripts()
    let stageScript = try XCTUnwrap(scripts.first)
    let verifyScript = try XCTUnwrap(scripts.last)
    let recordedAppleScript = await runner.lastAppleScript()
    let appleScript = try XCTUnwrap(recordedAppleScript)

    XCTAssertEqual(result.stagedRef, "S1")
    XCTAssertEqual(result.sink, "OmniFocus")
    XCTAssertEqual(result.externalID, "p_created")
    XCTAssertTrue(result.verified)
    XCTAssertEqual(scripts.count, 2)
    XCTAssertTrue(stageScript.contains(#"new Project("Plan client offsite")"#))
    XCTAssertTrue(stageScript.contains(#"const desiredTagPaths = ["Deep Work"];"#))
    XCTAssertTrue(stageScript.contains(#"const originalInboxTaskID = "inbox_1";"#))
    XCTAssertTrue(stageScript.contains("project.task.addTags(tagRefs);"))
    XCTAssertTrue(stageScript.contains("originalTask.active = false;"))
    XCTAssertTrue(stageScript.contains("Project.byIdentifier(project.id.primaryKey)"))
    XCTAssertTrue(stageScript.contains("refreshed.name === \"Plan client offsite\""))
    XCTAssertTrue(appleScript.contains("compact"))
    XCTAssertTrue(verifyScript.contains(#"const project = Project.byIdentifier("p_created");"#))
    XCTAssertTrue(verifyScript.contains("const originalConsumed = originalTask === null"))
    XCTAssertTrue(verifyScript.contains("inboxContainsUnassignedTask === false"))
  }

  func testCreateWaitingForPreservesAllowedWaitingSubtypeOnly() async throws {
    let runner = RecordingOmniScriptRunner(
      javaScriptResult: #"{"id":"t_created","verified":true}"#
    )
    let client = OmniFocusAutomationClient(runner: runner)
    let operation = StagedOperation(
      ref: "S2",
      kind: .addWaitingFor,
      targetRef: "P1",
      targetID: "p1",
      targetName: "Vocal Review installed-app trust repair",
      targetKind: .project,
      appliedTags: ["Computer", "Waiting on : Reply"],
      summary: "Waiting for Manon",
      needsConfirmation: false
    )

    let result = try await client.apply(operation)
    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)

    XCTAssertEqual(result.stagedRef, "S2")
    XCTAssertEqual(result.externalID, "t_created")
    XCTAssertTrue(script.contains(#"const desiredTagPaths = ["Computer","Waiting on : Reply"];"#))
    XCTAssertTrue(script.contains(#"const allowedWaitingSubtypeNames = ["Reply", "Contingency", "Delivery"].map(normalize);"#))
    XCTAssertTrue(script.contains("isDescendantOf(tag, waitingTag)"))
    XCTAssertTrue(script.contains("const replacementPaths = requestedWaitingPaths.length > 0 ? requestedWaitingPaths : [tagPath(waitingTag)];"))
    XCTAssertFalse(script.contains("new Tag"))
    XCTAssertFalse(script.contains("byName("))
  }

  func testLoadsRoutingDestinationsFromActiveProjectsAndSingletonLists() async throws {
    let runner = RecordingOmniScriptRunner(
      javaScriptResult: #"[{"id":"p_travel","name":"Travel admin","kind":"project","folder":"Admin","tags":["Admin"]},{"id":"single_admin","name":"Admin single actions","kind":"singleActionList","folder":null,"tags":[]}]"#
    )
    let client = OmniFocusAutomationClient(runner: runner)

    let destinations = try await client.loadRoutingDestinations()
    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)

    XCTAssertEqual(destinations.count, 2)
    XCTAssertEqual(destinations[0].id, "p_travel")
    XCTAssertEqual(destinations[0].kind, .project)
    XCTAssertEqual(destinations[1].kind, .singleActionList)
    XCTAssertTrue(script.contains("flattenedProjects"))
    XCTAssertTrue(script.contains("singletonActionHolder"))
    XCTAssertTrue(script.contains("defaultSingletonActionHolder"))
  }

  func testLoadRemainingInboxTasksIncludesNoteAndAttachmentCount() async throws {
    let runner = RecordingOmniScriptRunner(
      javaScriptResult: #"[{"id":"inbox_blank","name":"","flagged":false,"completed":false,"tags":[],"note":"Screenshot of refund confirmation","attachmentCount":1,"added":null,"modified":null,"deferDate":null,"dueDate":null,"completionDate":null}]"#
    )
    let client = OmniFocusAutomationClient(runner: runner)

    let tasks = try await client.loadRemainingInboxTasks()
    let recordedScript = await runner.lastJavaScript()
    let script = try XCTUnwrap(recordedScript)
    let task = try XCTUnwrap(tasks.first)

    XCTAssertEqual(task.id, "inbox_blank")
    XCTAssertEqual(task.name, "")
    XCTAssertEqual(task.note, "Screenshot of refund confirmation")
    XCTAssertEqual(task.attachmentCount, 1)
    XCTAssertTrue(script.contains("note: task.note || null"))
    XCTAssertTrue(script.contains("attachmentCount: attachmentCount(task)"))
    XCTAssertTrue(script.contains(#"const keys = ["attachments", "fileAttachments"];"#))
    XCTAssertTrue(script.contains("const isUnassignedInboxTask = task => !task.assignedContainer && !task.containingProject;"))
    XCTAssertTrue(script.contains("&& isUnassignedInboxTask(task);"))
  }

  func testProcessInboxItemTransformsRoutesCompactsAndVerifies() async throws {
    let runner = RecordingOmniScriptRunner(
      javaScriptResult: #"{"id":"inbox_1","verified":true}"#
    )
    let client = OmniFocusAutomationClient(runner: runner)
    let operation = StagedOperation(
      ref: "S3",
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

    let result = try await client.apply(operation)
    let scripts = await runner.javaScripts()
    let stageScript = try XCTUnwrap(scripts.first)
    let verifyScript = try XCTUnwrap(scripts.last)
    let recordedAppleScript = await runner.lastAppleScript()
    let appleScript = try XCTUnwrap(recordedAppleScript)

    XCTAssertEqual(result.stagedRef, "S3")
    XCTAssertEqual(result.externalID, "inbox_1")
    XCTAssertTrue(result.verified)
    XCTAssertEqual(scripts.count, 2)
    XCTAssertTrue(stageScript.contains(#"const task = Task.byIdentifier("inbox_1");"#))
    XCTAssertTrue(stageScript.contains(#"const destination = Project.byIdentifier("p_travel");"#))
    XCTAssertTrue(stageScript.contains(#"task.name = "Search Gmail for the hotel receipt";"#))
    XCTAssertTrue(stageScript.contains("task.assignedContainer = destination;"))
    XCTAssertTrue(stageScript.contains(#"const desiredTagPaths = ["Email"];"#))
    XCTAssertTrue(stageScript.contains("const containingProjectID = refreshed && refreshed.containingProject"))
    XCTAssertTrue(stageScript.contains(#"(assignedContainerID === "p_travel" || containingProjectID === "p_travel")"#))
    XCTAssertTrue(appleScript.contains("compact"))
    XCTAssertTrue(verifyScript.contains("inbox.some"))
    XCTAssertTrue(verifyScript.contains("inboxContainsUnassignedTask === false"))
    XCTAssertTrue(verifyScript.contains("return !candidate.assignedContainer && !candidate.containingProject;"))
    XCTAssertTrue(verifyScript.contains("containingProjectID"))
  }
}

final class ObsidianVaultClientTests: XCTestCase {
  func testCreatesKitchenLuxSomedayNoteWithBaseFrontmatter() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let client = ObsidianVaultClient(vaultURL: root)

    let url = try await client.createSomedayNote(scope: .kitchenLux, title: "Explore option", ofID: "abc123", note: "Parked")
    let content = try String(contentsOf: url, encoding: .utf8)

    XCTAssertTrue(content.contains("[[KitchenLux Someday-Maybe.base]]"))
    XCTAssertTrue(content.contains("OF-ID: \"abc123\""))
    XCTAssertTrue(content.contains("Status: dropped status"))
  }

  func testAppendPulseCheckFindsProjectNoteByOmniFocusID() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let noteURL = root.appendingPathComponent("Vocal Review installed-app trust repair.md")
    try """
    ---
    omnifocus-project-id: "p_91"
    ---
    # Vocal Review installed-app trust repair
    """.write(to: noteURL, atomically: true, encoding: .utf8)
    let client = ObsidianVaultClient(vaultURL: root)

    _ = try await client.appendPulseCheck(projectID: "p_91", markdown: "Needs installed-app proof.")

    let content = try String(contentsOf: noteURL, encoding: .utf8)
    XCTAssertTrue(content.contains("## Pulse Check"))
    XCTAssertTrue(content.contains("Needs installed-app proof."))
  }

  func testCreatesUniqueSomedayNoteWhenTitleAlreadyExists() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let client = ObsidianVaultClient(vaultURL: root)
    _ = try await client.createSomedayNote(scope: .general, title: "Explore option", ofID: "abc123", note: nil)

    let second = try await client.createSomedayNote(scope: .general, title: "Explore option", ofID: "def456", note: nil)

    XCTAssertEqual(second.lastPathComponent, "Explore option 2.md")
  }

  func testProjectExcerptReturnsLatestPulseCheck() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let noteURL = root.appendingPathComponent("Vocal Review installed-app trust repair.md")
    try """
    ---
    omnifocus-project-id: "p_91"
    ---
    # Vocal Review installed-app trust repair

    Older context.

    ## Pulse Check — 2026-06-01

    Older pulse.

    ## Pulse Check — 2026-06-04

    Latest pulse.
    """.write(to: noteURL, atomically: true, encoding: .utf8)
    let client = ObsidianVaultClient(vaultURL: root)

    let excerpt = try await client.projectExcerpt(projectID: "p_91", maxCharacters: 200)

    XCTAssertEqual(excerpt, "## Pulse Check — 2026-06-04\n\nLatest pulse.")
  }

  func testProjectExcerptFindsProjectNoteBySyncOfIDFrontmatter() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let noteURL = root.appendingPathComponent("Develop Vocal Review Product -- bwoo3YEdWjV.md")
    try """
    ---
    of_id: bwoo3YEdWjV
    ---
    # Develop Vocal Review Product

    ## Purpose

    Explore voice-led weekly reviews.
    """.write(to: noteURL, atomically: true, encoding: .utf8)
    let client = ObsidianVaultClient(vaultURL: root)

    let excerpt = try await client.projectExcerpt(projectID: "bwoo3YEdWjV", maxCharacters: 300)

    XCTAssertEqual(excerpt, "# Develop Vocal Review Product\n\n## Purpose\n\nExplore voice-led weekly reviews.")
  }

  func testProjectExcerptUsesOmniFocusProjectNoteFileURLWhenFrontmatterIsMissing() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let noteURL = root.appendingPathComponent("OmniFocus Sync/Projects/Build Digital Read Review -- p_91.md")
    try FileManager.default.createDirectory(at: noteURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    try """
    # Build Digital Read Review

    ## Pulse Check — 2026-06-04

    This came from the project note link.
    """.write(to: noteURL, atomically: true, encoding: .utf8)
    let projectNote = "obsidian://open?vault=Obsidian&file=OmniFocus%20Sync%2FProjects%2FBuild%20Digital%20Read%20Review%20--%20p_91.md"
    let client = ObsidianVaultClient(vaultURL: root)

    let excerpt = try await client.projectExcerpt(projectID: "p_91", projectNote: projectNote, maxCharacters: 300)

    XCTAssertEqual(excerpt, "## Pulse Check — 2026-06-04\n\nThis came from the project note link.")
  }

  func testProjectExcerptUsesOmniFocusProjectNoteAbsolutePathWhenFrontmatterIsMissing() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let noteURL = root.appendingPathComponent("OmniFocus Sync/Projects/Launch PLUME -- p_92.md")
    try FileManager.default.createDirectory(at: noteURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    try """
    # Launch PLUME

    ## Pulse Check — 2026-06-04

    Absolute path link works.
    """.write(to: noteURL, atomically: true, encoding: .utf8)
    let encodedPath = noteURL.path.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? noteURL.path
    let projectNote = "Purpose: ship it\nobsidian://open?path=\(encodedPath)"
    let client = ObsidianVaultClient(vaultURL: root)

    let excerpt = try await client.projectExcerpt(projectID: "p_92", projectNote: projectNote, maxCharacters: 300)

    XCTAssertEqual(excerpt, "## Pulse Check — 2026-06-04\n\nAbsolute path link works.")
  }

  func testSomedayNoteCreationIsIdempotentByOmniFocusID() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let client = ObsidianVaultClient(vaultURL: root)

    let first = try await client.createSomedayNote(scope: .general, title: "Explore option", ofID: "abc123", note: nil)
    let second = try await client.createSomedayNote(scope: .general, title: "Explore option", ofID: "abc123", note: nil)

    XCTAssertEqual(first.resolvingSymlinksInPath(), second.resolvingSymlinksInPath())
  }

  func testReferenceNoteCreationIsIdempotentByOmniFocusID() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let client = ObsidianVaultClient(vaultURL: root)

    let first = try await client.createReferenceNote(title: "Hotel receipt", ofID: "inbox_1", note: nil)
    let second = try await client.createReferenceNote(title: "Hotel receipt", ofID: "inbox_1", note: nil)

    XCTAssertEqual(first.resolvingSymlinksInPath(), second.resolvingSymlinksInPath())
    XCTAssertTrue(first.path.contains("Reference Inbox"))
  }

  func testAddNoteRoutesToObsidianPulseCheckOnly() async throws {
    let sequence = OperationSequence()
    let omniFocus = RecordingOmniApplier(sequence: sequence)
    let obsidian = RecordingObsidianClient(sequence: sequence)
    let applier = ReviewOperationApplier(omniFocus: omniFocus, obsidian: obsidian)
    let operation = StagedOperation(
      ref: "S1",
      kind: .addNote,
      targetRef: "P1",
      targetID: "p1",
      targetName: "Vocal Review installed-app trust repair",
      targetKind: .project,
      text: "Needs installed-app proof.",
      summary: "Needs installed-app proof.",
      needsConfirmation: false
    )

    let result = try await applier.apply(operation)
    let pulseChecks = await obsidian.pulseChecks()
    let omniOperations = await omniFocus.operations()
    let events = await sequence.events()

    XCTAssertEqual(result.sink, "Obsidian")
    XCTAssertEqual(pulseChecks, [
      PulseCheck(projectID: "p1", markdown: "Needs installed-app proof.")
    ])
    XCTAssertEqual(omniOperations, [])
    XCTAssertEqual(events, ["obsidian:pulse"])
  }

  func testArchiveReferenceWritesObsidianBeforeDroppingOmniFocus() async throws {
    let sequence = OperationSequence()
    let omniFocus = RecordingOmniApplier(sequence: sequence)
    let obsidian = RecordingObsidianClient(sequence: sequence)
    let applier = ReviewOperationApplier(omniFocus: omniFocus, obsidian: obsidian)
    let operation = StagedOperation(
      ref: "S1",
      kind: .archiveReference,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Hotel receipt",
      targetKind: .task,
      summary: "Hotel receipt",
      needsConfirmation: false
    )

    let result = try await applier.apply(operation)
    let referenceWrites = await obsidian.referenceWrites()
    let omniOperations = await omniFocus.operations()
    let events = await sequence.events()

    XCTAssertEqual(result.sink, "Obsidian + OmniFocus")
    XCTAssertEqual(referenceWrites, [
      ReferenceWrite(title: "Hotel receipt", ofID: "inbox_1", note: nil)
    ])
    XCTAssertEqual(omniOperations.count, 1)
    XCTAssertEqual(omniOperations.first?.kind, .dropTask)
    XCTAssertEqual(omniOperations.first?.targetID, "inbox_1")
    XCTAssertEqual(events, ["obsidian:reference", "omni:dropTask"])
  }

  func testMoveToSomedayWritesObsidianBeforeDroppingOmniFocus() async throws {
    let sequence = OperationSequence()
    let omniFocus = RecordingOmniApplier(sequence: sequence)
    let obsidian = RecordingObsidianClient(sequence: sequence)
    let context = ReviewOperationContextStore(projects: [
      ProjectSnapshot(
        id: "p1",
        name: "KitchenLux supplier shortlist",
        folder: "KitchenLux",
        remainingTaskCount: 1,
        tasks: [TaskSnapshot(id: "t1", name: "Review German pricing", tags: ["KitchenLux"])]
      )
    ])
    let applier = ReviewOperationApplier(omniFocus: omniFocus, obsidian: obsidian, contextStore: context)
    let operation = StagedOperation(
      ref: "S2",
      kind: .moveToSomeday,
      targetRef: "P1",
      targetID: "p1",
      targetName: "KitchenLux supplier shortlist",
      targetKind: .project,
      text: "Park this until supplier timing is clearer.",
      summary: "Park this until supplier timing is clearer.",
      needsConfirmation: true
    )

    let result = try await applier.apply(operation)
    let omniOperations = await omniFocus.operations()
    let somedayWrites = await obsidian.somedayWrites()
    let events = await sequence.events()

    XCTAssertEqual(result.sink, "Obsidian + OmniFocus")
    XCTAssertEqual(somedayWrites, [
      SomedayWrite(
        scope: .kitchenLux,
        title: "KitchenLux supplier shortlist",
        ofID: "p1",
        note: "Park this until supplier timing is clearer."
      )
    ])
    XCTAssertEqual(omniOperations.count, 1)
    XCTAssertEqual(omniOperations.first?.kind, .setProjectStatus)
    XCTAssertEqual(omniOperations.first?.status, .dropped)
    XCTAssertEqual(events, ["obsidian:someday:kitchenLux", "omni:setProjectStatus"])
  }

  func testMoveInboxItemToSomedayWritesObsidianBeforeDroppingTask() async throws {
    let sequence = OperationSequence()
    let omniFocus = RecordingOmniApplier(sequence: sequence)
    let obsidian = RecordingObsidianClient(sequence: sequence)
    let applier = ReviewOperationApplier(omniFocus: omniFocus, obsidian: obsidian)
    let operation = StagedOperation(
      ref: "S35",
      kind: .moveToSomeday,
      targetRef: "T1",
      targetID: "dV51-Wr0_a6",
      targetName: "start donating to millbrook and vanderbilt and darwin",
      targetKind: .task,
      targetTags: [],
      summary: "start donating to millbrook and vanderbilt and darwin",
      needsConfirmation: false
    )

    let result = try await applier.apply(operation)
    let omniOperations = await omniFocus.operations()
    let somedayWrites = await obsidian.somedayWrites()
    let events = await sequence.events()

    XCTAssertEqual(result.sink, "Obsidian + OmniFocus")
    XCTAssertEqual(somedayWrites, [
      SomedayWrite(
        scope: .general,
        title: "start donating to millbrook and vanderbilt and darwin",
        ofID: "dV51-Wr0_a6",
        note: "start donating to millbrook and vanderbilt and darwin"
      )
    ])
    XCTAssertEqual(omniOperations.count, 1)
    XCTAssertEqual(omniOperations.first?.kind, .dropTask)
    XCTAssertEqual(omniOperations.first?.targetID, "dV51-Wr0_a6")
    XCTAssertNil(omniOperations.first?.status)
    XCTAssertEqual(events, ["obsidian:someday:general", "omni:dropTask"])
  }

  func testOtherOperationsRouteToOmniFocusOnly() async throws {
    let sequence = OperationSequence()
    let omniFocus = RecordingOmniApplier(sequence: sequence)
    let obsidian = RecordingObsidianClient(sequence: sequence)
    let applier = ReviewOperationApplier(omniFocus: omniFocus, obsidian: obsidian)
    let operation = StagedOperation(
      ref: "S3",
      kind: .markTaskDone,
      targetRef: "T1",
      targetID: "t1",
      targetName: "Call Manon",
      targetKind: .task,
      summary: "Call Manon",
      needsConfirmation: false
    )

    let result = try await applier.apply(operation)
    let omniOperations = await omniFocus.operations()
    let pulseChecks = await obsidian.pulseChecks()
    let referenceWrites = await obsidian.referenceWrites()
    let somedayWrites = await obsidian.somedayWrites()
    let events = await sequence.events()

    XCTAssertEqual(result.sink, "OmniFocus")
    XCTAssertEqual(omniOperations.map(\.kind), [.markTaskDone])
    XCTAssertEqual(pulseChecks, [])
    XCTAssertEqual(referenceWrites, [])
    XCTAssertEqual(somedayWrites, [])
    XCTAssertEqual(events, ["omni:markTaskDone"])
  }
}

private actor RecordingOmniScriptRunner: OmniFocusScriptRunner {
  private var javaScriptResults: [String]
  private var javaScriptCalls: [String] = []
  private var appleScriptCalls: [String] = []

  init(javaScriptResult: String) {
    self.javaScriptResults = [javaScriptResult]
  }

  init(javaScriptResults: [String]) {
    self.javaScriptResults = javaScriptResults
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
    return ""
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

private struct PulseCheck: Equatable {
  var projectID: String
  var markdown: String
}

private struct SomedayWrite: Equatable {
  var scope: SomedayScope
  var title: String
  var ofID: String?
  var note: String?
}

private struct ReferenceWrite: Equatable {
  var title: String
  var ofID: String?
  var note: String?
}

private actor OperationSequence {
  private var recordedEvents: [String] = []

  func record(_ event: String) {
    recordedEvents.append(event)
  }

  func events() -> [String] {
    recordedEvents
  }
}

private actor RecordingOmniApplier: OperationApplier {
  private let sequence: OperationSequence
  private var appliedOperations: [StagedOperation] = []

  init(sequence: OperationSequence) {
    self.sequence = sequence
  }

  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    appliedOperations.append(operation)
    await sequence.record("omni:\(operation.kind.rawValue)")
    return AppliedOperation(
      stagedRef: operation.ref,
      sink: "OmniFocus",
      externalID: operation.targetID,
      verified: true
    )
  }

  func operations() -> [StagedOperation] {
    appliedOperations
  }
}

private actor RecordingObsidianClient: ObsidianClient {
  private let sequence: OperationSequence
  private var recordedPulseChecks: [PulseCheck] = []
  private var recordedReferenceWrites: [ReferenceWrite] = []
  private var recordedSomedayWrites: [SomedayWrite] = []

  init(sequence: OperationSequence) {
    self.sequence = sequence
  }

  func appendPulseCheck(projectID: String, projectNote: String?, markdown: String) async throws -> URL {
    recordedPulseChecks.append(PulseCheck(projectID: projectID, markdown: markdown))
    await sequence.record("obsidian:pulse")
    return URL(fileURLWithPath: "/tmp/\(projectID).md")
  }

  func createReferenceNote(title: String, ofID: String?, note: String?) async throws -> URL {
    recordedReferenceWrites.append(ReferenceWrite(title: title, ofID: ofID, note: note))
    await sequence.record("obsidian:reference")
    return URL(fileURLWithPath: "/tmp/reference/\(title).md")
  }

  func createSomedayNote(scope: SomedayScope, title: String, ofID: String?, note: String?) async throws -> URL {
    recordedSomedayWrites.append(SomedayWrite(scope: scope, title: title, ofID: ofID, note: note))
    await sequence.record("obsidian:someday:\(scope.rawValue)")
    return URL(fileURLWithPath: "/tmp/\(title).md")
  }

  func projectExcerpt(projectID: String, projectNote: String?, maxCharacters: Int) async throws -> String? {
    nil
  }

  func pulseChecks() -> [PulseCheck] {
    recordedPulseChecks
  }

  func referenceWrites() -> [ReferenceWrite] {
    recordedReferenceWrites
  }

  func somedayWrites() -> [SomedayWrite] {
    recordedSomedayWrites
  }
}
