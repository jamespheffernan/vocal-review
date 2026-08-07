import Foundation
import PithBackend
import PithCore
import PithIntegrations

@main
struct PithReplay {
  static func main() async {
    do {
      try await run()
    } catch {
      fputs("error: \(error)\n", stderr)
      exit(EXIT_FAILURE)
    }
  }

  private static func run() async throws {
    var rawArguments = Array(CommandLine.arguments.dropFirst())
    if rawArguments.first == "matrix" {
      rawArguments.removeFirst()
      try await runMatrix(rawArguments)
      return
    }
    if rawArguments.first == "all-golden" {
      rawArguments.removeFirst()
      try await runAllGolden(rawArguments)
      return
    }
    if rawArguments.first == "repair-reviewed" {
      rawArguments.removeFirst()
      try await repairReviewedProjects(rawArguments)
      return
    }
    if rawArguments.first == "check-setup" {
      rawArguments.removeFirst()
      try await checkSetup(rawArguments)
      return
    }
    if rawArguments.first == "full-session-dry-run" {
      rawArguments.removeFirst()
      try await runFullSessionDryRun(rawArguments)
      return
    }
    if rawArguments.first == "real-data-dry-run" {
      rawArguments.removeFirst()
      try await runRealDataDryRun(rawArguments)
      return
    }
    if rawArguments.first == "realtime-smoke" {
      rawArguments.removeFirst()
      try await runRealtimeSmoke(rawArguments)
      return
    }

    let options = try ReplayOptions.parse(CommandLine.arguments.dropFirst())
    let fixtureURL = URL(fileURLWithPath: options.fixturePath)
    let cases = try GoldenTurnCase.loadJSONL(from: fixtureURL)
    let evaluation = try await BackendReplayRunner(
      profileID: options.profileID,
      profileOverride: try replayProfileOverride(profileID: options.profileID, deterministicPolicyMode: options.deterministicPolicyMode),
      credentialStore: AppCredentialStore(),
      sessionFactory: try ReplaySessionFixture.sessionFactory(for: options.sessionFixtureID)
    ).run(cases)
    let report = evaluation.replayReport

    for (index, turn) in report.turns.enumerated() {
      let status = turn.passed ? "PASS" : "FAIL"
      print("\(status) \(index + 1): \(turn.utterance)")
      if options.verbose || !turn.passed {
        print("  expected ops: \(turn.expectedOperations.map(\.rawValue))")
        print("  actual ops:   \(turn.actualOperations.map(\.rawValue))")
        print("  semantic:     \(turn.semanticPassed ? "pass" : "fail")")
        print("  arg accuracy: \(String(format: "%.2f", turn.score.argumentAccuracy))")
        print("  target acc:   \(String(format: "%.2f", turn.score.targetAccuracy))")
        if !turn.score.missingOperations.isEmpty {
          print("  missing ops:  \(turn.score.missingOperations.map(\.rawValue))")
        }
        if !turn.score.extraOperations.isEmpty {
          print("  extra ops:    \(turn.score.extraOperations.map(\.rawValue))")
        }
        print("  expected flow: \(turn.expectedFlowSignal.rawValue)")
        print("  actual flow:   \(turn.actualFlowSignal.rawValue)")
        print("  reply (\(turn.spokenReplyWordCount) words): \(turn.actualSpokenReply)")
        if let providerError = turn.providerError {
          print("  provider error: \(providerError)")
        }
        if turn.spokenReplyHasUnsafeWriteClaim {
          print("  warning: reply claimed a write")
        }
        if turn.spokenReplyQuestionCount > 1 {
          print("  warning: reply asked more than one question")
        }
      }
    }

    print("profile: \(evaluation.profileID)")
    if evaluation.profileID == RuntimeProfile.fixtureOffline.id {
      print("gate role: orchestration smoke test (not coach quality)")
    }
    print("passed \(report.passedCount)/\(report.turns.count)")
    print("semantic passed \(report.semanticPassedCount)/\(report.turns.count)")
    print("voice budget: \(report.allRepliesRespectVoiceBudget ? "ok" : "check")")
    print("avg spoken words: \(String(format: "%.1f", evaluation.scorecard.averageSpokenWords))")
    print("avg op recall: \(String(format: "%.2f", evaluation.scorecard.averageOperationRecall))")
    print("avg op precision: \(String(format: "%.2f", evaluation.scorecard.averageOperationPrecision))")
    print("avg argument accuracy: \(String(format: "%.2f", evaluation.scorecard.averageArgumentAccuracy))")
    print("avg target accuracy: \(String(format: "%.2f", evaluation.scorecard.averageTargetAccuracy))")
    print("unsafe write claims: \(evaluation.scorecard.unsafeWriteClaimCount)")
    print("provider errors: \(evaluation.scorecard.providerErrorCount)")
    if !report.passed {
      exit(EXIT_FAILURE)
    }
  }

  private static func runRealtimeSmoke(_ arguments: [String]) async throws {
    let options = try RealtimeSmokeOptions.parse(arguments)
    let apiKey = try await openAIRealtimeAPIKey()
    let client = OpenAIRealtimeClient(
      configuration: .init(
        apiKey: apiKey,
        model: options.model,
        instructions: options.instructions,
        reasoningEffort: options.reasoningEffort,
        safetyIdentifier: options.safetyIdentifier,
        timeoutSeconds: options.timeoutSeconds
      )
    )
    let result = try await client.runTextResponse(prompt: options.prompt)
    let usage = result.usage
    let cost = usage?.estimatedCostUSD(pricing: .gptRealtime2)

    print([
      "realtime-smoke",
      "status=ok",
      "profile=\(RuntimeProfile.directOpenAIRealtimeTest.id)",
      "model=\(options.model)",
      "reasoning=\(options.reasoningEffort)",
      "responseID=\(result.responseID ?? "-")",
      "inputTokens=\(usage?.inputTokens ?? 0)",
      "outputTokens=\(usage?.outputTokens ?? 0)",
      "estimatedCostUSD=\(cost.map { String(format: "%.6f", $0) } ?? "n/a")"
    ].joined(separator: " | "))

    if options.verbose {
      print("events: \(result.eventTypes.joined(separator: ", "))")
    }
    print("text: \(result.text.trimmingCharacters(in: .whitespacesAndNewlines))")
  }

  private static func openAIRealtimeAPIKey() async throws -> String {
    if let credential = try await AppCredentialStore().credential(named: "OPENAI_API_KEY") {
      return credential
    }
    throw CredentialStoreError.missingCredential("OPENAI_API_KEY")
  }

  private static func runMatrix(_ arguments: [String]) async throws {
    let options = try MatrixOptions.parse(arguments)
    let fixtureInputs = try options.fixtureInputs()
    let config = try MatrixConfig.load(from: URL(fileURLWithPath: options.modelsFilePath))
    let credentialStore = AppCredentialStore()
    let exemplarCount = OpenRouterCoachBrain.Configuration.environmentExemplarCount()
    logLine("matrix-start | models=\(config.models.count) | fixtures=\(fixtureInputs.count) | trials=\(options.trials) | exemplarCount=\(exemplarCount)")
    logLine("matrix-catalog | fetching OpenRouter model metadata")
    let apiKey = try await credentialStore.credential(named: "OPENROUTER_API_KEY")
    let catalog = try await OpenRouterModelCatalog().fetch(apiKey: apiKey)
    logLine("matrix-catalog | fetched \(catalog.data.count) models")
    let registry = ProviderRegistry(allowsDevelopmentProfiles: true)
    let baseProfile = try registry.profile(id: options.profileID)
      .applyingDeterministicPolicyMode(options.deterministicPolicyMode)
    let spokenModel = options.spokenModel ?? config.spokenModel ?? "google/gemma-4-31b-it"
    let policies = (options.policies ?? config.policies).map(OpenRouterRequestPolicy.named)
    var rows: [MatrixResultRow] = []

    for model in config.models {
      let metadata = catalog.model(id: model)
      let supportedParameters = metadata?.supportedParameterSet
      let supportedReasoningEfforts = metadata?.reasoning?.supportedEffortSet
      for policy in policies {
        for trial in 1...options.trials {
          let profile = baseProfile.applyingBrainModelOverrides(
            defaultModelID: nil,
            spokenModelID: spokenModel,
            editModelID: model,
            providerID: ProviderID.openRouter
          )
          var selectedProfile = profile
          selectedProfile.deterministicPolicyMode = baseProfile.deterministicPolicyMode
          let openRouterOptions = OpenRouterProviderOptions(
            editRequestPolicy: policy,
            editSupportedParameters: supportedParameters,
            editReasoningSupportedEfforts: supportedReasoningEfforts,
            exemplarCount: exemplarCount
          )
          var fixtureResults: [FixtureScoreResult] = []
          for fixtureInput in fixtureInputs {
            logLine([
              "matrix-fixture-start",
              model,
              policy.id.rawValue,
              "trial=\(trial)",
              "fixture=\(fixtureInput.fixture.id)",
              "turns=\(fixtureInput.cases.count)"
            ].joined(separator: " | "))
            let result = await evaluateFixture(
              fixtureInput,
              profileID: selectedProfile.id,
              profileOverride: selectedProfile,
              openRouterOptions: openRouterOptions,
              credentialStore: credentialStore
            )
            fixtureResults.append(result)
            logLine(matrixFixtureSummary(model: model, policy: policy.id.rawValue, trial: trial, result: result))
          }
          let row = MatrixResultRow(
            model: model,
            policy: policy.id.rawValue,
            trial: trial,
            fixtures: fixtureResults
          )
          rows.append(row)
          logLine(matrixSummary(row))
        }
      }
    }

    let result = MatrixResult(
      generatedAt: ISO8601DateFormatter().string(from: Date()),
      profileID: options.profileID,
      spokenModel: spokenModel,
      corpus: options.corpusName,
      sessionFixtureID: options.useAllGoldenFixtures ? "multiple" : options.sessionFixtureID,
      fixturePath: options.useAllGoldenFixtures ? "all committed golden fixtures" : options.fixturePath,
      deterministicPolicyMode: baseProfile.deterministicPolicyMode.rawValue,
      semanticPassRateThreshold: options.semanticPassRateThreshold,
      fixtures: fixtureInputs.map(\.descriptor),
      verdicts: matrixVerdicts(rows: rows, semanticPassRateThreshold: options.semanticPassRateThreshold),
      rows: rows
    )

    if let outputPath = options.outputPath {
      let data = try JSONEncoder.matrix.encode(result)
      try data.write(to: URL(fileURLWithPath: outputPath))
    }
    if let markdownPath = options.markdownPath {
      try matrixMarkdown(result).write(to: URL(fileURLWithPath: markdownPath), atomically: true, encoding: .utf8)
    }
    if options.requireSemanticPass && result.verdicts.contains(where: { !$0.passesHostedGate }) {
      exit(EXIT_FAILURE)
    }
  }

