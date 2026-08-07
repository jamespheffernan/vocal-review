import XCTest
@testable import PithCore

final class OperationPolicyTests: XCTestCase {
  func testProjectWalkAllowsSpecOperations() {
    let allowed = OperationPolicy.allowedOperations(for: .projectWalk)

    XCTAssertTrue(allowed.contains(.createNextAction))
    XCTAssertTrue(allowed.contains(.processInboxItem))
    XCTAssertTrue(allowed.contains(.markTaskDone))
    XCTAssertTrue(allowed.contains(.dropTask))
    XCTAssertTrue(allowed.contains(.updateTaskTitle))
    XCTAssertTrue(allowed.contains(.updateProjectTitle))
    XCTAssertTrue(allowed.contains(.applyTags))
    XCTAssertTrue(allowed.contains(.setProjectStatus))
    XCTAssertTrue(allowed.contains(.markProjectReviewed))
    XCTAssertTrue(allowed.contains(.addNote))
    XCTAssertTrue(allowed.contains(.moveToSomeday))
  }

  func testDroppedProjectStatusRequiresConfirmation() {
    let proposal = OperationProposal(op: .setProjectStatus, status: .dropped, confidence: 0.9)

    XCTAssertTrue(OperationPolicy.requiresConfirmation(proposal))
  }

