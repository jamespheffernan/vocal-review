import XCTest
@testable import VocalReviewCore

final class StagedOperationDetailTests: XCTestCase {
  func testNextActionDetailsShowTargetDatesAndTags() {
    let operation = StagedOperation(
      ref: "S1",
      kind: .createNextAction,
      targetRef: "P1",
      targetID: "p_91",
      targetName: "Vocal Review installed-app trust repair",
      targetKind: .project,
      appliedTags: ["Agendas : Manon"],
      summary: "Ask Manon to check her purse for the installed-app proof",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Project: Vocal Review installed-app trust repair (p_91)")
    XCTAssertEqual(details["New action title"], "Ask Manon to check her purse for the installed-app proof")
    XCTAssertEqual(details["Tags applied"], "Agendas : Manon")
    XCTAssertEqual(details["Defer date"], "none")
    XCTAssertEqual(details["Due date"], "none")
  }

  func testWaitingForDetailsShowNormalActionWithWaitingTag() {
    let operation = StagedOperation(
      ref: "S8",
      kind: .addWaitingFor,
      targetRef: "P1",
      targetID: "p_91",
      targetName: "Vocal Review installed-app trust repair",
      targetKind: .project,
      appliedTags: ["Waiting"],
      summary: "Waiting for Manon to confirm the installed-app proof",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(operation.kind.displayName, "Create action")
    XCTAssertEqual(details["Target"], "Project: Vocal Review installed-app trust repair (p_91)")
    XCTAssertEqual(details["New action title"], "Waiting for Manon to confirm the installed-app proof")
    XCTAssertEqual(details["Tags applied"], "Waiting")
    XCTAssertEqual(details["Defer date"], "none")
    XCTAssertEqual(details["Due date"], "none")
  }

  func testProcessInboxItemDetailsShowOriginalTitleAndDestination() {
    let operation = StagedOperation(
      ref: "S9",
      kind: .processInboxItem,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "hotel receipt",
      targetKind: .task,
      targetTags: ["Inbox"],
      destinationRef: "D1",
      destinationID: "p_travel",
      destinationName: "Travel admin",
      destinationKind: .project,
      appliedTags: ["Email"],
      summary: "Search Gmail for the hotel receipt",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Task: hotel receipt (inbox_1)")
    XCTAssertEqual(details["OmniFocus action"], "Transform and route inbox item")
    XCTAssertEqual(details["Current inbox title"], "hotel receipt")
    XCTAssertEqual(details["New action title"], "Search Gmail for the hotel receipt")
    XCTAssertEqual(details["Destination"], "Project: Travel admin (p_travel)")
    XCTAssertEqual(details["Target tags"], "Inbox")
    XCTAssertEqual(details["Tags applied"], "Email")
    XCTAssertEqual(details["Dates changed"], "none")
  }

  func testCreateProjectDetailsShowCommitGateSemantics() {
    let operation = StagedOperation(
      ref: "S10",
      kind: .createProject,
      targetRef: "T1",
      targetID: "inbox_1",
      targetName: "Plan SendCity launch",
      targetKind: .task,
      appliedTags: ["Computer"],
      summary: "Launch SendCity",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Task: Plan SendCity launch (inbox_1)")
    XCTAssertEqual(details["OmniFocus action"], "Create new project at commit")
    XCTAssertEqual(details["New project name"], "Launch SendCity")
    XCTAssertEqual(details["Inbox cleanup"], "Drop original inbox capture after project creation verifies")
    XCTAssertEqual(details["Tags applied"], "Computer")
    XCTAssertEqual(details["Commit timing"], "not created until commit gate")
  }

  func testTaskCompletionDetailsShowExistingTargetTags() {
    let operation = StagedOperation(
      ref: "S2",
      kind: .markTaskDone,
      targetRef: "T1",
      targetID: "t_1",
      targetName: "Verify installed app gets the first coach reply",
      targetKind: .task,
      targetTags: ["Tools", "Computer"],
      summary: "Verify installed app gets the first coach reply",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Task: Verify installed app gets the first coach reply (t_1)")
    XCTAssertEqual(details["OmniFocus action"], "Mark task complete")
    XCTAssertEqual(details["Task title"], "Verify installed app gets the first coach reply")
    XCTAssertEqual(details["Target tags"], "Tools, Computer")
    XCTAssertEqual(details["Tags applied"], "none")
    XCTAssertEqual(details["Dates changed"], "completion date at commit")
  }

  func testDropTaskDetailsShowTargetAndDropSemantics() {
    let operation = StagedOperation(
      ref: "S4",
      kind: .dropTask,
      targetRef: "T1",
      targetID: "t_1",
      targetName: "Verify installed app gets the first coach reply",
      targetKind: .task,
      targetTags: ["Tools", "Computer"],
      summary: "Verify installed app gets the first coach reply",
      needsConfirmation: true,
      state: .pendingConfirmation
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Task: Verify installed app gets the first coach reply (t_1)")
    XCTAssertEqual(details["OmniFocus action"], "Drop task")
    XCTAssertEqual(details["Task title"], "Verify installed app gets the first coach reply")
    XCTAssertEqual(details["Target tags"], "Tools, Computer")
    XCTAssertEqual(details["Tags applied"], "none")
    XCTAssertEqual(details["Dates changed"], "drop date at commit")
    XCTAssertEqual(details["Confirmation"], "required before staging commit")
  }

  func testUpdateTaskTitleDetailsShowOldAndNewTitle() {
    let operation = StagedOperation(
      ref: "S5",
      kind: .updateTaskTitle,
      targetRef: "T2",
      targetID: "t_12",
      targetName: "Ask Priya for attendee list",
      targetKind: .task,
      targetTags: ["Waiting"],
      summary: "Email Priya for attendee list",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Task: Ask Priya for attendee list (t_12)")
    XCTAssertEqual(details["OmniFocus action"], "Update task title")
    XCTAssertEqual(details["Current title"], "Ask Priya for attendee list")
    XCTAssertEqual(details["New title"], "Email Priya for attendee list")
    XCTAssertEqual(details["Target tags"], "Waiting")
    XCTAssertEqual(details["Dates changed"], "none")
  }

  func testUpdateProjectTitleDetailsShowOldAndNewTitle() {
    let operation = StagedOperation(
      ref: "S7",
      kind: .updateProjectTitle,
      targetRef: "P1",
      targetID: "p_91",
      targetName: "Build Digital Read Review Solution",
      targetKind: .project,
      summary: "Evaluate Matter as a Read Review Solution",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Project: Build Digital Read Review Solution (p_91)")
    XCTAssertEqual(details["OmniFocus action"], "Update project title")
    XCTAssertEqual(details["Current title"], "Build Digital Read Review Solution")
    XCTAssertEqual(details["New title"], "Evaluate Matter as a Read Review Solution")
    XCTAssertEqual(details["Tags applied"], "none")
    XCTAssertEqual(details["Dates changed"], "none")
  }

  func testApplyTagsDetailsShowExistingAndAppliedTags() {
    let operation = StagedOperation(
      ref: "S6",
      kind: .applyTags,
      targetRef: "T2",
      targetID: "t_12",
      targetName: "Read tactics website",
      targetKind: .task,
      targetTags: ["Computer"],
      appliedTags: ["Deep Work"],
      summary: "Apply Deep Work",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Task: Read tactics website (t_12)")
    XCTAssertEqual(details["OmniFocus action"], "Apply tags")
    XCTAssertEqual(details["Item title"], "Read tactics website")
    XCTAssertEqual(details["Existing tags"], "Computer")
    XCTAssertEqual(details["Tags applied"], "Deep Work")
    XCTAssertEqual(details["Dates changed"], "none")
  }

  func testDateDetailsUseStableCalendarDate() {
    let operation = StagedOperation(
      ref: "S3",
      kind: .setDeferDate,
      targetRef: "P1",
      targetID: "p_91",
      targetName: "Vocal Review installed-app trust repair",
      targetKind: .project,
      date: Date(timeIntervalSince1970: 1_803_859_200),
      summary: "Spring defer date",
      needsConfirmation: false
    )

    let details = dictionary(from: operation.exactDetailRows)

    XCTAssertEqual(details["Target"], "Project: Vocal Review installed-app trust repair (p_91)")
    XCTAssertEqual(details["Defer date"], "2027-03-01")
    XCTAssertEqual(details["Due date"], "unchanged")
    XCTAssertEqual(details["Tags applied"], "none")
  }

  private func dictionary(from rows: [StagedOperationDetail]) -> [String: String] {
    Dictionary(uniqueKeysWithValues: rows.map { ($0.label, $0.value) })
  }
}