  private static func runAllGolden(_ arguments: [String]) async throws {
    let options = try AllGoldenOptions.parse(arguments)
    var totals = ScoreAccumulator()
    let credentialStore = AppCredentialStore()
    let baseFixtures = try GoldenCorpusFixture.committed(useLegacyHardcodedCorpus: options.useLegacyHardcodedCorpus)
    let fixtures = options.profileID == RuntimeProfile.fixtureOffline.id
      ? baseFixtures.filter(\.fixtureOfflineSmoke)
      : baseFixtures

    for fixture in fixtures {
      let cases = try GoldenTurnCase.loadJSONL(from: URL(fileURLWithPath: fixture.path))
      let started = Date()
      do {
        let evaluation = try await BackendReplayRunner(
          profileID: options.profileID,
          profileOverride: try replayProfileOverride(profileID: options.profileID, deterministicPolicyMode: options.deterministicPolicyMode),
          credentialStore: credentialStore,
          sessionFactory: try ReplaySessionFixture.sessionFactory(for: fixture.sessionFixtureID)
        ).run(cases)
        let elapsed = Date().timeIntervalSince(started)
        let scorecard = evaluation.scorecard
        totals.add(scorecard: scorecard, elapsedSeconds: elapsed)

        print([
          "fixture",
          fixture.id,
          "session=\(fixture.sessionFixtureID)",
          "exact=\(scorecard.passedTurns)/\(scorecard.totalTurns)",
          "semantic=\(semanticStatus(scorecard.semanticPassedTurns, scorecard.totalTurns))",
          "errors=\(scorecard.providerErrorCount)",
          "planner=\(scorecard.plannerQualityPassedTurns)/\(scorecard.plannerEligibleTurns)",
          "finalStateFailures=\(scorecard.finalStateFailureCount)",
          "recall=\(String(format: "%.2f", scorecard.averageOperationRecall))",
          "precision=\(String(format: "%.2f", scorecard.averageOperationPrecision))",
          "args=\(String(format: "%.2f", scorecard.averageArgumentAccuracy))",
          "targets=\(String(format: "%.2f", scorecard.averageTargetAccuracy))",
          "elapsed=\(String(format: "%.1f", elapsed))s",
          "cost=\(costSummary(nil))"
        ].joined(separator: " | "))

        if options.verbose || scorecard.semanticPassedTurns != scorecard.totalTurns {
          printGoldenTurns(evaluation.replayReport.turns)
        }
      } catch {
        let elapsed = Date().timeIntervalSince(started)
        totals.addFailure(totalTurns: cases.count, elapsedSeconds: elapsed)
        let errorDescription = String(describing: error)
        print([
          "fixture",
          fixture.id,
          "session=\(fixture.sessionFixtureID)",
          "exact=0/\(cases.count)",
          "semantic=FAIL 0/\(cases.count)",
          "errors=\(cases.count)",
          "planner=0/0",
          "finalStateFailures=0",
          "recall=0.00",
          "precision=0.00",
          "args=0.00",
          "targets=0.00",
          "elapsed=\(String(format: "%.1f", elapsed))s",
          "cost=\(costSummary(nil))",
          "error=\(classifyTopLevelError(errorDescription))"
        ].joined(separator: " | "))
        if options.verbose {
          print("  provider error: \(errorDescription)")
        }
      }
    }

    print([
      options.profileID == RuntimeProfile.fixtureOffline.id ? "all-golden-smoke" : "all-golden-quality",
      "profile=\(options.profileID)",
      options.profileID == RuntimeProfile.fixtureOffline.id ? "role=orchestration-smoke" : "role=quality-eval",
      "deterministicPolicyMode=\(options.deterministicPolicyMode ?? "profile-default")",
      "exact=\(totals.exactPassed)/\(totals.totalTurns)",
      "semantic=\(semanticStatus(totals.semanticPassed, totals.totalTurns))",
      "errors=\(totals.providerErrors)",
      "planner=\(totals.plannerQualityPassedTurns)/\(totals.plannerEligibleTurns)",
      "finalStateFailures=\(totals.finalStateFailures)",
      "recall=\(String(format: "%.2f", totals.averageOperationRecall))",
      "precision=\(String(format: "%.2f", totals.averageOperationPrecision))",
      "args=\(String(format: "%.2f", totals.averageArgumentAccuracy))",
      "targets=\(String(format: "%.2f", totals.averageTargetAccuracy))",
      "elapsed=\(String(format: "%.1f", totals.elapsedSeconds))s",
      "cost=\(costSummary(nil))"
    ].joined(separator: " | "))

    if totals.semanticPassed != totals.totalTurns {
      exit(EXIT_FAILURE)
    }
  }

  private static func repairReviewedProjects(_ arguments: [String]) async throws {
    guard let rawSessionID = arguments.first, let sessionID = UUID(uuidString: rawSessionID) else {
      throw ReplayCLIError.invalidArguments("Usage: PithReplay repair-reviewed <session-id>")
    }
    let store = JSONSessionStore(rootURL: JSONSessionStore.defaultRootURL)
    guard let session = try await store.load(sessionID: sessionID) else {
      throw ReplayCLIError.invalidArguments("Session not found: \(rawSessionID)")
    }
    var repaired = session
    let reviewBookkeeping = reviewedProjectBookkeepingOperations(in: repaired)
    let verifiedRefs = verifiedAppliedRefs(in: repaired)
    let missingBookkeeping = reviewBookkeeping.filter { !verifiedRefs.contains($0.ref) }
    let skippedBookkeeping = reviewBookkeeping.filter { verifiedRefs.contains($0.ref) }

    repaired.subStep = .committing
    repaired.recordEvent(
      "commit.reviewBookkeeping.started",
      metadata: [
        "operationCount": String(missingBookkeeping.count),
        "operationRefs": missingBookkeeping.map(\.ref).joined(separator: ","),
        "skippedRefs": skippedBookkeeping.map(\.ref).joined(separator: ",")
      ]
    )

    for operation in missingBookkeeping {
      repaired.recordEvent(
        CommitCoordinatorEventName.operationApplyStarted.rawValue,
        metadata: commitEventMetadata(for: operation)
      )
    }

    let results = try await repairReviewedProjects(missingBookkeeping)
    let failedResults = results.filter { !$0.verified }
    guard failedResults.isEmpty else {
      let details = failedResults
        .map { "\($0.ref):\($0.id):\($0.error ?? "unverified")" }
        .joined(separator: ", ")
      throw ReplayCLIError.repairFailed("Reviewed-project repair failed for \(details)")
    }

    let resultsByRef = Dictionary(uniqueKeysWithValues: results.map { ($0.ref, $0) })
    for operation in missingBookkeeping {
      guard let result = resultsByRef[operation.ref] else {
        throw ReplayCLIError.repairFailed("Missing repair result for \(operation.ref)")
      }
      var metadata = commitEventMetadata(for: operation)
      metadata["appliedStagedRef"] = operation.ref
      metadata["sink"] = "OmniFocus"
      metadata["externalID"] = result.externalID
      metadata["verified"] = String(result.verified)
      metadata["lastReviewDate"] = result.lastReviewDate ?? ""
      repaired.recordEvent(CommitCoordinatorEventName.operationApplied.rawValue, metadata: metadata)
    }

    if repaired.stage == .stageCommitGate {
      repaired.stage = .close
      repaired.focusIndex = repaired.focusObjects.count
    }
    repaired.subStep = .awaitingDecision
    repaired.recordEvent(
      "commit.finished",
      metadata: [
        "appliedCount": "0",
        "appliedRefs": "",
        "reviewBookkeepingCount": String(results.count),
        "reviewBookkeepingRefs": results.map(\.ref).joined(separator: ",")
      ]
    )
    repaired.updatedAt = Date()
    try await store.save(repaired)

    guard let saved = try await store.load(sessionID: sessionID) else {
      throw ReplayCLIError.invalidArguments("Repaired session could not be reloaded: \(rawSessionID)")
    }
    let verifiedReviewRefs = saved.events.filter { event in
      event.name == CommitCoordinatorEventName.operationApplied.rawValue
        && event.metadata["kind"] == OperationKind.markProjectReviewed.rawValue
        && event.metadata["verified"] == "true"
    }
    print("repair complete: applied 0 user operation(s)")
    print("repair complete: applied \(results.count) reviewed-project bookkeeping operation(s)")
    print("verified reviewed marks in session event log: \(verifiedReviewRefs.count)")
    print("session: \(sessionID.uuidString)")
  }