  func testPendingConfirmationOperationsValidateOnlyPendingStagedRefs() {
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .confirming,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [
        LLMStagedContext(
          ref: "S1",
          op: .dropTask,
          title: "Drop stale action",
          state: .pendingConfirmation,
          targetKind: .task,
          targetID: "t_1",
          targetName: "Stale action"
        ),
        LLMStagedContext(
          ref: "S2",
          op: .createNextAction,
          title: "Email Priya",
          state: .staged
        )
      ],
      recentTurns: [],
      utterance: "yes, but actually drop this other action",
      asrConfidence: 1
    )

    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S1"), in: context),
      .valid(requiresConfirmation: false)
    )
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .declinePending, targetRef: "S1"), in: context),
      .valid(requiresConfirmation: false)
    )
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S2"), in: context),
      .clarify("Pending confirmation decision must target a pending staged operation.")
    )
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S99"), in: context),
      .clarify("Unknown reference S99.")
    )

    var missingModelContext = context
    missingModelContext.pendingConfirmations = []
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S1"), in: missingModelContext),
      .valid(requiresConfirmation: false)
    )

    var nonPendingContext = context
    nonPendingContext.pendingConfirmations = [
      LLMPendingConfirmationContext(
        ref: "S2",
        op: .createNextAction,
        title: "Email Priya",
        state: .staged
      )
    ]
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S2"), in: nonPendingContext),
      .clarify("Pending confirmation decision must target a pending staged operation.")
    )
  }

  func testPendingConfirmationValidationIgnoresSpoofedModelContextRows() {
    var context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .confirming,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [
        LLMStagedContext(
          ref: "S1",
          op: .createNextAction,
          title: "Email Priya",
          state: .staged
        )
      ],
      recentTurns: [],
      utterance: "confirm S1",
      asrConfidence: 1
    )
    context.pendingConfirmations = [
      LLMPendingConfirmationContext(
        ref: "S1",
        op: .createNextAction,
        title: "Email Priya",
        state: .pendingConfirmation
      )
    ]

    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S1"), in: context),
      .clarify("Pending confirmation decision must target a pending staged operation.")
    )
  }

  func testPendingConfirmationOperationsAreRejectedAtCommitGate() {
    let context = TurnContextEnvelope(
      stage: .stageCommitGate,
      subStep: .committing,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 1),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [
        LLMStagedContext(
          ref: "S1",
          op: .dropTask,
          title: "Drop stale action",
          state: .pendingConfirmation
        )
      ],
      recentTurns: [],
      utterance: "confirm",
      asrConfidence: 1
    )

    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .confirmPending, targetRef: "S1"), in: context),
      .invalid("Operation is not legal in Commit Gate.")
    )
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .declinePending, targetRef: "S1"), in: context),
      .invalid("Operation is not legal in Commit Gate.")
    )
  }

  func testRetractCannotResolvePendingConfirmationRows() {
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .confirming,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [
        LLMStagedContext(
          ref: "S1",
          op: .dropTask,
          title: "Drop stale action",
          state: .pendingConfirmation
        ),
        LLMStagedContext(
          ref: "S2",
          op: .createNextAction,
          title: "Email Priya",
          state: .staged
        )
      ],
      recentTurns: [],
      utterance: "scratch that and reschedule it",
      asrConfidence: 1
    )

    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .retract, targetRef: "S1"), in: context),
      .clarify("Use declinePending to decline a pending staged operation.")
    )
    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .retract, targetRef: "S2"), in: context),
      .valid(requiresConfirmation: false)
    )
  }

  func testUntargetedRetractCannotResolveLatestPendingConfirmationRow() {
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .confirming,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [
        LLMStagedContext(
          ref: "S1",
          op: .createNextAction,
          title: "Email Priya",
          state: .staged
        ),
        LLMStagedContext(
          ref: "S2",
          op: .dropTask,
          title: "Drop stale action",
          state: .pendingConfirmation
        )
      ],
      recentTurns: [],
      utterance: "scratch that",
      asrConfidence: 1
    )

    XCTAssertEqual(
      OperationPolicy.validate(OperationProposal(op: .retract), in: context),
      .clarify("Use declinePending to decline a pending staged operation.")
    )
  }

  func testClearReversibleEditsIgnoreExtraConfirmationRequest() {
    let dueDate = Date()
    let updateTitle = OperationProposal(
      op: .updateTaskTitle,
      targetRef: "T1",
      title: "Email Priya",
      needsConfirmation: true,
      confidence: 0.9
    )
    let setDueDate = OperationProposal(
      op: .setDueDate,
      targetRef: "T1",
      date: dueDate,
      needsConfirmation: true,
      confidence: 0.9
    )
    let applyTags = OperationProposal(
      op: .applyTags,
      targetRef: "T1",
      tags: ["Computer"],
      needsConfirmation: true,
      confidence: 0.9
    )

    XCTAssertFalse(OperationPolicy.requiresConfirmation(updateTitle))
    XCTAssertFalse(OperationPolicy.requiresConfirmation(setDueDate))
    XCTAssertFalse(OperationPolicy.requiresConfirmation(applyTags))
  }

  func testCreateProjectAllowedForInboxFocusInProjectWalk() {
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(
        project: nil,
        tasks: [
          LLMTaskContext(
            ref: "T1",
            id: "inbox_1",
            name: "Plan client offsite",
            flagged: false,
            tags: []
          )
        ],
        obsidianExcerpt: nil
      ),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "turn that into a project called Plan client offsite",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .createProject, targetRef: "T1", title: "Plan client offsite", confidence: 0.9)

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testCreateProjectRequiresAName() {
    let context = TurnContextEnvelope(
      stage: .getClear,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(project: nil, tasks: [], obsidianExcerpt: nil),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "make a project",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .createProject, confidence: 0.9)

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .clarify("Project needs a name."))
  }

  func testMarkProjectReviewedAllowedForCurrentProject() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "move on",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .markProjectReviewed, targetRef: "P1", confidence: 0.9)

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testMarkProjectReviewedRequiresProjectTarget() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "move on",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .markProjectReviewed, targetRef: "T1", confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Project review mark needs a project target.")
    )
  }

  func testProjectStatusRequiresProjectTarget() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "mark that done",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .setProjectStatus,
      targetRef: "T1",
      status: .done,
      confidence: 0.9
    )

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Project status needs a project target.")
    )
  }

  func testMoveToSomedayRequiresTargetWhenProjectAndTaskAreFocused() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "move this to someday",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .moveToSomeday, targetRef: nil, confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Someday/Maybe needs a task or project target.")
    )
  }

  func testProcessInboxItemRequiresDestinationAndConcreteAction() {
    let context = inboxContext()
    let valid = OperationProposal(
      op: .processInboxItem,
      targetRef: "T1",
      destinationRef: "D1",
      title: "Search Gmail for the hotel receipt",
      confidence: 0.9
    )
    let missingDestination = OperationProposal(
      op: .processInboxItem,
      targetRef: "T1",
      title: "Search Gmail for the hotel receipt",
      confidence: 0.9
    )
    let vagueLookup = OperationProposal(
      op: .processInboxItem,
      targetRef: "T1",
      destinationRef: "D1",
      title: "Find hotel receipt",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(valid, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationPolicy.validate(missingDestination, in: context), .clarify("Where should this inbox item go?"))
    XCTAssertEqual(OperationPolicy.validate(vagueLookup, in: context), .valid(requiresConfirmation: false))
  }

  func testProcessInboxItemAllowsSingleActionListDestinationsButNotReferenceDestinations() {
    let context = inboxContext(
      routingDestinations: [
        LLMRoutingDestinationContext(ref: "D1", id: "single_1", name: "Admin", kind: .singleActionList),
        LLMRoutingDestinationContext(ref: "D2", id: "ref_1", name: "Reference Inbox", kind: .reference)
      ]
    )
    let singleActionList = OperationProposal(
      op: .processInboxItem,
      targetRef: "T1",
      destinationRef: "D1",
      title: "Email hotel for a receipt copy",
      confidence: 0.9
    )
    let referenceDestination = OperationProposal(
      op: .processInboxItem,
      targetRef: "T1",
      destinationRef: "D2",
      title: "Email hotel for a receipt copy",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(singleActionList, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(
      OperationPolicy.validate(referenceDestination, in: context),
      .clarify("Inbox task routing needs a project or single-action-list destination.")
    )
  }

  func testArchiveReferenceIsTheInboxReferencePath() {
    let context = inboxContext()
    let proposal = OperationProposal(
      op: .archiveReference,
      targetRef: "T1",
      title: "Hotel receipt",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testDropTaskConfirmationIsModelTrusted() {
    // Model-trusted: a clear explicit drop (needsConfirmation unset -> false) stages directly; the
    // model sets needsConfirmation=true only when it reads the directive as ambiguous/tentative.
    let explicit = OperationProposal(op: .dropTask, targetRef: "T1", confidence: 0.9)
    XCTAssertFalse(OperationPolicy.requiresConfirmation(explicit))

    let tentative = OperationProposal(op: .dropTask, targetRef: "T1", needsConfirmation: true, confidence: 0.9)
    XCTAssertTrue(OperationPolicy.requiresConfirmation(tentative))
  }

  func testUnknownRefClarifies() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "mark the ninth done",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .markTaskDone, targetRef: "T9", confidence: 0.9)

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .clarify("Unknown reference T9."))
  }

  func testTaskCompletionRequiresTaskTarget() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "that is done",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .markTaskDone, targetRef: "P1", confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Task completion needs a task target.")
    )
  }

  func testDropTaskRequiresTaskTarget() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "get rid of that",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .dropTask, targetRef: "P1", confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Dropping a task needs a task target.")
    )
  }

  func testUpdateTaskTitleRequiresTaskTargetAndTitle() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "email Priya instead",
      asrConfidence: 1
    )
    let wrongTarget = OperationProposal(op: .updateTaskTitle, targetRef: "P1", title: "Email Priya", confidence: 0.9)
    let missingTitle = OperationProposal(op: .updateTaskTitle, targetRef: "T1", confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(wrongTarget, in: context),
      .clarify("Updating an action needs a task target.")
    )
    XCTAssertEqual(
      OperationPolicy.validate(missingTitle, in: context),
      .clarify("What should the action say now?")
    )
  }

  func testUpdateProjectTitleRequiresProjectTargetAndTitle() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "rename the project Evaluate Matter as a Read Review Solution",
      asrConfidence: 1
    )
    let valid = OperationProposal(
      op: .updateProjectTitle,
      targetRef: "P1",
      title: "Evaluate Matter as a Read Review Solution",
      confidence: 0.9
    )
    let omittedTarget = OperationProposal(
      op: .updateProjectTitle,
      title: "Evaluate Matter as a Read Review Solution",
      confidence: 0.9
    )
    let wrongTarget = OperationProposal(
      op: .updateProjectTitle,
      targetRef: "T1",
      title: "Evaluate Matter as a Read Review Solution",
      confidence: 0.9
    )
    let missingTitle = OperationProposal(op: .updateProjectTitle, targetRef: "P1", confidence: 0.9)

    XCTAssertEqual(OperationPolicy.validate(valid, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationPolicy.validate(omittedTarget, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(
      OperationPolicy.validate(wrongTarget, in: context),
      .clarify("Updating a project title needs a project target.")
    )
    XCTAssertEqual(
      OperationPolicy.validate(missingTitle, in: context),
      .clarify("What should the project be called?")
    )
  }

  func testVagueLookupNextActionIsModelOwnedAndStructurallyValid() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "finding the installed-app proof",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Finding the installed-app proof",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testWeakInvestigationNextActionIsModelOwnedAndStructurallyValid() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "looking into the installed-app startup problem",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Looking into the installed-app startup problem",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testConcreteLookupNextActionIsAllowed() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "search contacts for the installed-app proof",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Search Contacts for the installed-app proof",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testReplacementLanguageIsModelOwnedAndStructurallyValid() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "email Priya instead of asking Priya",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Email Priya",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testNormalChangeVerbNextActionIsAllowed() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "change the air filter",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Change the air filter",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testKnownAgendaTagIsAllowed() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "ask FM",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Ask Manon to check her purse for the installed-app proof",
      tags: ["Agendas : Manon"],
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testExistingTaskTitleUpdateCanCarryTags() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "make that a computer action",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .updateTaskTitle,
      targetRef: "T1",
      title: "Read the tactics website and look for ways to cut it down",
      tags: ["Computer"],
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Computer"])
  }

  func testApplyTagsRequiresKnownTagAndTaskOrProjectTarget() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "tag that computer",
      asrConfidence: 1
    )
    let valid = OperationProposal(op: .applyTags, targetRef: "T1", tags: ["Computer"], confidence: 0.9)
    let missingTag = OperationProposal(op: .applyTags, targetRef: "T1", tags: ["Errands"], confidence: 0.9)
    let missingTarget = OperationProposal(op: .applyTags, tags: ["Computer"], confidence: 0.9)

    XCTAssertEqual(OperationPolicy.validate(valid, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(
      OperationPolicy.validate(missingTag, in: context),
      .clarify("Tag Errands is not in the OmniFocus tag list.")
    )
    XCTAssertEqual(
      OperationPolicy.validate(missingTarget, in: context),
      .clarify("Tagging needs a task or project target.")
    )
  }

  func testUniqueLeafTagNormalizesToOmniFocusPath() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "ask Manon",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Ask FM about the save check",
      tags: ["FM"],
      confidence: 0.9
    )

    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Agendas : FM"])
  }

  func testUnknownOmniFocusTagClarifies() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "ask Manon",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Ask Manon to check her purse for the installed-app proof",
      tags: ["Agendas : Contractor"],
      confidence: 0.9
    )

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Tag Agendas : Contractor is not in the OmniFocus tag list.")
    )
  }

  func testAddWaitingForUsesCurrentProjectAndWaitingTag() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "waiting for Manon to confirm the installed-app proof",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .addWaitingFor,
      title: "Waiting for Manon to confirm the installed-app proof",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Waiting"])
  }

  func testAddWaitingForUsesLiveWaitingOnTagAlias() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_waiting_on", name: "Waiting on", path: "Waiting on"),
        OmniFocusTagSnapshot(id: "tag_waiting_reply", name: "Reply", path: "Waiting on : Reply")
      ],
      stagedBuffer: [],
      recentTurns: [],
      utterance: "waiting for Manon",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .addWaitingFor,
      title: "Waiting for Manon",
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Waiting on"])
  }

  func testAddWaitingForUsesExistingWaitingSubtypeAndIgnoresOtherTags() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_waiting_on", name: "Waiting on", path: "Waiting on"),
        OmniFocusTagSnapshot(id: "tag_waiting_reply", name: "Reply", path: "Waiting on : Reply"),
        OmniFocusTagSnapshot(id: "tag_computer", name: "Computer", path: "Computer")
      ],
      stagedBuffer: [],
      recentTurns: [],
      utterance: "waiting for Manon",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .addWaitingFor,
      title: "Waiting for Manon",
      tags: ["Computer", "Waiting on : Reply"],
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Waiting on : Reply"])
  }

  private func contextTagInferenceContext(utterance: String) -> TurnContextEnvelope {
    let session = ReviewSession.previewStageA()
    return TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [
        OmniFocusTagSnapshot(id: "t_computer", name: "Computer", path: "Tools : Computer"),
        OmniFocusTagSnapshot(id: "t_calls", name: "Calls", path: "Tools : Phone : Calls"),
        OmniFocusTagSnapshot(id: "t_errands", name: "Errands", path: "Locations : Errands")
      ],
      stagedBuffer: [],
      recentTurns: [],
      utterance: utterance,
      asrConfidence: 1
    )
  }

  func testInfersComputerTagForOnlineActionWhenModelProposesNone() {
    let context = contextTagInferenceContext(utterance: "next action look online for restaurants")
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Look online for good restaurants near Newmarket",
      confidence: 0.9
    )
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Tools : Computer"])
  }

  func testInfersCallTagForPhoneAction() {
    let context = contextTagInferenceContext(utterance: "call the plumber")
    let proposal = OperationProposal(op: .createNextAction, targetRef: "P1", title: "Call the plumber", confidence: 0.9)
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Tools : Phone : Calls"])
  }

  func testDoesNotInferTagWhenNoKeywordMatches() {
    let context = contextTagInferenceContext(utterance: "make a dinner reservation")
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Make a dinner reservation for Manon's birthday",
      confidence: 0.9
    )
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), [])
  }

  func testExplicitModelTagWinsOverInference() {
    let context = contextTagInferenceContext(utterance: "look online for the plumber")
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Look online for the plumber",
      tags: ["Calls"],
      confidence: 0.9
    )
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Tools : Phone : Calls"])
  }

  func testAddWaitingForDefaultsToWaitingRootWhenNoSubtypeIsProvided() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_waiting_on", name: "Waiting on", path: "Waiting on"),
        OmniFocusTagSnapshot(id: "tag_waiting_reply", name: "Reply", path: "Waiting on : Reply"),
        OmniFocusTagSnapshot(id: "tag_computer", name: "Computer", path: "Computer")
      ],
      stagedBuffer: [],
      recentTurns: [],
      utterance: "waiting for Manon",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .addWaitingFor,
      title: "Waiting for Manon",
      tags: ["Computer"],
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Waiting on"])
  }

  func testAddWaitingForCanResolveUniqueWaitingSubtypeLeafName() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_waiting_on", name: "Waiting on", path: "Waiting on"),
        OmniFocusTagSnapshot(id: "tag_waiting_delivery", name: "Delivery", path: "Waiting on : Delivery")
      ],
      stagedBuffer: [],
      recentTurns: [],
      utterance: "waiting for delivery",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .addWaitingFor,
      title: "Waiting for delivery",
      tags: ["Delivery"],
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
    XCTAssertEqual(OperationTagPolicy.appliedTags(for: proposal, in: context), ["Waiting on : Delivery"])
  }

  func testWaitingAliasDoesNotResolveToNestedWaitingChild() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [
        OmniFocusTagSnapshot(id: "tag_waiting", name: "Waiting", path: "Waiting"),
        OmniFocusTagSnapshot(id: "tag_waiting_on_child", name: "Waiting on", path: "Waiting : Waiting on")
      ],
      stagedBuffer: [],
      recentTurns: [],
      utterance: "tag that waiting on",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .applyTags, targetRef: "T1", tags: ["Waiting on"], confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Tag Waiting on is not in the OmniFocus tag list.")
    )
  }

  func testAddWaitingForRequiresKnownWaitingTag() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: [],
      stagedBuffer: [],
      recentTurns: [],
      utterance: "waiting for Manon",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .addWaitingFor,
      title: "Waiting for Manon",
      confidence: 0.9
    )

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Waiting tag is not in the OmniFocus tag list.")
    )
  }

  func testNewNextActionWithDateIsValidBecauseDatesDefaultDue() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "search logs for first coach reply tomorrow",
      asrConfidence: 1
    )
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: "P1",
      title: "Search logs for first coach reply",
      date: Date(timeIntervalSince1970: 1_803_484_800),
      confidence: 0.9
    )

    XCTAssertEqual(OperationPolicy.validate(proposal, in: context), .valid(requiresConfirmation: false))
  }

  func testDateOperationsRequireExplicitDate() {
    let session = ReviewSession.previewStageA()
    let context = TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      stagedBuffer: [],
      recentTurns: [],
      utterance: "defer this",
      asrConfidence: 1
    )
    let proposal = OperationProposal(op: .setDeferDate, targetRef: "P1", confidence: 0.9)

    XCTAssertEqual(
      OperationPolicy.validate(proposal, in: context),
      .clarify("Which defer date should I use?")
    )
  }

  private func inboxContext(
    routingDestinations: [LLMRoutingDestinationContext] = [
      LLMRoutingDestinationContext(ref: "D1", id: "p_hotel", name: "Travel admin", kind: .project)
    ]
  ) -> TurnContextEnvelope {
    TurnContextEnvelope(
      stage: .projectWalk,
      subStep: .awaitingDecision,
      progress: ReviewProgress(index: 1, total: 1, reviewed: 0),
      focus: LLMFocusContext(
        project: nil,
        tasks: [
          LLMTaskContext(
            ref: "T1",
            id: "inbox_1",
            name: "hotel receipt",
            flagged: false,
            tags: []
          )
        ],
        obsidianExcerpt: nil
      ),
      routingDestinations: routingDestinations,
      stagedBuffer: [],
      recentTurns: [],
      utterance: "make it search gmail for the hotel receipt under travel admin",
      asrConfidence: 1
    )
  }
}
