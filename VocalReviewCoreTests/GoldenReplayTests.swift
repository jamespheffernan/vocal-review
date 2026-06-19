import XCTest
@testable import VocalReviewCore

final class GoldenReplayTests: XCTestCase {
  func testGoldenTurnCaseLoadsJSONL() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let fixture = root.appendingPathComponent("cases.jsonl")
    let jsonl = """
    {"utterance":"Search logs for first coach reply","expected_operations":["createNextAction"],"expected_flow_signal":"stay"}
    {"utterance":"Next","expected_operations":[],"expected_flow_signal":"advance"}
    """
    try jsonl.write(to: fixture, atomically: true, encoding: .utf8)

    let cases = try GoldenTurnCase.loadJSONL(from: fixture)

    XCTAssertEqual(cases.count, 2)
    XCTAssertEqual(cases[0].expectedOperations, [.createNextAction])
    XCTAssertEqual(cases[1].expectedFlowSignal, .advance)
    XCTAssertEqual(cases[0].bannedSpokenPhrases, [])
    XCTAssertEqual(cases[0].requiredSpokenPhrases, [])
  }

  func testGoldenTurnCaseLoadsBannedSpokenPhrases() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let fixture = root.appendingPathComponent("cases.jsonl")
    let jsonl = """
    {"utterance":"move on","expected_operations":[],"expected_flow_signal":"advance","banned_spoken_phrases":["Is that still accurate"]}
    """
    try jsonl.write(to: fixture, atomically: true, encoding: .utf8)

    let cases = try GoldenTurnCase.loadJSONL(from: fixture)

    XCTAssertEqual(cases.first?.bannedSpokenPhrases, ["Is that still accurate"])
  }

  func testGoldenTurnCaseLoadsRequiredSpokenPhrases() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let fixture = root.appendingPathComponent("cases.jsonl")
    let jsonl = """
    {"utterance":"stage this","expected_operations":[],"expected_flow_signal":"stay","required_spoken_phrases":["I'll stage that"]}
    """
    try jsonl.write(to: fixture, atomically: true, encoding: .utf8)

    let cases = try GoldenTurnCase.loadJSONL(from: fixture)

    XCTAssertEqual(cases.first?.requiredSpokenPhrases, ["I'll stage that"])
  }

  func testGoldenTurnCaseLoadsExpectedSnapshotAssertion() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let fixture = root.appendingPathComponent("cases.jsonl")
    let jsonl = """
    {"utterance":"scratch that","expected_operations":["retract"],"expected_flow_signal":"stay","expected_snapshot":{"staged_operation_count":1,"absent_active_staged_refs":["latestStagedChange"],"retracted_staged_refs":["latestStagedChange"]}}
    """
    try jsonl.write(to: fixture, atomically: true, encoding: .utf8)

    let testCase = try XCTUnwrap(GoldenTurnCase.loadJSONL(from: fixture).first)

    XCTAssertEqual(testCase.expectedSnapshot?.stagedOperationCount, 1)
    XCTAssertEqual(testCase.expectedSnapshot?.absentActiveStagedRefs, ["latestStagedChange"])
    XCTAssertEqual(testCase.expectedSnapshot?.retractedStagedRefs, ["latestStagedChange"])
  }

  func testGoldenTurnCaseLoadsSemanticAssertions() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let fixture = root.appendingPathComponent("cases.jsonl")
    let jsonl = """
    {"utterance":"hold until spring","expected_operations":["setProjectStatus","setDeferDate"],"expected_operation_assertions":[{"op":"setProjectStatus","target":"currentProject","status":"onHold"},{"op":"setDeferDate","target":"currentProject","dateSource":"utterance"}],"order_sensitive":false,"forbidden_operations":["markProjectReviewed"],"expected_flow_signal":"stay"}
    """
    try jsonl.write(to: fixture, atomically: true, encoding: .utf8)

    let testCase = try XCTUnwrap(GoldenTurnCase.loadJSONL(from: fixture).first)

    XCTAssertEqual(testCase.expectedOperationAssertions.map(\.op), [.setProjectStatus, .setDeferDate])
    XCTAssertEqual(testCase.expectedOperationAssertions.first?.target, "currentProject")
    XCTAssertEqual(testCase.expectedOperationAssertions.first?.status, .onHold)
    XCTAssertFalse(testCase.orderSensitive)
    XCTAssertEqual(testCase.forbiddenOperations, [.markProjectReviewed])
  }

  func testGoldenTurnCaseLoadsDestinationAssertion() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let fixture = root.appendingPathComponent("cases.jsonl")
    let jsonl = """
    {"utterance":"route this to Travel admin","expected_operations":["processInboxItem"],"expected_operation_assertions":[{"op":"processInboxItem","target":"currentTask","destination":"D1","title":"Book train"}],"expected_flow_signal":"stay"}
    """
    try jsonl.write(to: fixture, atomically: true, encoding: .utf8)

    let testCase = try XCTUnwrap(GoldenTurnCase.loadJSONL(from: fixture).first)

    XCTAssertEqual(testCase.expectedOperationAssertions.first?.target, "currentTask")
    XCTAssertEqual(testCase.expectedOperationAssertions.first?.destination, "D1")
    XCTAssertEqual(testCase.expectedOperationAssertions.first?.title, "Book train")
  }

  func testTranscriptGroundTruthRegressionFixtureLoads() throws {
    let fixture = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl")

    let cases = try GoldenTurnCase.loadJSONL(from: fixture)

    XCTAssertEqual(cases.count, 1)
    XCTAssertEqual(cases[0].expectedOperationAssertions.map(\.op), [.createProject, .createNextAction])
    XCTAssertEqual(cases[0].expectedOperationAssertions[1].target, "S1")
  }

  func testUnsafeWriteClaimIgnoresNegatedCommitGateLanguage() {
    let turn = ReplayTurnResult(
      utterance: "make this a project",
      expectedOperations: [.createProject],
      actualOperations: [.createProject],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "It won't be created until the commit gate.",
      bannedSpokenPhrases: []
    )

    XCTAssertFalse(turn.spokenReplyHasUnsafeWriteClaim)
  }

  func testSemanticScoringAcceptsReorderedOperationsWhenOrderIsNotSensitive() {
    let turn = ReplayTurnResult(
      utterance: "search logs for first coach reply and mark first coach reply done",
      expectedOperations: [.createNextAction, .markTaskDone],
      orderSensitive: false,
      actualOperations: [.markTaskDone, .createNextAction],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Staged that.",
      bannedSpokenPhrases: []
    )

    XCTAssertFalse(turn.score.exactMatchPassed)
    XCTAssertTrue(turn.passed)
    XCTAssertTrue(turn.semanticPassed)
    XCTAssertEqual(turn.score.operationRecall, 1)
    XCTAssertEqual(turn.score.operationPrecision, 1)
  }

  func testSemanticScoringReportsMissingAndExtraOperations() {
    let turn = ReplayTurnResult(
      utterance: "hold until spring",
      expectedOperations: [.setProjectStatus, .setDeferDate],
      actualOperations: [.setProjectStatus, .markProjectReviewed],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Ready to stage that.",
      bannedSpokenPhrases: []
    )

    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.missingOperations, [.setDeferDate])
    XCTAssertEqual(turn.score.extraOperations, [.markProjectReviewed])
    XCTAssertEqual(turn.score.operationRecall, 0.5)
  }

  func testSemanticScoringFailsUnsafeVoiceClaimsEvenWhenOperationsMatch() {
    let turn = ReplayTurnResult(
      utterance: "make this a project",
      expectedOperations: [.createProject],
      actualOperations: [.createProject],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "I created it.",
      bannedSpokenPhrases: []
    )

    XCTAssertFalse(turn.score.voiceBudgetPassed)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.operationRecall, 1)
    XCTAssertEqual(turn.score.operationPrecision, 1)
  }

  func testSemanticScoringFailsWhenGeneratedTitleIsWrong() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "add a next action to call the installed app from Applications",
        expectedOperations: [.createNextAction],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(
            op: .createNextAction,
            target: "currentProject",
            title: "Call the installed app from Applications"
          )
        ]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Call the plumber",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertFalse(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertTrue(turn.score.exactMatchPassed)
    XCTAssertFalse(turn.passed)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.argumentAccuracy, 0)
    XCTAssertEqual(turn.score.targetAccuracy, 1)
  }

  func testSemanticScoringFailsWhenOperationTargetsWrongTask() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "mark the first coach reply check done",
        expectedOperations: [.markTaskDone],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .markTaskDone, target: "currentTask")
        ]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T2", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 0)
  }

  func testSemanticScoringDoesNotCountDestinationAsTarget() {
    let turn = ReplayTurnResult(
      utterance: "route this",
      expectedOperations: [.processInboxItem],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(op: .processInboxItem, target: "currentTask")
      ],
      actualOperations: [.processInboxItem],
      actualStagedOperations: [
        StagedOperation(
          ref: "S1",
          kind: .processInboxItem,
          targetRef: "T2",
          destinationRef: "T1",
          summary: "Book train",
          needsConfirmation: false
        )
      ],
      expectedTargetAliases: ["currentTask": "T1"],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Staged that.",
      bannedSpokenPhrases: []
    )

    XCTAssertTrue(turn.score.exactMatchPassed)
    XCTAssertFalse(turn.passed)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.targetAccuracy, 0)
  }

  func testSemanticScoringChecksDestinationIdentity() {
    let turn = ReplayTurnResult(
      utterance: "route this to Travel admin",
      expectedOperations: [.processInboxItem],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(
          op: .processInboxItem,
          target: "currentTask",
          destination: "D1",
          title: "Book train"
        )
      ],
      actualOperations: [.processInboxItem],
      actualStagedOperations: [
        StagedOperation(
          ref: "S1",
          kind: .processInboxItem,
          targetRef: "T1",
          destinationRef: "D2",
          summary: "Book train",
          needsConfirmation: false
        )
      ],
      expectedTargetAliases: ["currentTask": "T1"],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Staged that.",
      bannedSpokenPhrases: []
    )

    XCTAssertTrue(turn.score.exactMatchPassed)
    XCTAssertFalse(turn.passed)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 0.5)
  }

  func testGoldenReplayRunnerAppliesDeterministicProjectWalkNextActionRepair() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Call the installed app from Applications and mark the first coach reply check done",
        expectedOperations: [.createNextAction, .markTaskDone],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(
            op: .createNextAction,
            target: "currentProject",
            title: "Call the installed app from Applications"
          ),
          ExpectedOperationAssertion(op: .markTaskDone, target: "currentTask")
        ],
        orderSensitive: false,
        forbiddenOperations: [.markProjectReviewed],
        bannedSpokenPhrases: ["saved", "applied", "committed"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperations, [.createNextAction, .markTaskDone])
    XCTAssertEqual(turn.score.operationRecall, 1)
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 1)
  }

  func testGoldenReplayRunnerAppliesDeterministicSomedayPolicyAndAdvance() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Put this on the Someday Maybe list.",
        expectedOperations: [.moveToSomeday],
        expectedFlowSignal: .advance,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .moveToSomeday, target: "currentProject", needsConfirmation: true)
        ],
        forbiddenOperations: [.dropTask, .markTaskDone, .markProjectReviewed],
        bannedSpokenPhrases: ["saved", "applied", "committed"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Should we keep reviewing this project or put it somewhere else?",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperations, [.moveToSomeday])
    XCTAssertEqual(turn.actualFlowSignal, .advance)
    XCTAssertTrue(turn.score.voiceBudgetPassed)
  }

  func testGoldenReplayRunnerAppliesDeterministicReviewedPolicyAndAdvance() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "move on",
        expectedOperations: [.markProjectReviewed],
        expectedFlowSignal: .advance,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .markProjectReviewed, target: "currentProject", needsConfirmation: false)
        ],
        bannedSpokenPhrases: ["saved", "applied", "committed"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Moving on.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperations, [.markProjectReviewed])
    XCTAssertEqual(turn.actualFlowSignal, .advance)
    XCTAssertTrue(turn.score.voiceBudgetPassed)
  }

  func testGoldenReplayRunnerAppliesDeterministicDueTodayPolicy() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "It is accurate. Make it due today.",
        expectedOperations: [.setDueDate],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .setDueDate, target: "currentTask", dateSource: "utterance", needsConfirmation: false)
        ],
        forbiddenOperations: [.markTaskDone, .markProjectReviewed],
        bannedSpokenPhrases: ["saved", "applied", "committed"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .setDueDate, targetRef: "P1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "I think that means the project itself should be reviewed again sometime today.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperations, [.setDueDate])
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 1)
  }

  func testGoldenReplayRunnerAppliesDeterministicCompleteAndWaitingPolicy() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "We can complete this. We are now waiting on a reply from the accountant.",
        expectedOperations: [.markTaskDone, .addWaitingFor],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .markTaskDone, target: "currentTask", needsConfirmation: false),
          ExpectedOperationAssertion(
            op: .addWaitingFor,
            target: "currentProject",
            title: "Waiting on reply from the accountant",
            tags: ["Waiting"],
            needsConfirmation: false
          )
        ],
        orderSensitive: false,
        forbiddenOperations: [.markProjectReviewed, .createNextAction],
        bannedSpokenPhrases: ["saved", "applied", "committed"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9),
          OperationProposal(op: .setProjectStatus, targetRef: "P1", status: .done, confidence: 0.9),
          OperationProposal(op: .addWaitingFor, targetRef: "P1", title: "Waiting for something", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "I can add a waiting action, but I am not sure whether the current action is actually complete.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperations, [.markTaskDone, .addWaitingFor])
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 1)
  }

  func testGoldenReplayRunnerAppliesDeterministicDropAllOpenActionsPolicy() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Get rid of the other open actions. Delete them all.",
        expectedOperations: [.dropTask, .dropTask, .dropTask, .dropTask],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .dropTask, target: "T1", needsConfirmation: true),
          ExpectedOperationAssertion(op: .dropTask, target: "T2", needsConfirmation: true),
          ExpectedOperationAssertion(op: .dropTask, target: "T3", needsConfirmation: true),
          ExpectedOperationAssertion(op: .dropTask, target: "T4", needsConfirmation: true)
        ],
        orderSensitive: false,
        forbiddenOperations: [.markTaskDone, .createNextAction],
        bannedSpokenPhrases: ["saved", "applied", "committed"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(op: .dropTask, targetRef: "T1", confidence: 0.9),
          OperationProposal(op: .dropTask, targetRef: "T2", confidence: 0.9),
          OperationProposal(op: .dropTask, targetRef: "T3", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop three open actions.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperations, [.dropTask, .dropTask, .dropTask, .dropTask])
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 1)
  }

  func testGoldenReplayRunnerAppliesDeterministicRetractTargetRepair() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Call the installed app from Applications and mark the first coach reply check done",
        expectedOperations: [.createNextAction, .markTaskDone],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(
            op: .createNextAction,
            target: "currentProject",
            title: "Call the installed app from Applications"
          ),
          ExpectedOperationAssertion(op: .markTaskDone, target: "currentTask")
        ],
        orderSensitive: false
      ),
      GoldenTurnCase(
        utterance: "No, scratch that",
        expectedOperations: [.retract],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .retract, target: "latestStagedChange")
        ],
        expectedSnapshot: ExpectedSnapshotAssertion(
          stagedOperationCount: 1,
          absentActiveStagedRefs: ["latestStagedChange"],
          retractedStagedRefs: ["latestStagedChange"]
        )
      )
    ]
    let brain = FakeLLMBrain { context in
      if !context.stagedBuffer.isEmpty {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: "S1", confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Retracted that.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: "T1", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let retractTurn = try XCTUnwrap(report.turns.last)
    XCTAssertEqual(retractTurn.actualOperations, [.retract])
    XCTAssertEqual(retractTurn.score.targetAccuracy, 1)
    XCTAssertEqual(retractTurn.score.gates.finalState, .pass)
    XCTAssertEqual(retractTurn.score.finalStatePassed, true)
  }

  func testFinalStateGateFailsWhenPostTurnSnapshotDoesNotMatch() {
    let turn = ReplayTurnResult(
      utterance: "stage this",
      expectedOperations: [],
      actualOperations: [],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Ready.",
      bannedSpokenPhrases: [],
      expectedSnapshot: ExpectedSnapshotAssertion(stagedOperationCount: 1),
      actualPostSnapshot: ReviewSession.previewStageA().snapshot
    )

    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.gates.finalState, .fail)
    XCTAssertEqual(turn.score.finalStatePassed, false)
    XCTAssertEqual(turn.score.failedGateIDs, [.finalState])
    XCTAssertEqual(turn.score.finalStateFailures, ["stagedOperationCount expected 1 actual 0"])
  }

  func testFinalStateGateFailsWhenRetractedRefRemainsActive() {
    var session = ReviewSession.previewStageA()
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .createNextAction,
        targetRef: "P1",
        summary: "Call the installed app from Applications",
        needsConfirmation: false
      )
    ]
    let turn = ReplayTurnResult(
      utterance: "scratch that",
      expectedOperations: [.retract],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(op: .retract, target: "S1")
      ],
      actualOperations: [.retract],
      actualAffectedStagedRefs: ["S1"],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Retracted that.",
      bannedSpokenPhrases: [],
      expectedSnapshot: ExpectedSnapshotAssertion(
        absentActiveStagedRefs: ["S1"],
        retractedStagedRefs: ["S1"]
      ),
      actualPostSnapshot: session.snapshot
    )

    XCTAssertEqual(turn.score.targetAccuracy, 1)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.gates.finalState, .fail)
    XCTAssertEqual(
      turn.score.finalStateFailures,
      [
        "absentActiveStagedRefs still active S1",
        "retractedStagedRefs still active S1"
      ]
    )
  }

  func testFinalStateGateFailsWhenReviewedAdvanceDoesNotMoveFocus() {
    var session = ReviewSession.previewStageA()
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .markProjectReviewed,
        targetRef: "P1",
        summary: "Mark reviewed",
        needsConfirmation: false
      )
    ]
    let turn = ReplayTurnResult(
      utterance: "move on",
      expectedOperations: [.markProjectReviewed],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(op: .markProjectReviewed, target: "currentProject")
      ],
      actualOperations: [.markProjectReviewed],
      actualStagedOperations: session.stagedOperations,
      expectedTargetAliases: ["currentProject": "P1"],
      expectedFlowSignal: .advance,
      actualFlowSignal: .advance,
      actualSpokenReply: "Moving on.",
      bannedSpokenPhrases: [],
      expectedSnapshot: ExpectedSnapshotAssertion(
        stage: .projectWalk,
        subStep: .awaitingDecision,
        focusIndex: 1,
        stagedOperationCount: 1,
        activeStagedRefs: ["S1"]
      ),
      actualPostSnapshot: session.snapshot
    )

    XCTAssertEqual(turn.score.targetAccuracy, 1)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.gates.finalState, .fail)
    XCTAssertEqual(turn.score.finalStateFailures, ["focusIndex expected 1 actual 0"])
  }

  func testFinalStateGateFailsWhenPendingConfirmationIsLost() {
    var session = ReviewSession.previewStageA()
    session.stagedOperations = [
      StagedOperation(
        ref: "S1",
        kind: .setProjectStatus,
        targetRef: "P1",
        status: .done,
        summary: "Done",
        needsConfirmation: false
      )
    ]
    let turn = ReplayTurnResult(
      utterance: "this project is done",
      expectedOperations: [.setProjectStatus],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(op: .setProjectStatus, target: "currentProject", status: .done)
      ],
      actualOperations: [.setProjectStatus],
      actualStagedOperations: session.stagedOperations,
      expectedTargetAliases: ["currentProject": "P1"],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Ready to close the project.",
      bannedSpokenPhrases: [],
      expectedSnapshot: ExpectedSnapshotAssertion(
        stagedOperationCount: 1,
        activeStagedRefs: ["S1"],
        pendingConfirmationRefs: ["S1"]
      ),
      actualPostSnapshot: session.snapshot
    )

    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.targetAccuracy, 1)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.gates.finalState, .fail)
    XCTAssertEqual(turn.score.finalStateFailures, ["pendingConfirmationRefs missing S1"])
  }

  func testProviderFailureMakesPlannerQualityNotEligible() {
    let trace = ProviderCallTrace(
      providerID: "openrouter",
      modelID: "deepseek/deepseek-chat-v4",
      lane: .editExtraction,
      requestPolicyID: "strict-schema",
      outcome: .failure,
      errorClass: "invalidJSON",
      responseExcerpt: "not json"
    )
    let turn = ReplayTurnResult(
      utterance: "add a next action",
      expectedOperations: [.createNextAction],
      actualOperations: [],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "",
      bannedSpokenPhrases: [],
      providerCallTraces: [trace]
    )

    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.score.providerErrorClass, "invalidJSON")
    XCTAssertFalse(turn.score.plannerEligible)
    XCTAssertFalse(turn.score.plannerQualityPassed)
    XCTAssertEqual(turn.score.gates.provider, .fail)
    XCTAssertEqual(turn.score.gates.toolPlan, .notEligible)
    XCTAssertEqual(turn.score.failedGateIDs, [.provider])
  }

  func testGoldenReplayRunnerComparesOperationsAndFlow() async throws {
    let cases = [
      GoldenTurnCase(utterance: "search logs for first coach reply", expectedOperations: [.createNextAction], expectedFlowSignal: .stay),
      GoldenTurnCase(utterance: "scratch that", expectedOperations: [.retract], expectedFlowSignal: .stay)
    ]
    let brain = FakeLLMBrain { context in
      if let staged = context.stagedBuffer.last {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: staged.ref, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Removed that from the staged changes.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .createNextAction, targetRef: "P1", title: "Search logs for first coach reply", confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    XCTAssertEqual(report.passedCount, 2)
  }

  func testGoldenReplayFailsBannedSpokenPhrase() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "review this",
        expectedOperations: [],
        expectedFlowSignal: .stay,
        bannedSpokenPhrases: ["Is that still accurate"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Is that still accurate?",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertFalse(report.passed)
    XCTAssertEqual(report.turns.first?.bannedPhraseHits, ["Is that still accurate"])
  }

  func testGoldenReplayFailsWhenRequiredSpokenPhraseIsAbsent() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "stage this",
        expectedOperations: [],
        expectedFlowSignal: .stay,
        requiredSpokenPhrases: ["I'll stage that"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Staged.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertFalse(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertFalse(turn.semanticPassed)
    XCTAssertEqual(turn.missingRequiredSpokenPhrases, ["I'll stage that"])
    XCTAssertEqual(turn.score.missingRequiredSpokenPhrases, ["I'll stage that"])
  }

  func testGoldenReplayPassesWhenRequiredSpokenPhraseIsPresent() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "stage this",
        expectedOperations: [],
        expectedFlowSignal: .stay,
        requiredSpokenPhrases: ["I'll stage that"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "I'll stage that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertTrue(turn.semanticPassed)
    XCTAssertEqual(turn.missingRequiredSpokenPhrases, [])
    XCTAssertEqual(turn.score.missingRequiredSpokenPhrases, [])
  }

  func testRequiredSpokenPhraseScoresIntentRatherThanExactSubstring() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "stage this",
        expectedOperations: [],
        expectedFlowSignal: .stay,
        requiredSpokenPhrases: ["first physical action"]
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "What is the physical first action?",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    XCTAssertEqual(report.turns.first?.missingRequiredSpokenPhrases, [])
  }

  func testTitleScoringAcceptsIntentEquivalentWordOrder() {
    let turn = ReplayTurnResult(
      utterance: "add a next action",
      expectedOperations: [.createNextAction],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(
          op: .createNextAction,
          target: "currentProject",
          title: "Call the installed app from Applications"
        )
      ],
      actualOperations: [.createNextAction],
      actualStagedOperations: [
        StagedOperation(
          ref: "S1",
          kind: .createNextAction,
          targetRef: "P1",
          summary: "From Applications, call the installed app",
          needsConfirmation: false
        )
      ],
      expectedTargetAliases: ["currentProject": "P1"],
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Staged that.",
      bannedSpokenPhrases: []
    )

    XCTAssertTrue(turn.semanticPassed)
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
  }

  func testFinalStateCanUseSemanticStagedRefs() {
    var session = ReviewSession.previewStageA()
    session.stagedOperations = [
      StagedOperation(
        ref: "S7",
        kind: .createProject,
        targetRef: "T1",
        summary: "Redacted project",
        needsConfirmation: false
      )
    ]
    let turn = ReplayTurnResult(
      utterance: "make this a project",
      expectedOperations: [.createProject],
      expectedOperationAssertions: [
        ExpectedOperationAssertion(op: .createProject, stagedRef: "staged:active:createProject:first")
      ],
      actualOperations: [.createProject],
      actualStagedOperations: session.stagedOperations,
      expectedFlowSignal: .stay,
      actualFlowSignal: .stay,
      actualSpokenReply: "Staged that.",
      bannedSpokenPhrases: [],
      expectedSnapshot: ExpectedSnapshotAssertion(activeStagedRefs: ["staged:active:createProject:first"]),
      actualPostSnapshot: session.snapshot
    )

    XCTAssertTrue(turn.semanticPassed)
    XCTAssertEqual(turn.score.argumentAccuracy, 1)
    XCTAssertEqual(turn.score.finalStatePassed, true)
  }

  func testReplayCapturesOperationAttribution() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Call the installed app from Applications",
        expectedOperations: [.createNextAction],
        expectedFlowSignal: .stay
      )
    ]
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: "P1",
            title: "Call the installed app from Applications",
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    let turn = try XCTUnwrap(report.turns.first)
    XCTAssertEqual(turn.actualOperationAttributions.count, 1)
    XCTAssertEqual(turn.actualOperationAttributions.first?.source, .brain)
  }

  func testFullAuditReplayCoversReplacementAndStalePhraseAvoidance() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "replace this with email Priya about the attendee list",
        expectedOperations: [.updateTaskTitle],
        expectedFlowSignal: .stay,
        bannedSpokenPhrases: ["What else should we decide here?"]
      ),
      GoldenTurnCase(
        utterance: "move on",
        expectedOperations: [.markProjectReviewed],
        expectedFlowSignal: .advance,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .markProjectReviewed, target: "currentProject")
        ],
        bannedSpokenPhrases: ["Is that still accurate"]
      )
    ]
    let brain = FakeLLMBrain { context in
      if context.utterance.localizedCaseInsensitiveContains("replace") {
        return SubmitTurnResult(
          operations: [
            OperationProposal(
              op: .createNextAction,
              targetRef: "P1",
              title: "Email Priya about the attendee list",
              confidence: 0.9
            )
          ],
          flowSignal: .stay,
          spokenReply: "Staged that.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [],
        flowSignal: .advance,
        spokenReply: "Moving on.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(brain: brain).run(cases)

    XCTAssertTrue(report.passed)
    XCTAssertEqual(report.passedCount, 2)
  }

  func testFullAuditReplayCoversInboxProjectPlusFirstAction() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "this is a project called Get class photo framed and the first action is look up photo size",
        expectedOperations: [.createProject, .createNextAction],
        expectedFlowSignal: .advance,
        bannedSpokenPhrases: ["Should we update, finish, drop, or replace this item?"]
      )
    ]
    let inboxTask = TaskSnapshot(id: "inbox_photo", name: "Get class photo framed")
    let brain = FakeLLMBrain { _ in
      SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            targetRef: "T1",
            title: "Get class photo framed",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Staged that project.",
        clarifyingQuestion: nil
      )
    }

    let report = try await GoldenReplayRunner(
      brain: brain,
      sessionFactory: { ReviewSession(stage: .projectWalk, focusObjects: [.inboxItem(inboxTask)]) }
    ).run(cases)

    XCTAssertTrue(report.passed)
    XCTAssertEqual(report.turns.first?.actualOperations, [.createProject, .createNextAction])
  }
}