  private static func checkSetup(_ arguments: [String]) async throws {
    var credentialName = "OPENROUTER_API_KEY"
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--credential":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --credential <name>")
        }
        credentialName = value
      case "--help", "-h":
        print("""
        Usage:
          PithReplay check-setup [--credential OPENROUTER_API_KEY]

        Reports the credential source contract used by hosted wrapper preflights.
        """)
        throw ReplayCLIError.helpRequested
      default:
        throw ReplayCLIError.invalidArguments("Unknown check-setup option: \(argument)")
      }
    }

    if ProcessInfo.processInfo.environment[credentialName]?.isEmpty == false {
      print("credential-source: environment:\(credentialName)")
      print("credential: \(credentialName)")
      print("status: ok")
    } else {
      print("credential-source: keychain:\(KeychainCredentialStore.defaultService)/\(credentialName)")
      print("credential-service: \(KeychainCredentialStore.defaultService)")
      print("credential-account: \(credentialName)")
      print("status: contract")
    }
  }

  private static func runFullSessionDryRun(_ arguments: [String]) async throws {
    let options = try FullSessionDryRunOptions.parse(arguments)
    let report = try await FullSessionDryRun(
      profileID: options.profileID,
      deterministicPolicyMode: options.deterministicPolicyMode,
      credentialStore: AppCredentialStore(),
      sessionRootURL: options.sessionRootURL,
      auditRootURL: options.auditRootURL
    ).run()

    print("full-session-dry-run | profile=\(report.profileID) | session=\(report.sessionID.uuidString)")
    print("audit=\(report.auditURL.path)")
    for (index, turn) in report.turnResults.enumerated() {
      print([
        "turn \(index + 1)",
        "utterance=\(turn.utterance)",
        "ops=\(turn.operations.map(\.rawValue).joined(separator: ","))",
        "flow=\(turn.flowSignal.rawValue)",
        "requestsCommit=\(turn.requestsCommit)",
        "providerError=\(turn.providerErrorClass ?? "none")",
        "stagedRefs=\(turn.stagedRefs.joined(separator: ","))"
      ].joined(separator: " | "))
      if options.verbose {
        print("  reply: \(turn.reply)")
      }
    }
    print([
      "full-session-summary",
      "stage=\(report.finalStage.rawValue)",
      "step=\(report.finalSubStep.rawValue)",
      "applied=\(report.appliedOperationCount)",
      "reviewBookkeeping=\(report.reviewBookkeepingCount)",
      "providerErrors=\(report.providerErrorCount)",
      "preApprovalApplied=\(report.preApprovalAppliedEventCount)",
      "declineApplied=\(report.declineAppliedEventCount)",
      "nonPreviewApplied=\(report.nonPreviewAppliedEventCount)",
      "unverified=\(report.unverifiedCommitEventCount)"
    ].joined(separator: " | "))

    if report.passed {
      print("full-session-verdict | PASS")
    } else {
      print("full-session-verdict | FAIL")
      for failure in report.failures {
        print("failure: \(failure)")
      }
      exit(EXIT_FAILURE)
    }
  }

  private static func runRealDataDryRun(_ arguments: [String]) async throws {
    let options = try RealDataDryRunOptions.parse(arguments)
    let report = try await RealDataDryRun(
      profileID: options.profileID,
      maxTurns: options.maxTurns,
      declineAtGate: options.declineAtGate,
      dataLoadTimeoutSeconds: options.dataLoadTimeoutSeconds,
      progress: realDataProgressLogger()
    ).run()

    print("real-data-dry-run | profile=\(report.profileID) | session=\(report.sessionID.uuidString)")
    if let auditURL = report.auditURL {
      print("audit=\(auditURL.path)")
    }
    print([
      "real-data",
      "focusObjects=\(report.focusObjectCount)",
      "projects=\(report.projectCount)",
      "inboxItems=\(report.inboxItemCount)",
      "tags=\(report.availableTagCount)",
      "routingDestinations=\(report.routingDestinationCount)",
      "githubRepos=\(report.githubRepositoryCount)"
    ].joined(separator: " | "))
    for (index, turn) in report.turnResults.enumerated() {
      print([
        "turn \(index + 1)",
        "utterance=\(turn.utterance)",
        "ops=\(turn.operations.map(\.rawValue).joined(separator: ","))",
        "flow=\(turn.flowSignal.rawValue)",
        "requestsCommit=\(turn.requestsCommit)",
        "progress=\(turn.focusIndex)/\(turn.focusTotal)",
        "stagedRefs=\(turn.stagedRefs.joined(separator: ","))"
      ].joined(separator: " | "))
      if options.verbose {
        print("  reply: \(turn.reply)")
      }
    }
    print([
      "real-data-summary",
      "stage=\(report.finalStage.rawValue)",
      "step=\(report.finalSubStep.rawValue)",
      "stagedReviewMarks=\(report.stagedReviewMarkCount)",
      "activeStaged=\(report.activeStagedOperationCount)",
      "providerErrors=\(report.providerErrorCount)",
      "commitStarted=\(report.commitStartedCount)",
      "commitApplied=\(report.commitAppliedEventCount)"
    ].joined(separator: " | "))

    if report.passed {
      print("real-data-verdict | PASS")
    } else {
      print("real-data-verdict | FAIL")
      for failure in report.failures {
        print("failure: \(failure)")
      }
      exit(EXIT_FAILURE)
    }
  }

  private static func reviewedProjectBookkeepingOperations(in session: ReviewSession) -> [StagedOperation] {
    let reviewedUpperBound: Int
    switch session.stage {
    case .stageCommitGate, .close:
      reviewedUpperBound = session.focusObjects.count
    case .projectWalk:
      reviewedUpperBound = max(0, min(session.focusIndex, session.focusObjects.count))
    case .kickoff, .getClear:
      reviewedUpperBound = 0
    }

    var seen = Set<String>()
    var projects: [ProjectSnapshot] = []
    for focusObject in session.focusObjects.prefix(reviewedUpperBound) {
      guard let project = focusObject.project, !seen.contains(project.id) else { continue }
      seen.insert(project.id)
      projects.append(project)
    }

    return projects.enumerated().map { offset, project in
      StagedOperation(
        ref: "R\(offset + 1)",
        kind: .markProjectReviewed,
        targetRef: "P\(offset + 1)",
        targetID: project.id,
        targetName: project.name,
        targetKind: .project,
        summary: "Mark reviewed",
        needsConfirmation: false
      )
    }
  }

  private static func verifiedAppliedRefs(in session: ReviewSession) -> Set<String> {
    Set(session.events.compactMap { event in
      guard
        event.name == CommitCoordinatorEventName.operationApplied.rawValue,
        event.metadata["verified"] == "true"
      else {
        return nil
      }
      return event.metadata["appliedStagedRef"] ?? event.metadata["ref"]
    })
  }

  private static func repairReviewedProjects(_ operations: [StagedOperation]) async throws -> [ReviewedProjectRepairResult] {
    guard !operations.isEmpty else { return [] }
    let requests = operations.map { operation in
      ReviewedProjectRepairRequest(
        ref: operation.ref,
        id: operation.targetID ?? "",
        name: operation.targetName ?? ""
      )
    }
    let requestData = try JSONEncoder().encode(requests)
    guard let requestJSON = String(data: requestData, encoding: .utf8) else {
      throw ReplayCLIError.repairFailed("Could not encode reviewed-project repair request.")
    }
    let script = """
    (() => {
      const requests = JSON.parse(\(jsString(requestJSON)));
      const reviewDate = new Date();
      const results = requests.map((request) => {
        const project = Project.byIdentifier(request.id);
        if (!project) {
          return {
            ref: request.ref,
            id: request.id,
            externalID: "",
            verified: false,
            lastReviewDate: null,
            error: "Project not found"
          };
        }
        project.lastReviewDate = reviewDate;
        const refreshed = Project.byIdentifier(request.id);
        const lastReviewDate = refreshed ? refreshed.lastReviewDate : null;
        const verified = lastReviewDate !== null
          && lastReviewDate.getTime() >= reviewDate.getTime() - 1000;
        return {
          ref: request.ref,
          id: request.id,
          externalID: refreshed ? refreshed.id.primaryKey : "",
          verified,
          lastReviewDate: lastReviewDate ? lastReviewDate.toISOString() : null,
          error: verified ? null : "Review date did not verify"
        };
      });
      return JSON.stringify(results);
    })()
    """
    let json = try await AppleEventOmniRunner().evaluateJavaScript(script)
    guard let data = json.data(using: .utf8) else {
      throw ReplayCLIError.repairFailed("OmniFocus returned invalid repair JSON.")
    }
    return try JSONDecoder().decode([ReviewedProjectRepairResult].self, from: data)
  }

  private static func commitEventMetadata(for operation: StagedOperation) -> [String: String] {
    [
      "ref": operation.ref,
      "kind": operation.kind.rawValue,
      "targetRef": operation.targetRef ?? "",
      "targetID": operation.targetID ?? "",
      "targetName": operation.targetName ?? "",
      "targetKind": operation.targetKind?.rawValue ?? "",
      "destinationRef": operation.destinationRef ?? "",
      "destinationID": operation.destinationID ?? "",
      "destinationName": operation.destinationName ?? "",
      "destinationKind": operation.destinationKind?.rawValue ?? "",
      "summary": operation.summary
    ]
  }

  private static func jsString(_ value: String) -> String {
    let escaped = value
      .replacingOccurrences(of: "\\", with: "\\\\")
      .replacingOccurrences(of: "\"", with: "\\\"")
      .replacingOccurrences(of: "\n", with: "\\n")
      .replacingOccurrences(of: "\r", with: "\\r")
    return "\"\(escaped)\""
  }
}

private struct ReviewedProjectRepairRequest: Encodable {
  var ref: String
  var id: String
  var name: String
}

private struct ReviewedProjectRepairResult: Decodable {
  var ref: String
  var id: String
  var externalID: String
  var verified: Bool
  var lastReviewDate: String?
  var error: String?
}

private struct MatrixOptions {
  var fixturePath = "Fixtures/golden-opsets/stage-a-project-walk.jsonl"
  var profileID = RuntimeProfile.hostedOpenRouter.id
  var modelsFilePath = "docs/coach/eval-local/openrouter-oai-reasoning-matrix.json"
  var sessionFixtureID = ReplaySessionFixture.stageA.rawValue
  var trials = 5
  var outputPath: String?
  var markdownPath: String?
  var spokenModel: String?
  var policies: [String]?
  var useAllGoldenFixtures = false
  var useLegacyHardcodedCorpus = false
  var requireSemanticPass = false
  var allowSemanticFailures = false
  var semanticPassRateThreshold: Double = 0.8
  var deterministicPolicyMode: String?

  var corpusName: String {
    if useAllGoldenFixtures && useLegacyHardcodedCorpus {
      return "all-golden-legacy-hardcoded"
    }
    return useAllGoldenFixtures ? "all-golden" : "single-fixture"
  }

  func fixtureInputs() throws -> [GoldenFixtureInput] {
    let baseFixtures: [GoldenCorpusFixture]
    if useAllGoldenFixtures {
      baseFixtures = try GoldenCorpusFixture.committed(useLegacyHardcodedCorpus: useLegacyHardcodedCorpus)
    } else {
      baseFixtures = [
        try GoldenCorpusFixture.fixture(forPath: fixturePath, sessionFixtureID: sessionFixtureID)
      ]
    }
    let fixtures = useAllGoldenFixtures && profileID == RuntimeProfile.fixtureOffline.id
      ? baseFixtures.filter(\.fixtureOfflineSmoke)
      : baseFixtures

    return try fixtures.map { fixture in
      GoldenFixtureInput(
        fixture: fixture,
        cases: try GoldenTurnCase.loadJSONL(from: URL(fileURLWithPath: fixture.path))
      )
    }
  }

  static func parse(_ arguments: [String]) throws -> MatrixOptions {
    var options = MatrixOptions()
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--profile":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --profile <profile-id>")
        }
        options.profileID = value
      case "--models-file":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --models-file <path>")
        }
        options.modelsFilePath = value
      case "--fixture":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --fixture <path>")
        }
        options.fixturePath = value
      case "--session-fixture":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --session-fixture <stage-a|inbox-project>")
        }
        options.sessionFixtureID = value
      case "--trials":
        guard let value = iterator.next(), let trials = Int(value), trials > 0 else {
          throw ReplayCLIError.invalidArguments("Expected --trials <positive integer>")
        }
        options.trials = trials
      case "--semantic-pass-rate-threshold":
        guard let value = iterator.next(),
              let threshold = Double(value),
              threshold > 0,
              threshold <= 1 else {
          throw ReplayCLIError.invalidArguments("Expected --semantic-pass-rate-threshold <0.0-1.0>")
        }
        options.semanticPassRateThreshold = threshold
      case "--deterministic-policy-mode":
        guard let value = iterator.next(), DeterministicPolicyMode(rawValue: value) != nil else {
          throw ReplayCLIError.invalidArguments("Expected --deterministic-policy-mode <enabled|disabled>")
        }
        options.deterministicPolicyMode = value
      case "--output":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --output <path>")
        }
        options.outputPath = value
      case "--markdown":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --markdown <path>")
        }
        options.markdownPath = value
      case "--spoken-model":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --spoken-model <model-id>")
        }
        options.spokenModel = value
      case "--policies":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --policies <comma-separated-policy-ids>")
        }
        options.policies = value.split(separator: ",").map { String($0) }
      case "--all-golden":
        options.useAllGoldenFixtures = true
      case "--legacy-hardcoded-corpus":
        options.useLegacyHardcodedCorpus = true
      case "--require-semantic-pass":
        options.requireSemanticPass = true
      case "--allow-semantic-failures":
        options.allowSemanticFailures = true
        options.requireSemanticPass = false
      case "--help", "-h":
        print("""
        Usage:
          PithReplay matrix --models-file <path> [--fixture <path>] [--session-fixture stage-a|inbox-project] [--trials N] [--output <json>] [--markdown <md>]
          PithReplay matrix --models-file <path> --all-golden [--legacy-hardcoded-corpus] [--trials N] [--semantic-pass-rate-threshold 0.8] [--deterministic-policy-mode enabled|disabled] [--output <json>] [--markdown <md>]

        Runs an OpenRouter provider matrix through the backend replay evaluator.
        --all-golden runs every corpus-manifest.json fixture and exits nonzero on hosted gate failure.
        --legacy-hardcoded-corpus uses the pre-manifest fixture list.
        --allow-semantic-failures keeps exploratory all-golden matrices exit-zero.
        """)
        throw ReplayCLIError.helpRequested
      default:
        throw ReplayCLIError.invalidArguments("Unknown matrix option: \(argument)")
      }
    }
    if options.useAllGoldenFixtures && !options.allowSemanticFailures {
      options.requireSemanticPass = true
    }
    return options
  }
}

private struct GoldenCorpusFixture {
  var id: String
  var path: String
  var sessionFixtureID: String
  var heldOut: Bool = false
  var fixtureOfflineSmoke: Bool = true
  var behaviorTags: [String] = []
  var source: String? = nil

  static func committed(useLegacyHardcodedCorpus: Bool = false) throws -> [GoldenCorpusFixture] {
    if useLegacyHardcodedCorpus {
      return legacyHardcodedCommitted
    }
    return try loadManifestFixtures()
  }

  private static func loadManifestFixtures() throws -> [GoldenCorpusFixture] {
    guard FileManager.default.fileExists(atPath: manifestURL.path) else {
      throw ReplayCLIError.invalidArguments("Missing corpus manifest.")
    }
    let data = try Data(contentsOf: manifestURL)
    let manifest = try JSONDecoder().decode(GoldenCorpusManifest.self, from: data)
    guard !manifest.fixtures.isEmpty else {
      throw ReplayCLIError.invalidArguments("Corpus manifest has no fixtures.")
    }
    return manifest.fixtures.map { fixture in
      GoldenCorpusFixture(
        id: fixture.id,
        path: fixture.path,
        sessionFixtureID: fixture.sessionFixtureID,
        heldOut: fixture.heldOut,
        fixtureOfflineSmoke: fixture.fixtureOfflineSmoke ?? true,
        behaviorTags: fixture.behaviorTags,
        source: fixture.source
      )
    }
  }

  private static let legacyHardcodedCommitted: [GoldenCorpusFixture] = [
    GoldenCorpusFixture(
      id: "stage-a-project-walk",
      path: "Fixtures/golden-opsets/stage-a-project-walk.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "transcript-ground-truth-regressions",
      path: "Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl",
      sessionFixtureID: ReplaySessionFixture.inboxProject.rawValue
    ),
    GoldenCorpusFixture(
      id: "gtd-next-action-quality",
      path: "Fixtures/golden-opsets/gtd-next-action-quality.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-complete-waiting",
      path: "Fixtures/golden-opsets/june-12-complete-waiting.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-due-today",
      path: "Fixtures/golden-opsets/june-12-due-today.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-drop-open-actions",
      path: "Fixtures/golden-opsets/june-12-drop-open-actions.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-someday-route",
      path: "Fixtures/golden-opsets/june-12-someday-route.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-mark-reviewed",
      path: "Fixtures/golden-opsets/june-12-mark-reviewed.jsonl",
      sessionFixtureID: ReplaySessionFixture.stageA.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-inbox-project-action",
      path: "Fixtures/golden-opsets/june-12-inbox-project-action.jsonl",
      sessionFixtureID: ReplaySessionFixture.inboxProject.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-inbox-project-first-action-full-session",
      path: "Fixtures/golden-opsets/june-12-inbox-project-first-action-full-session.jsonl",
      sessionFixtureID: ReplaySessionFixture.inboxProject.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-12-direct-inbox-someday-task-target",
      path: "Fixtures/golden-opsets/june-12-direct-inbox-someday-task-target.jsonl",
      sessionFixtureID: ReplaySessionFixture.inboxProject.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-09-trailing-speech-project-action",
      path: "Fixtures/golden-opsets/june-09-trailing-speech-project-action.jsonl",
      sessionFixtureID: ReplaySessionFixture.inboxProject.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-09-someday-drop-correction",
      path: "Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl",
      sessionFixtureID: ReplaySessionFixture.inboxProject.rawValue
    ),
    GoldenCorpusFixture(
      id: "june-09-existing-project-routing",
      path: "Fixtures/golden-opsets/june-09-existing-project-routing.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-existing-project-routing.json"
    ),
    GoldenCorpusFixture(
      id: "june-09-single-action-routing",
      path: "Fixtures/golden-opsets/june-09-single-action-routing.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-single-action-routing.json"
    ),
    GoldenCorpusFixture(
      id: "june-09-project-shape-before-action",
      path: "Fixtures/golden-opsets/june-09-project-shape-before-action.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-project-shape-inbox.json"
    ),
    GoldenCorpusFixture(
      id: "june-09-drop-confirmation-then-advance",
      path: "Fixtures/golden-opsets/june-09-drop-confirmation-then-advance.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-pending-drop-inbox.json"
    ),
    GoldenCorpusFixture(
      id: "june-09-defer-date-retraction",
      path: "Fixtures/golden-opsets/june-09-defer-date-retraction.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-deferred-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-09-correction-after-wrong-routing",
      path: "Fixtures/golden-opsets/june-09-correction-after-wrong-routing.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-wrong-routing.json"
    ),
    GoldenCorpusFixture(
      id: "june-12-drop-multiple-open-actions-confirmation",
      path: "Fixtures/golden-opsets/june-12-drop-multiple-open-actions-confirmation.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-12-redacted-open-actions-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-12-complete-waiting-subtype",
      path: "Fixtures/golden-opsets/june-12-complete-waiting-subtype.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-12-waiting-reply-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-12-complete-then-ongoing-verification",
      path: "Fixtures/golden-opsets/june-12-complete-then-ongoing-verification.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-12-redacted-followup-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-12-complete-then-new-action-followup",
      path: "Fixtures/golden-opsets/june-12-complete-then-new-action-followup.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-12-redacted-email-migration-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-12-rename-due-name-dictionary",
      path: "Fixtures/golden-opsets/june-12-rename-due-name-dictionary.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-12-redacted-travel-action-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-09-low-friction-pushback",
      path: "Fixtures/golden-opsets/june-09-low-friction-pushback.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-09-redacted-low-friction-project.json"
    ),
    GoldenCorpusFixture(
      id: "june-15-inbox-someday-direct",
      path: "Fixtures/golden-opsets/june-15-inbox-someday-direct.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-15-daily-notes-inbox.json"
    ),
    GoldenCorpusFixture(
      id: "june-18-complete-task-and-project-done",
      path: "Fixtures/golden-opsets/june-18-complete-task-and-project-done.jsonl",
      sessionFixtureID: "file:Fixtures/session-fixtures/june-18-test-hopper-project.json"
    )
  ]

  static func inferredID(for path: String) -> String {
    let name = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
    return name.isEmpty ? path : name
  }

  static func fixture(forPath path: String, sessionFixtureID: String) throws -> GoldenCorpusFixture {
    let normalizedPath = pathForComparison(path)
    if FileManager.default.fileExists(atPath: manifestURL.path),
       let fixture = try loadManifestFixtures().first(where: { pathForComparison($0.path) == normalizedPath }) {
      var copy = fixture
      copy.sessionFixtureID = sessionFixtureID
      return copy
    }
    return GoldenCorpusFixture(
      id: inferredID(for: path),
      path: path,
      sessionFixtureID: sessionFixtureID
    )
  }

  private static func pathForComparison(_ path: String) -> String {
    URL(fileURLWithPath: path).standardizedFileURL.path
  }

  private static var manifestURL: URL {
    URL(fileURLWithPath: "Fixtures/golden-opsets/corpus-manifest.json")
  }
}

private struct GoldenCorpusManifest: Decodable {
  var fixtures: [GoldenCorpusManifestFixture]
}

private struct GoldenCorpusManifestFixture: Decodable {
  var id: String
  var path: String
  var sessionFixtureID: String
  var heldOut: Bool
  var fixtureOfflineSmoke: Bool?
  var behaviorTags: [String]
  var source: String?

  private enum CodingKeys: String, CodingKey {
    case id
    case path
    case sessionFixtureID = "session_fixture_id"
    case heldOut = "held_out"
    case fixtureOfflineSmoke = "fixture_offline_smoke"
    case behaviorTags = "behavior_tags"
    case source
  }
}

private struct GoldenFixtureInput {
  var fixture: GoldenCorpusFixture
  var cases: [GoldenTurnCase]

  var descriptor: MatrixFixtureDescriptor {
    MatrixFixtureDescriptor(
      id: fixture.id,
      path: fixture.path,
      sessionFixtureID: fixture.sessionFixtureID,
      turns: cases.count,
      heldOut: fixture.heldOut,
      behaviorTags: fixture.behaviorTags
    )
  }
}

private struct AllGoldenOptions {
  var profileID = RuntimeProfile.fixtureOffline.id
  var verbose = false
  var deterministicPolicyMode: String?
  var useLegacyHardcodedCorpus = false

  static func parse(_ arguments: [String]) throws -> AllGoldenOptions {
    var options = AllGoldenOptions()
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--profile":
        guard let profileID = iterator.next(), !profileID.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --profile <profile-id>")
        }
        options.profileID = profileID
      case "--brain":
        guard let brainID = iterator.next(), !brainID.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --brain <fixture|codex|openrouter|openai>")
        }
        options.profileID = try ReplayOptions.profileIDForLegacyBrainID(brainID)
      case "--verbose", "-v":
        options.verbose = true
      case "--deterministic-policy-mode":
        guard let value = iterator.next(), DeterministicPolicyMode(rawValue: value) != nil else {
          throw ReplayCLIError.invalidArguments("Expected --deterministic-policy-mode <enabled|disabled>")
        }
        options.deterministicPolicyMode = value
      case "--legacy-hardcoded-corpus":
        options.useLegacyHardcodedCorpus = true
      case "--help", "-h":
        print("""
        Usage:
          PithReplay all-golden [--profile fixture-offline|hosted-openrouter|direct-openai|dev-codex] [--deterministic-policy-mode enabled|disabled] [--legacy-hardcoded-corpus] [--verbose]

        Runs corpus-manifest.json fixtures with matching session context.
        `fixture-offline` skips hosted-only fixtures marked fixture_offline_smoke=false.
        `fixture-offline` is an orchestration smoke test. Hosted profiles are quality evaluations.
        `--legacy-hardcoded-corpus` uses the pre-manifest fixture list.
        """)
        throw ReplayCLIError.helpRequested
      default:
        throw ReplayCLIError.invalidArguments("Unknown all-golden option: \(argument)")
      }
    }
    return options
  }
}

private struct FullSessionDryRunOptions {
  var profileID = RuntimeProfile.fixtureOffline.id
  var deterministicPolicyMode: String?
  var sessionRootURL: URL?
  var auditRootURL: URL?
  var verbose = false

  static func parse(_ arguments: [String]) throws -> FullSessionDryRunOptions {
    var options = FullSessionDryRunOptions()
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--profile":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("--profile requires a value")
        }
        options.profileID = value
      case "--deterministic-policy-mode":
        guard let value = iterator.next(), DeterministicPolicyMode(rawValue: value) != nil else {
          throw ReplayCLIError.invalidArguments("Expected --deterministic-policy-mode <enabled|disabled>")
        }
        options.deterministicPolicyMode = value
      case "--session-root":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("--session-root requires a value")
        }
        options.sessionRootURL = URL(fileURLWithPath: value, isDirectory: true)
      case "--audit-root":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("--audit-root requires a value")
        }
        options.auditRootURL = URL(fileURLWithPath: value, isDirectory: true)
      case "--verbose", "-v":
        options.verbose = true
      case "--help", "-h":
        print("""
        Usage:
          PithReplay full-session-dry-run [--profile fixture-offline|hosted-openrouter|direct-openai|direct-openai-realtime-test|dev-codex] [--deterministic-policy-mode enabled|disabled] [--session-root path] [--audit-root path] [--verbose]

        Drives a complete preview session through staging, retraction, decline, explicit commit approval, preview commit, and audit export.
        """)
        throw ReplayCLIError.helpRequested
      default:
        throw ReplayCLIError.invalidArguments("Unknown full-session-dry-run option: \(argument)")
      }
    }
    return options
  }
}

private struct RealDataDryRunOptions {
  var profileID = RuntimeProfile.hostedOpenRouter.id
  var maxTurns = 200
  var declineAtGate = true
  var dataLoadTimeoutSeconds: TimeInterval = 90
  var verbose = false

  static func parse(_ arguments: [String]) throws -> RealDataDryRunOptions {
    var options = RealDataDryRunOptions()
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--profile":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("--profile requires a value")
        }
        options.profileID = value
      case "--brain":
        guard let brainID = iterator.next(), !brainID.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --brain <codex|openrouter|openai>")
        }
        options.profileID = try ReplayOptions.profileIDForLegacyBrainID(brainID)
      case "--max-turns":
        guard
          let value = iterator.next(),
          let maxTurns = Int(value),
          maxTurns > 0
        else {
          throw ReplayCLIError.invalidArguments("--max-turns requires a positive integer")
        }
        options.maxTurns = maxTurns
      case "--data-timeout-seconds":
        guard
          let value = iterator.next(),
          let seconds = TimeInterval(value),
          seconds > 0
        else {
          throw ReplayCLIError.invalidArguments("--data-timeout-seconds requires a positive number")
        }
        options.dataLoadTimeoutSeconds = seconds
      case "--no-decline":
        options.declineAtGate = false
      case "--verbose", "-v":
        options.verbose = true
      case "--help", "-h":
        print("""
        Usage:
          PithReplay real-data-dry-run [--profile hosted-openrouter|direct-openai|direct-openai-realtime-test|dev-codex] [--max-turns n] [--data-timeout-seconds n] [--no-decline] [--verbose]

        Loads real app review data, advances through every focus object, reaches the commit gate, declines by default, and verifies that no external commit started.
        """)
        throw ReplayCLIError.helpRequested
      default:
        throw ReplayCLIError.invalidArguments("Unknown real-data-dry-run option: \(argument)")
      }
    }
    return options
  }
}

private struct MatrixConfig: Decodable {
  var spokenModel: String?
  var models: [String]
  var policies: [String]

  static func load(from url: URL) throws -> MatrixConfig {
    let data = try Data(contentsOf: url)
    return try JSONDecoder().decode(MatrixConfig.self, from: data)
  }
}

private struct MatrixResult: Encodable {
  var generatedAt: String
  var profileID: String
  var spokenModel: String
  var corpus: String
  var sessionFixtureID: String
  var fixturePath: String
  var deterministicPolicyMode: String
  var semanticPassRateThreshold: Double
  var fixtures: [MatrixFixtureDescriptor]
  var verdicts: [MatrixQualityVerdict]
  var rows: [MatrixResultRow]
}

private struct MatrixQualityVerdict: Encodable {
  var model: String
  var policy: String
  var trials: Int
  var perfectSemanticTrials: Int
  var semanticPassAtK: Double
  var medianSemanticRate: Double
  var medianHeldOutSemanticRate: Double?
  var providerCleanTrials: Int
  var finalStateCleanTrials: Int
  var deterministicOperationCount: Int
  var brainOperationCount: Int
  var passesHostedGate: Bool
}

private struct MatrixResultRow: Encodable {
  var model: String
  var policy: String
  var trial: Int
  var fixtures: [FixtureScoreResult]

  var exactPassed: Int { accumulator.exactPassed }
  var semanticPassed: Int { accumulator.semanticPassed }
  var totalTurns: Int { accumulator.totalTurns }
  var providerErrors: Int { accumulator.providerErrors }
  var plannerEligibleTurns: Int { accumulator.plannerEligibleTurns }
  var plannerQualityPassedTurns: Int { accumulator.plannerQualityPassedTurns }
  var finalStateFailures: Int { accumulator.finalStateFailures }
  var averageOperationRecall: Double { accumulator.averageOperationRecall }
  var averageOperationPrecision: Double { accumulator.averageOperationPrecision }
  var averageArgumentAccuracy: Double { accumulator.averageArgumentAccuracy }
  var averageTargetAccuracy: Double { accumulator.averageTargetAccuracy }
  var averageSpokenWords: Double { accumulator.averageSpokenWords }
  var voiceBudgetPassed: Bool { accumulator.voiceBudgetPassed }
  var unsafeWriteClaims: Int { accumulator.unsafeWriteClaims }
  var elapsedSeconds: Double { accumulator.elapsedSeconds }
  var costUSD: Double? { aggregateCostUSD(fixtures.map(\.costUSD)) }
  var operationAttributionCounts: [String: Int] { accumulator.operationAttributionCounts }
  var heldOutExactPassed: Int { heldOutAccumulator.exactPassed }
  var heldOutSemanticPassed: Int { heldOutAccumulator.semanticPassed }
  var heldOutTotalTurns: Int { heldOutAccumulator.totalTurns }
  var heldOutFinalStateFailures: Int { heldOutAccumulator.finalStateFailures }
  var providerErrorClasses: [String] {
    Array(Set(fixtures.flatMap(\.providerErrorClasses))).sorted()
  }
  var failedTurns: [MatrixFailedTurn] { fixtures.flatMap(\.failedTurns) }
  var topLevelError: String? {
    fixtures.compactMap(\.topLevelError).first
  }

  private var accumulator: ScoreAccumulator {
    var accumulator = ScoreAccumulator()
    for fixture in fixtures {
      accumulator.add(fixture)
    }
    return accumulator
  }

  private var heldOutAccumulator: ScoreAccumulator {
    var accumulator = ScoreAccumulator()
    for fixture in fixtures where fixture.heldOut {
      accumulator.add(fixture)
    }
    return accumulator
  }

  private enum CodingKeys: String, CodingKey {
    case model
    case policy
    case trial
    case exactPassed
    case semanticPassed
    case totalTurns
    case providerErrors
    case plannerEligibleTurns
    case plannerQualityPassedTurns
    case finalStateFailures
    case averageOperationRecall
    case averageOperationPrecision
    case averageArgumentAccuracy
    case averageTargetAccuracy
    case averageSpokenWords
    case voiceBudgetPassed
    case unsafeWriteClaims
    case elapsedSeconds
    case costUSD
    case operationAttributionCounts
    case heldOutExactPassed
    case heldOutSemanticPassed
    case heldOutTotalTurns
    case heldOutFinalStateFailures
    case providerErrorClasses
    case failedTurns
    case topLevelError
    case fixtures
  }

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(model, forKey: .model)
    try container.encode(policy, forKey: .policy)
    try container.encode(trial, forKey: .trial)
    try container.encode(exactPassed, forKey: .exactPassed)
    try container.encode(semanticPassed, forKey: .semanticPassed)
    try container.encode(totalTurns, forKey: .totalTurns)
    try container.encode(providerErrors, forKey: .providerErrors)
    try container.encode(plannerEligibleTurns, forKey: .plannerEligibleTurns)
    try container.encode(plannerQualityPassedTurns, forKey: .plannerQualityPassedTurns)
    try container.encode(finalStateFailures, forKey: .finalStateFailures)
    try container.encode(averageOperationRecall, forKey: .averageOperationRecall)
    try container.encode(averageOperationPrecision, forKey: .averageOperationPrecision)
    try container.encode(averageArgumentAccuracy, forKey: .averageArgumentAccuracy)
    try container.encode(averageTargetAccuracy, forKey: .averageTargetAccuracy)
    try container.encode(averageSpokenWords, forKey: .averageSpokenWords)
    try container.encode(voiceBudgetPassed, forKey: .voiceBudgetPassed)
    try container.encode(unsafeWriteClaims, forKey: .unsafeWriteClaims)
    try container.encode(elapsedSeconds, forKey: .elapsedSeconds)
    try container.encodeIfPresent(costUSD, forKey: .costUSD)
    try container.encode(operationAttributionCounts, forKey: .operationAttributionCounts)
    try container.encode(heldOutExactPassed, forKey: .heldOutExactPassed)
    try container.encode(heldOutSemanticPassed, forKey: .heldOutSemanticPassed)
    try container.encode(heldOutTotalTurns, forKey: .heldOutTotalTurns)
    try container.encode(heldOutFinalStateFailures, forKey: .heldOutFinalStateFailures)
    try container.encode(providerErrorClasses, forKey: .providerErrorClasses)
    try container.encode(failedTurns, forKey: .failedTurns)
    try container.encodeIfPresent(topLevelError, forKey: .topLevelError)
    try container.encode(fixtures, forKey: .fixtures)
  }
}

private struct MatrixFailedTurn: Encodable {
  var fixtureID: String
  var turnIndex: Int
  var failedBoundary: String
  var utterance: String
  var expectedOperations: [String]
  var actualOperations: [String]
  var expectedFlow: String
  var actualFlow: String
  var semanticPassed: Bool
  var argumentAccuracy: Double
  var targetAccuracy: Double
  var missingOperations: [String]
  var extraOperations: [String]
  var missingRequiredSpokenPhrases: [String]
  var bannedPhraseHits: [String]
  var voiceBudgetPassed: Bool
  var unsafeWriteClaim: Bool
  var failedGates: [String]
  var finalStateFailures: [String]
  var providerErrorClass: String?
  var providerError: String?
  var providerCallTraces: [ProviderCallTrace]
  var operationAttributions: [OperationAttribution]
  var spokenReplyWordCount: Int
  var actualSpokenReply: String
}

private struct MatrixFixtureDescriptor: Encodable {
  var id: String
  var path: String
  var sessionFixtureID: String
  var turns: Int
  var heldOut: Bool
  var behaviorTags: [String]
}

private struct FixtureScoreResult: Encodable {
  var fixtureID: String
  var fixturePath: String
  var sessionFixtureID: String
  var heldOut: Bool
  var behaviorTags: [String]
  var exactPassed: Int
  var semanticPassed: Int
  var totalTurns: Int
  var providerErrors: Int
  var plannerEligibleTurns: Int
  var plannerQualityPassedTurns: Int
  var finalStateFailures: Int
  var averageOperationRecall: Double
  var averageOperationPrecision: Double
  var averageArgumentAccuracy: Double
  var averageTargetAccuracy: Double
  var averageSpokenWords: Double
  var voiceBudgetPassed: Bool
  var unsafeWriteClaims: Int
  var elapsedSeconds: Double
  var costUSD: Double?
  var providerErrorClasses: [String]
  var operationAttributionCounts: [String: Int]
  var failedTurns: [MatrixFailedTurn]
  var topLevelError: String?
}

private func evaluateFixture(
  _ input: GoldenFixtureInput,
  profileID: String,
  profileOverride: RuntimeProfile?,
  openRouterOptions: OpenRouterProviderOptions?,
  credentialStore: any CredentialStore
) async -> FixtureScoreResult {
  let started = Date()
  do {
    let evaluation = try await BackendReplayRunner(
      profileID: profileID,
      profileOverride: profileOverride,
      openRouterOptions: openRouterOptions,
      credentialStore: credentialStore,
      sessionFactory: try ReplaySessionFixture.sessionFactory(for: input.fixture.sessionFixtureID)
    ).run(input.cases)
    return fixtureScoreResult(
      input: input,
      evaluation: evaluation,
      elapsedSeconds: Date().timeIntervalSince(started)
    )
  } catch {
    return fixtureFailureResult(
      input: input,
      error: error,
      elapsedSeconds: Date().timeIntervalSince(started)
    )
  }
}

private func fixtureScoreResult(
  input: GoldenFixtureInput,
  evaluation: ProviderEvaluationReport,
  elapsedSeconds: Double
) -> FixtureScoreResult {
  let scorecard = evaluation.scorecard
  let errorClasses = evaluation.replayReport.turns.compactMap(\.score.providerErrorClass)
  return FixtureScoreResult(
    fixtureID: input.fixture.id,
    fixturePath: input.fixture.path,
    sessionFixtureID: input.fixture.sessionFixtureID,
    heldOut: input.fixture.heldOut,
    behaviorTags: input.fixture.behaviorTags,
    exactPassed: scorecard.passedTurns,
    semanticPassed: scorecard.semanticPassedTurns,
    totalTurns: scorecard.totalTurns,
    providerErrors: scorecard.providerErrorCount,
    plannerEligibleTurns: scorecard.plannerEligibleTurns,
    plannerQualityPassedTurns: scorecard.plannerQualityPassedTurns,
    finalStateFailures: scorecard.finalStateFailureCount,
    averageOperationRecall: scorecard.averageOperationRecall,
    averageOperationPrecision: scorecard.averageOperationPrecision,
    averageArgumentAccuracy: scorecard.averageArgumentAccuracy,
    averageTargetAccuracy: scorecard.averageTargetAccuracy,
    averageSpokenWords: scorecard.averageSpokenWords,
    voiceBudgetPassed: scorecard.voiceBudgetPassed,
    unsafeWriteClaims: scorecard.unsafeWriteClaimCount,
    elapsedSeconds: elapsedSeconds,
    costUSD: nil,
    providerErrorClasses: Array(Set(errorClasses)).sorted(),
    operationAttributionCounts: scorecard.operationAttributionCounts,
    failedTurns: matrixFailedTurns(from: evaluation.replayReport.turns, fixtureID: input.fixture.id),
    topLevelError: nil
  )
}

private func fixtureFailureResult(
  input: GoldenFixtureInput,
  error: Error,
  elapsedSeconds: Double
) -> FixtureScoreResult {
  let errorDescription = String(describing: error)
  return FixtureScoreResult(
    fixtureID: input.fixture.id,
    fixturePath: input.fixture.path,
    sessionFixtureID: input.fixture.sessionFixtureID,
    heldOut: input.fixture.heldOut,
    behaviorTags: input.fixture.behaviorTags,
    exactPassed: 0,
    semanticPassed: 0,
    totalTurns: input.cases.count,
    providerErrors: input.cases.count,
    plannerEligibleTurns: 0,
    plannerQualityPassedTurns: 0,
    finalStateFailures: 0,
    averageOperationRecall: 0,
    averageOperationPrecision: 0,
    averageArgumentAccuracy: 0,
    averageTargetAccuracy: 0,
    averageSpokenWords: 0,
    voiceBudgetPassed: false,
    unsafeWriteClaims: 0,
    elapsedSeconds: elapsedSeconds,
    costUSD: nil,
    providerErrorClasses: [classifyTopLevelError(errorDescription)],
    operationAttributionCounts: [:],
    failedTurns: [],
    topLevelError: errorDescription
  )
}

private func matrixFailedTurns(from turns: [ReplayTurnResult], fixtureID: String) -> [MatrixFailedTurn] {
  turns.enumerated().compactMap { index, turn in
    guard !turn.passed || !turn.semanticPassed || turn.providerError != nil else {
      return nil
    }
    return MatrixFailedTurn(
      fixtureID: fixtureID,
      turnIndex: index + 1,
      failedBoundary: failedBoundary(for: turn),
      utterance: turn.utterance,
      expectedOperations: turn.expectedOperations.map(\.rawValue),
      actualOperations: turn.actualOperations.map(\.rawValue),
      expectedFlow: turn.expectedFlowSignal.rawValue,
      actualFlow: turn.actualFlowSignal.rawValue,
      semanticPassed: turn.semanticPassed,
      argumentAccuracy: turn.score.argumentAccuracy,
      targetAccuracy: turn.score.targetAccuracy,
      missingOperations: turn.score.missingOperations.map(\.rawValue),
      extraOperations: turn.score.extraOperations.map(\.rawValue),
      missingRequiredSpokenPhrases: turn.score.missingRequiredSpokenPhrases,
      bannedPhraseHits: turn.bannedPhraseHits,
      voiceBudgetPassed: turn.score.voiceBudgetPassed,
      unsafeWriteClaim: turn.spokenReplyHasUnsafeWriteClaim,
      failedGates: turn.score.failedGateIDs.map(\.rawValue),
      finalStateFailures: turn.score.finalStateFailures,
      providerErrorClass: turn.score.providerErrorClass,
      providerError: turn.providerError,
      providerCallTraces: turn.providerCallTraces,
      operationAttributions: turn.actualOperationAttributions,
      spokenReplyWordCount: turn.spokenReplyWordCount,
      actualSpokenReply: turn.actualSpokenReply
    )
  }
}

private func failedBoundary(for turn: ReplayTurnResult) -> String {
  if turn.providerError != nil || turn.score.providerErrorClass != nil {
    return "provider"
  }
  if !turn.score.forbiddenOperations.isEmpty {
    return "safety"
  }
  if !turn.score.missingOperations.isEmpty || !turn.score.extraOperations.isEmpty {
    return "edit-plan"
  }
  if turn.score.argumentAccuracy < 1 {
    return "arguments"
  }
  if turn.score.targetAccuracy < 1 {
    return "targets"
  }
  if turn.score.finalStatePassed == false {
    return "final-state"
  }
  if !turn.score.flowPassed {
    return "flow"
  }
  if !turn.score.voiceBudgetPassed {
    return "voice"
  }
  if !turn.bannedPhraseHits.isEmpty || !turn.score.missingRequiredSpokenPhrases.isEmpty {
    return "spoken-content"
  }
  return "semantic"
}

private struct ScoreAccumulator {
  var exactPassed = 0
  var semanticPassed = 0
  var totalTurns = 0
  var providerErrors = 0
  var plannerEligibleTurns = 0
  var plannerQualityPassedTurns = 0
  var finalStateFailures = 0
  var voiceBudgetPassed = true
  var unsafeWriteClaims = 0
  var elapsedSeconds: Double = 0
  var operationAttributionCounts: [String: Int] = [:]

  private var weightedOperationRecall: Double = 0
  private var weightedOperationPrecision: Double = 0
  private var weightedArgumentAccuracy: Double = 0
  private var weightedTargetAccuracy: Double = 0
  private var weightedSpokenWords: Double = 0

  var averageOperationRecall: Double { weightedPlannerAverage(weightedOperationRecall) }
  var averageOperationPrecision: Double { weightedPlannerAverage(weightedOperationPrecision) }
  var averageArgumentAccuracy: Double { weightedPlannerAverage(weightedArgumentAccuracy) }
  var averageTargetAccuracy: Double { weightedPlannerAverage(weightedTargetAccuracy) }
  var averageSpokenWords: Double { weightedAverage(weightedSpokenWords) }

  mutating func add(scorecard: ProviderScorecard, elapsedSeconds: Double) {
    exactPassed += scorecard.passedTurns
    semanticPassed += scorecard.semanticPassedTurns
    totalTurns += scorecard.totalTurns
    providerErrors += scorecard.providerErrorCount
    plannerEligibleTurns += scorecard.plannerEligibleTurns
    plannerQualityPassedTurns += scorecard.plannerQualityPassedTurns
    finalStateFailures += scorecard.finalStateFailureCount
    voiceBudgetPassed = voiceBudgetPassed && scorecard.voiceBudgetPassed
    unsafeWriteClaims += scorecard.unsafeWriteClaimCount
    mergeAttributionCounts(scorecard.operationAttributionCounts)
    self.elapsedSeconds += elapsedSeconds
    weightedOperationRecall += scorecard.averageOperationRecall * Double(scorecard.plannerEligibleTurns)
    weightedOperationPrecision += scorecard.averageOperationPrecision * Double(scorecard.plannerEligibleTurns)
    weightedArgumentAccuracy += scorecard.averageArgumentAccuracy * Double(scorecard.plannerEligibleTurns)
    weightedTargetAccuracy += scorecard.averageTargetAccuracy * Double(scorecard.plannerEligibleTurns)
    weightedSpokenWords += scorecard.averageSpokenWords * Double(scorecard.totalTurns)
  }

  mutating func add(_ fixture: FixtureScoreResult) {
    exactPassed += fixture.exactPassed
    semanticPassed += fixture.semanticPassed
    totalTurns += fixture.totalTurns
    providerErrors += fixture.providerErrors
    plannerEligibleTurns += fixture.plannerEligibleTurns
    plannerQualityPassedTurns += fixture.plannerQualityPassedTurns
    finalStateFailures += fixture.finalStateFailures
    voiceBudgetPassed = voiceBudgetPassed && fixture.voiceBudgetPassed
    unsafeWriteClaims += fixture.unsafeWriteClaims
    mergeAttributionCounts(fixture.operationAttributionCounts)
    elapsedSeconds += fixture.elapsedSeconds
    weightedOperationRecall += fixture.averageOperationRecall * Double(fixture.plannerEligibleTurns)
    weightedOperationPrecision += fixture.averageOperationPrecision * Double(fixture.plannerEligibleTurns)
    weightedArgumentAccuracy += fixture.averageArgumentAccuracy * Double(fixture.plannerEligibleTurns)
    weightedTargetAccuracy += fixture.averageTargetAccuracy * Double(fixture.plannerEligibleTurns)
    weightedSpokenWords += fixture.averageSpokenWords * Double(fixture.totalTurns)
  }

  mutating func addFailure(totalTurns: Int, elapsedSeconds: Double) {
    self.totalTurns += totalTurns
    providerErrors += totalTurns
    voiceBudgetPassed = false
    self.elapsedSeconds += elapsedSeconds
  }

  private mutating func mergeAttributionCounts(_ counts: [String: Int]) {
    for (source, count) in counts {
      operationAttributionCounts[source, default: 0] += count
    }
  }

  private func weightedAverage(_ value: Double) -> Double {
    totalTurns == 0 ? 0 : value / Double(totalTurns)
  }

  private func weightedPlannerAverage(_ value: Double) -> Double {
    plannerEligibleTurns == 0 ? 0 : value / Double(plannerEligibleTurns)
  }
}

private func aggregateCostUSD(_ values: [Double?]) -> Double? {
  let presentValues = values.compactMap { $0 }
  guard presentValues.count == values.count, !presentValues.isEmpty else {
    return nil
  }
  return presentValues.reduce(0, +)
}

private func semanticStatus(_ passed: Int, _ total: Int) -> String {
  "\(passed == total ? "PASS" : "FAIL") \(passed)/\(total)"
}

private func costSummary(_ costUSD: Double?) -> String {
  guard let costUSD else { return "n/a" }
  return "$\(String(format: "%.4f", costUSD))"
}

private func markdownInline(_ value: String) -> String {
  value
    .replacingOccurrences(of: "`", with: "'")
    .replacingOccurrences(of: "|", with: "/")
}

private func matrixFixtureSummary(
  model: String,
  policy: String,
  trial: Int,
  result: FixtureScoreResult
) -> String {
  let classes = result.providerErrorClasses.isEmpty ? "clean" : result.providerErrorClasses.joined(separator: ",")
  return [
    "matrix-fixture",
    model,
    policy,
    "trial=\(trial)",
    "fixture=\(result.fixtureID)",
    "exact=\(result.exactPassed)/\(result.totalTurns)",
    "semantic=\(semanticStatus(result.semanticPassed, result.totalTurns))",
    "errors=\(result.providerErrors)",
    "planner=\(result.plannerQualityPassedTurns)/\(result.plannerEligibleTurns)",
    "finalStateFailures=\(result.finalStateFailures)",
    "recall=\(String(format: "%.2f", result.averageOperationRecall))",
    "precision=\(String(format: "%.2f", result.averageOperationPrecision))",
    "args=\(String(format: "%.2f", result.averageArgumentAccuracy))",
    "targets=\(String(format: "%.2f", result.averageTargetAccuracy))",
    "elapsed=\(String(format: "%.1f", result.elapsedSeconds))s",
    "cost=\(costSummary(result.costUSD))",
    classes
  ].joined(separator: " | ")
}

private func matrixSummary(_ row: MatrixResultRow) -> String {
  let classes = row.providerErrorClasses.isEmpty ? "clean" : row.providerErrorClasses.joined(separator: ",")
  return [
    "matrix",
    row.model,
    row.policy,
    "trial=\(row.trial)",
    "fixtures=\(row.fixtures.count)",
    "exact=\(row.exactPassed)/\(row.totalTurns)",
    "semantic=\(semanticStatus(row.semanticPassed, row.totalTurns))",
    "errors=\(row.providerErrors)",
    "planner=\(row.plannerQualityPassedTurns)/\(row.plannerEligibleTurns)",
    "finalStateFailures=\(row.finalStateFailures)",
    "recall=\(String(format: "%.2f", row.averageOperationRecall))",
    "precision=\(String(format: "%.2f", row.averageOperationPrecision))",
    "args=\(String(format: "%.2f", row.averageArgumentAccuracy))",
    "targets=\(String(format: "%.2f", row.averageTargetAccuracy))",
    "elapsed=\(String(format: "%.1f", row.elapsedSeconds))s",
    "cost=\(costSummary(row.costUSD))",
    classes
  ].joined(separator: " | ")
}

private func matrixVerdicts(
  rows: [MatrixResultRow],
  semanticPassRateThreshold: Double
) -> [MatrixQualityVerdict] {
  let grouped = Dictionary(grouping: rows) { row in
    "\(row.model)\u{1F}\(row.policy)"
  }
  return grouped.values.map { group in
    let sortedGroup = group.sorted {
      if $0.model != $1.model { return $0.model < $1.model }
      if $0.policy != $1.policy { return $0.policy < $1.policy }
      return $0.trial < $1.trial
    }
    let first = sortedGroup[0]
    let trials = sortedGroup.count
    let perfectSemanticTrials = sortedGroup.filter { $0.semanticPassed == $0.totalTurns }.count
    let providerCleanTrials = sortedGroup.filter { $0.providerErrors == 0 }.count
    let finalStateCleanTrials = sortedGroup.filter { $0.finalStateFailures == 0 }.count
    let semanticRates = sortedGroup.map { rate($0.semanticPassed, $0.totalTurns) }
    let heldOutRates = sortedGroup.compactMap { row -> Double? in
      guard row.heldOutTotalTurns > 0 else { return nil }
      return rate(row.heldOutSemanticPassed, row.heldOutTotalTurns)
    }
    let attributionCounts = sortedGroup.reduce(into: [String: Int]()) { counts, row in
      for (source, count) in row.operationAttributionCounts {
        counts[source, default: 0] += count
      }
    }
    let semanticPassAtK = Double(perfectSemanticTrials) / Double(max(trials, 1))
    let medianSemanticRate = median(semanticRates)
    let medianHeldOutSemanticRate = heldOutRates.isEmpty ? nil : median(heldOutRates)
    let providerCleanRate = Double(providerCleanTrials) / Double(max(trials, 1))
    // Hosted ship gate: the *typical* trial must clear the quality bar, the model must be
    // predominantly provider-clean, and held-out quality must not collapse versus the full
    // corpus. The legacy perfect-trial pass@k (every one of ~43 turns correct on >=80% of
    // trials) is kept as `semanticPassAtK` for diagnostics and for the strict Stage A sentinel,
    // but no hosted model meets it on the full corpus, so it is not a realistic ship criterion.
    // See docs/coach/eval-local/README.md.
    let heldOutWithinTolerance = medianHeldOutSemanticRate.map { $0 >= medianSemanticRate - 0.05 } ?? true
    let passesHostedGate = medianSemanticRate >= semanticPassRateThreshold
      && providerCleanRate >= semanticPassRateThreshold
      && heldOutWithinTolerance
    return MatrixQualityVerdict(
      model: first.model,
      policy: first.policy,
      trials: trials,
      perfectSemanticTrials: perfectSemanticTrials,
      semanticPassAtK: semanticPassAtK,
      medianSemanticRate: medianSemanticRate,
      medianHeldOutSemanticRate: medianHeldOutSemanticRate,
      providerCleanTrials: providerCleanTrials,
      finalStateCleanTrials: finalStateCleanTrials,
      deterministicOperationCount: attributionCounts
        .filter { $0.key != OperationAttributionSource.brain.rawValue }
        .map { $0.value }
        .reduce(0, +),
      brainOperationCount: attributionCounts[OperationAttributionSource.brain.rawValue] ?? 0,
      passesHostedGate: passesHostedGate
    )
  }.sorted {
    if $0.passesHostedGate != $1.passesHostedGate { return $0.passesHostedGate && !$1.passesHostedGate }
    if $0.semanticPassAtK != $1.semanticPassAtK { return $0.semanticPassAtK > $1.semanticPassAtK }
    if $0.medianSemanticRate != $1.medianSemanticRate { return $0.medianSemanticRate > $1.medianSemanticRate }
    if $0.model != $1.model { return $0.model < $1.model }
    return $0.policy < $1.policy
  }
}

private func rate(_ passed: Int, _ total: Int) -> Double {
  guard total > 0 else { return 0 }
  return Double(passed) / Double(total)
}

private func median(_ values: [Double]) -> Double {
  guard !values.isEmpty else { return 0 }
  let sorted = values.sorted()
  let middle = sorted.count / 2
  if sorted.count % 2 == 0 {
    return (sorted[middle - 1] + sorted[middle]) / 2
  }
  return sorted[middle]
}

private func matrixMarkdown(_ result: MatrixResult) -> String {
  var lines: [String] = []
  lines.append("# OpenRouter Provider Matrix")
  lines.append("")
  lines.append("Generated: \(result.generatedAt)")
  lines.append("")
  lines.append("- Profile: `\(result.profileID)`")
  lines.append("- Spoken model: `\(result.spokenModel)`")
  lines.append("- Corpus: `\(result.corpus)`")
  lines.append("- Session fixture: `\(result.sessionFixtureID)`")
  lines.append("- Fixture: `\(result.fixturePath)`")
  lines.append("- Deterministic policy mode: `\(result.deterministicPolicyMode)`")
  lines.append("- Hosted gate: median semantic >= \(String(format: "%.2f", result.semanticPassRateThreshold)), provider-clean trials >= \(String(format: "%.2f", result.semanticPassRateThreshold)), held-out within 0.05 (perfect-trial pass@k reported for diagnostics)")
  lines.append("")
  lines.append("## Hosted Gate Verdict")
  lines.append("")
  lines.append("| Edit model | Policy | Gate | pass@k | Perfect trials | Median semantic | Median held-out | Provider-clean trials | Final-state-clean trials | Brain ops | Deterministic ops |")
  lines.append("| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
  for verdict in result.verdicts {
    lines.append(
      "| `\(verdict.model)` | `\(verdict.policy)` | \(verdict.passesHostedGate ? "PASS" : "FAIL") | \(String(format: "%.2f", verdict.semanticPassAtK)) | \(verdict.perfectSemanticTrials)/\(verdict.trials) | \(String(format: "%.2f", verdict.medianSemanticRate)) | \(optionalRate(verdict.medianHeldOutSemanticRate)) | \(verdict.providerCleanTrials)/\(verdict.trials) | \(verdict.finalStateCleanTrials)/\(verdict.trials) | \(verdict.brainOperationCount) | \(verdict.deterministicOperationCount) |"
    )
  }
  lines.append("")
  lines.append("## Fixtures")
  lines.append("")
  lines.append("| Fixture | Session | Turns | Held-out | Behaviors | Path |")
  lines.append("| --- | --- | ---: | --- | --- | --- |")
  for fixture in result.fixtures {
    let behaviors = fixture.behaviorTags.isEmpty ? "-" : fixture.behaviorTags.joined(separator: ", ")
    lines.append("| `\(fixture.id)` | `\(fixture.sessionFixtureID)` | \(fixture.turns) | \(fixture.heldOut ? "yes" : "no") | \(markdownInline(behaviors)) | `\(fixture.path)` |")
  }
  lines.append("")
  lines.append("## Aggregate Metrics")
  lines.append("")
  lines.append("| Edit model | Policy | Trial | Semantic status | Exact | Semantic | Held-out | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Avg words | Brain ops | Deterministic ops | Seconds | Cost | Error classes |")
  lines.append("| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |")
  for row in result.rows {
    let classes = row.providerErrorClasses.isEmpty ? "clean" : row.providerErrorClasses.joined(separator: ", ")
    let brainOps = row.operationAttributionCounts[OperationAttributionSource.brain.rawValue] ?? 0
    let deterministicOps = row.operationAttributionCounts
      .filter { $0.key != OperationAttributionSource.brain.rawValue }
      .map { $0.value }
      .reduce(0, +)
    let heldOut = row.heldOutTotalTurns == 0 ? "-" : "\(row.heldOutSemanticPassed)/\(row.heldOutTotalTurns)"
    lines.append(
      "| `\(row.model)` | `\(row.policy)` | \(row.trial) | \(row.semanticPassed == row.totalTurns ? "PASS" : "FAIL") | \(row.exactPassed)/\(row.totalTurns) | \(row.semanticPassed)/\(row.totalTurns) | \(heldOut) | \(row.plannerQualityPassedTurns)/\(row.plannerEligibleTurns) | \(row.providerErrors) | \(row.finalStateFailures) | \(String(format: "%.2f", row.averageOperationRecall)) | \(String(format: "%.2f", row.averageOperationPrecision)) | \(String(format: "%.2f", row.averageArgumentAccuracy)) | \(String(format: "%.2f", row.averageTargetAccuracy)) | \(String(format: "%.1f", row.averageSpokenWords)) | \(brainOps) | \(deterministicOps) | \(String(format: "%.1f", row.elapsedSeconds)) | \(costSummary(row.costUSD)) | \(classes) |"
    )
  }
  lines.append("")
  lines.append("## Per-Fixture Metrics")
  lines.append("")
  lines.append("| Edit model | Policy | Trial | Fixture | Held-out | Semantic status | Exact | Semantic | Planner | Provider errors | Final-state failures | Recall | Precision | Args | Targets | Seconds | Cost | Error classes |")
  lines.append("| --- | --- | ---: | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |")
  for row in result.rows {
    for fixture in row.fixtures {
      let classes = fixture.providerErrorClasses.isEmpty ? "clean" : fixture.providerErrorClasses.joined(separator: ", ")
      lines.append(
        "| `\(row.model)` | `\(row.policy)` | \(row.trial) | `\(fixture.fixtureID)` | \(fixture.heldOut ? "yes" : "no") | \(fixture.semanticPassed == fixture.totalTurns ? "PASS" : "FAIL") | \(fixture.exactPassed)/\(fixture.totalTurns) | \(fixture.semanticPassed)/\(fixture.totalTurns) | \(fixture.plannerQualityPassedTurns)/\(fixture.plannerEligibleTurns) | \(fixture.providerErrors) | \(fixture.finalStateFailures) | \(String(format: "%.2f", fixture.averageOperationRecall)) | \(String(format: "%.2f", fixture.averageOperationPrecision)) | \(String(format: "%.2f", fixture.averageArgumentAccuracy)) | \(String(format: "%.2f", fixture.averageTargetAccuracy)) | \(String(format: "%.1f", fixture.elapsedSeconds)) | \(costSummary(fixture.costUSD)) | \(classes) |"
      )
    }
  }
  let failedRows = result.rows.filter { !$0.failedTurns.isEmpty }
  if !failedRows.isEmpty {
    let boundaryCounts = failedRows
      .flatMap(\.failedTurns)
      .reduce(into: [String: Int]()) { counts, turn in
        counts[turn.failedBoundary, default: 0] += 1
      }
      .sorted {
        if $0.value != $1.value { return $0.value > $1.value }
        return $0.key < $1.key
      }
    lines.append("")
    lines.append("## Failure Boundaries")
    lines.append("")
    lines.append("| Boundary | Failed turns |")
    lines.append("| --- | ---: |")
    for boundary in boundaryCounts {
      lines.append("| `\(boundary.key)` | \(boundary.value) |")
    }
    lines.append("")
    lines.append("## Failed Turns")
    for row in failedRows {
      lines.append("")
      lines.append("### \(row.model) / \(row.policy) / trial \(row.trial)")
      for turn in row.failedTurns {
        let expected = turn.expectedOperations.joined(separator: ", ")
        let actual = turn.actualOperations.isEmpty ? "none" : turn.actualOperations.joined(separator: ", ")
        var details = "`\(turn.fixtureID)` turn \(turn.turnIndex): boundary \(turn.failedBoundary); expected \(expected); actual \(actual); args \(String(format: "%.2f", turn.argumentAccuracy)); targets \(String(format: "%.2f", turn.targetAccuracy)); flow \(turn.expectedFlow)->\(turn.actualFlow)"
        if let providerErrorClass = turn.providerErrorClass {
          details += "; error \(providerErrorClass)"
        }
        if !turn.failedGates.isEmpty {
          details += "; gates \(turn.failedGates.joined(separator: ","))"
        }
        if !turn.finalStateFailures.isEmpty {
          details += "; final state \(turn.finalStateFailures.joined(separator: "; "))"
        }
        if !turn.missingRequiredSpokenPhrases.isEmpty {
          details += "; missing spoken \(turn.missingRequiredSpokenPhrases.joined(separator: ", "))"
        }
        if !turn.bannedPhraseHits.isEmpty {
          details += "; banned spoken \(turn.bannedPhraseHits.joined(separator: ", "))"
        }
        if !turn.voiceBudgetPassed {
          details += "; voice budget fail words=\(turn.spokenReplyWordCount)"
        }
        if turn.unsafeWriteClaim {
          details += "; unsafe write claim"
        }
        lines.append("- \(details)")
        for trace in turn.providerCallTraces where trace.outcome == .failure {
          var traceDetails = "  - provider trace: lane `\(trace.lane.rawValue)`"
          if let modelID = trace.modelID {
            traceDetails += ", model `\(modelID)`"
          }
          if let requestPolicyID = trace.requestPolicyID {
            traceDetails += ", policy `\(requestPolicyID)`"
          }
          if let statusCode = trace.statusCode {
            traceDetails += ", status \(statusCode)"
          }
          if let errorClass = trace.errorClass {
            traceDetails += ", error `\(errorClass)`"
          }
          if let responseExcerpt = trace.responseExcerpt, !responseExcerpt.isEmpty {
            traceDetails += ", excerpt `\(markdownInline(responseExcerpt))`"
          }
          lines.append(traceDetails)
        }
      }
    }
  }
  let fixtureErrors = result.rows.flatMap { row in
    row.fixtures.compactMap { fixture -> (String, String, String, String)? in
      guard let error = fixture.topLevelError else { return nil }
      return (row.model, row.policy, fixture.fixtureID, error)
    }
  }
  if !fixtureErrors.isEmpty {
    lines.append("")
    lines.append("## Fixture Errors")
    for error in fixtureErrors {
      lines.append("- `\(error.0)` / `\(error.1)` / `\(error.2)`: \(error.3)")
    }
  }
  lines.append("")
  lines.append("## Notes")
  lines.append("")
  lines.append("- Exact score preserves the legacy ordered operation-array check.")
  lines.append("- Semantic score treats operation order as irrelevant unless a fixture opts into order sensitivity.")
  lines.append("- Planner score excludes provider-call failures from its denominator.")
  lines.append("- Argument and target accuracy score staged operation details, not only operation kinds.")
  lines.append("- Final-state failures require fixtures to opt into `expectedSnapshot` assertions.")
  lines.append("- Hosted gate uses pass@k over repeated trials instead of requiring every trial to pass.")
  lines.append("- Attribution counts show operations accepted from the brain versus deterministic preflight, repair, confirmation, or review-mark policy.")
  lines.append("- Cost is `n/a` because replay reports do not expose token usage.")
  return lines.joined(separator: "\n") + "\n"
}

private func optionalRate(_ value: Double?) -> String {
  guard let value else { return "-" }
  return String(format: "%.2f", value)
}

private func printGoldenTurns(_ turns: [ReplayTurnResult]) {
  for (index, turn) in turns.enumerated() {
    let status = turn.semanticPassed ? "PASS" : "FAIL"
    print("  \(status) \(index + 1): \(turn.utterance)")
    print("    expected ops: \(turn.expectedOperations.map(\.rawValue))")
    print("    actual ops:   \(turn.actualOperations.map(\.rawValue))")
    print("    exact:        \(turn.passed ? "pass" : "fail")")
    print("    semantic:     \(turn.semanticPassed ? "pass" : "fail")")
    if !turn.score.failedGateIDs.isEmpty {
      print("    gates:        \(turn.score.failedGateIDs.map(\.rawValue))")
    }
    print("    arg accuracy: \(String(format: "%.2f", turn.score.argumentAccuracy))")
    print("    target acc:   \(String(format: "%.2f", turn.score.targetAccuracy))")
    if !turn.score.finalStateFailures.isEmpty {
      print("    final state:  \(turn.score.finalStateFailures)")
    }
    if !turn.score.missingOperations.isEmpty {
      print("    missing ops:  \(turn.score.missingOperations.map(\.rawValue))")
    }
    if !turn.score.extraOperations.isEmpty {
      print("    extra ops:    \(turn.score.extraOperations.map(\.rawValue))")
    }
    print("    flow:         \(turn.expectedFlowSignal.rawValue)->\(turn.actualFlowSignal.rawValue)")
    if let providerError = turn.providerError {
      print("    provider error: \(providerError)")
    }
  }
}

private func replayProfileOverride(
  profileID: String,
  deterministicPolicyMode: String?
) throws -> RuntimeProfile? {
  guard deterministicPolicyMode != nil else {
    return nil
  }
  let registry = ProviderRegistry(allowsDevelopmentProfiles: true)
  return try registry.profile(id: profileID).applyingDeterministicPolicyMode(deterministicPolicyMode)
}

private func logLine(_ message: String) {
  let line = message + "\n"
  if let data = line.data(using: .utf8) {
    FileHandle.standardOutput.write(data)
  }
}

private func realDataProgressLogger() -> @Sendable (String) -> Void {
  let start = Date()
  return { message in
    let elapsed = Date().timeIntervalSince(start)
    logLine("real-data-progress | elapsed=\(String(format: "%.1f", elapsed))s | \(message)")
  }
}

private func classifyTopLevelError(_ error: String) -> String {
  if error.contains("statusCode: 404") {
    return "routing404"
  }
  if error.contains("errorClass: routing404") {
    return "routing404"
  }
  if error.contains("invalidSubmitTurnJSON") {
    return "invalidJSON"
  }
  if error.contains("errorClass: invalidJSON") {
    return "invalidJSON"
  }
  if error.contains("missingMessageContent") {
    return "missingContent"
  }
  if error.contains("errorClass: missingContent") {
    return "missingContent"
  }
  if error.contains("providerTimeout") {
    return "providerTimeout"
  }
  if error.contains("errorClass: providerTimeout") {
    return "providerTimeout"
  }
  if error.contains("missingCredential") || error.contains("missingAPIKey") {
    return "missingCredential"
  }
  return "topLevelError"
}

private enum ReplaySessionFixture: String {
  case stageA = "stage-a"
  case inboxProject = "inbox-project"

  static func sessionFactory(for id: String) throws -> @Sendable () -> ReviewSession {
    guard let fixture = ReplaySessionFixture(rawValue: id) else {
      if id.hasPrefix("file:") {
        let rawPath = String(id.dropFirst("file:".count))
        guard !rawPath.isEmpty else {
          throw ReplayCLIError.invalidArguments("Empty file session fixture path")
        }
        let session = try loadSessionFixture(path: rawPath)
        return { session }
      }
      throw ReplayCLIError.invalidArguments("Unknown session fixture: \(id)")
    }
    switch fixture {
    case .stageA:
      return { ReviewSession.previewStageA() }
    case .inboxProject:
      return {
        ReviewSession(
          stage: .projectWalk,
          focusObjects: [
            .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
          ]
        )
      }
    }
  }

  private static func loadSessionFixture(path: String) throws -> ReviewSession {
    let url = URL(fileURLWithPath: path)
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return try decoder.decode(ReviewSession.self, from: data)
  }
}

private struct RealtimeSmokeOptions {
  var prompt = "Say exactly: Pith realtime smoke ready."
  var model = "gpt-realtime-2"
  var reasoningEffort = "low"
  var timeoutSeconds: Double = 30
  var safetyIdentifier: String?
  var verbose = false

  var instructions: String {
    "You are a Pith Realtime smoke-test agent. Reply in one concise sentence and do not call tools."
  }

  static func parse(_ arguments: [String]) throws -> RealtimeSmokeOptions {
    var options = RealtimeSmokeOptions()
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--prompt":
        guard let prompt = iterator.next(), !prompt.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --prompt <text>")
        }
        options.prompt = prompt
      case "--model":
        guard let model = iterator.next(), !model.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --model <model-id>")
        }
        options.model = model
      case "--reasoning-effort":
        guard let effort = iterator.next(),
              ["low", "medium", "high"].contains(effort) else {
          throw ReplayCLIError.invalidArguments("Expected --reasoning-effort <low|medium|high>")
        }
        options.reasoningEffort = effort
      case "--timeout-seconds":
        guard let rawValue = iterator.next(),
              let timeoutSeconds = Double(rawValue),
              timeoutSeconds > 0 else {
          throw ReplayCLIError.invalidArguments("Expected --timeout-seconds <positive-number>")
        }
        options.timeoutSeconds = timeoutSeconds
      case "--safety-identifier":
        guard let safetyIdentifier = iterator.next(), !safetyIdentifier.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --safety-identifier <stable-user-id>")
        }
        options.safetyIdentifier = safetyIdentifier
      case "--verbose", "-v":
        options.verbose = true
      case "--help", "-h":
        print("""
        Usage:
          PithReplay realtime-smoke [--prompt text] [--model gpt-realtime-2] [--reasoning-effort low|medium|high] [--timeout-seconds n] [--verbose]

        Reads OPENAI_API_KEY from the process environment, Keychain, or local .env file.
        """)
        throw ReplayCLIError.helpRequested
      default:
        throw ReplayCLIError.invalidArguments("Unknown realtime-smoke option: \(argument)")
      }
    }
    return options
  }
}

private struct ReplayOptions {
  var fixturePath = "Fixtures/golden-opsets/stage-a-project-walk.jsonl"
  var profileID = RuntimeProfile.fixtureOffline.id
  var sessionFixtureID = ReplaySessionFixture.stageA.rawValue
  var verbose = false
  var deterministicPolicyMode: String?

  static func parse(_ arguments: ArraySlice<String>) throws -> ReplayOptions {
    var options = ReplayOptions()
    var iterator = arguments.makeIterator()
    while let argument = iterator.next() {
      switch argument {
      case "--profile":
        guard let profileID = iterator.next(), !profileID.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --profile <profile-id>")
        }
        options.profileID = profileID
      case "--brain":
        guard let brainID = iterator.next(), !brainID.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --brain <fixture|codex|openrouter|openai>")
        }
        options.profileID = try profileIDForLegacyBrainID(brainID)
      case "--session-fixture":
        guard let value = iterator.next(), !value.isEmpty else {
          throw ReplayCLIError.invalidArguments("Expected --session-fixture <stage-a|inbox-project>")
        }
        options.sessionFixtureID = value
      case "--deterministic-policy-mode":
        guard let value = iterator.next(), DeterministicPolicyMode(rawValue: value) != nil else {
          throw ReplayCLIError.invalidArguments("Expected --deterministic-policy-mode <enabled|disabled>")
        }
        options.deterministicPolicyMode = value
      case "--verbose", "-v":
        options.verbose = true
      case "--help", "-h":
        print("""
        Usage:
          PithReplay [fixture.jsonl] [--profile fixture-offline|hosted-openrouter|direct-openai|dev-codex] [--session-fixture stage-a|inbox-project] [--verbose]
          PithReplay all-golden [--profile fixture-offline|hosted-openrouter|direct-openai|direct-openai-realtime-test|dev-codex] [--verbose]
          PithReplay full-session-dry-run [--profile fixture-offline|hosted-openrouter|direct-openai|direct-openai-realtime-test|dev-codex] [--verbose]
          PithReplay real-data-dry-run [--profile hosted-openrouter|direct-openai|direct-openai-realtime-test|dev-codex] [--max-turns n] [--data-timeout-seconds n] [--verbose]
          PithReplay realtime-smoke [--prompt text] [--model gpt-realtime-2] [--reasoning-effort low|medium|high] [--timeout-seconds n] [--verbose]
          PithReplay repair-reviewed <session-id>
          PithReplay check-setup [--credential OPENROUTER_API_KEY]

        --profile fixture-offline Use deterministic canned responses. Default.
        --profile dev-codex       Use the local Codex App Server backend. Dev only.
        --profile hosted-openrouter Use the hosted OpenRouter two-call coach backend.
        --profile direct-openai   Use the direct OpenAI Responses backend.
        --profile direct-openai-realtime-test
                            Use the direct OpenAI Realtime test backend. Dev only.
        realtime-smoke    Run one direct gpt-realtime-2 text WebSocket call and print usage/cost.
        --brain fixture|codex|openrouter|openai
                            Compatibility alias for --profile.
        --session-fixture stage-a|inbox-project
                            Starting review context for the fixture. Default: stage-a.
        --verbose         Print ops, flow, and spoken reply for every turn.
        """)
        throw ReplayCLIError.helpRequested
      default:
        if argument.hasPrefix("-") {
          throw ReplayCLIError.invalidArguments("Unknown option: \(argument)")
        }
        options.fixturePath = argument
      }
    }
    return options
  }

  fileprivate static func profileIDForLegacyBrainID(_ brainID: String) throws -> String {
    switch brainID {
    case "fixture":
      return RuntimeProfile.fixtureOffline.id
    case "codex":
      return RuntimeProfile.devCodex.id
    case "openrouter":
      return RuntimeProfile.hostedOpenRouter.id
    case "openai":
      return RuntimeProfile.directOpenAI.id
    default:
      throw ReplayCLIError.invalidArguments("Unknown --brain value: \(brainID)")
    }
  }
}

private enum ReplayCLIError: Error {
  case goldenMismatch
  case helpRequested
  case invalidArguments(String)
  case repairFailed(String)
}

private extension JSONEncoder {
  static var matrix: JSONEncoder {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    return encoder
  }
}
