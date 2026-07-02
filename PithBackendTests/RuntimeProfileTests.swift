import XCTest
@testable import PithBackend
@testable import PithCore
@testable import PithIntegrations

final class RuntimeProfileTests: XCTestCase {
  func testDevelopmentProfileRequiresExplicitEnablement() throws {
    let registry = ProviderRegistry(allowsDevelopmentProfiles: false)

    XCTAssertThrowsError(try registry.profile(id: RuntimeProfile.devCodex.id)) { error in
      XCTAssertEqual(error as? ProviderRegistryError, .developmentProfileDisabled(RuntimeProfile.devCodex.id))
    }
    XCTAssertThrowsError(try registry.profile(id: RuntimeProfile.directOpenAIRealtimeTest.id)) { error in
      XCTAssertEqual(
        error as? ProviderRegistryError,
        .developmentProfileDisabled(RuntimeProfile.directOpenAIRealtimeTest.id)
      )
    }
  }

  func testRealtimeProfileIsDevOnlyRealtimeAudioAndCredentialBacked() throws {
    let profile = try ProviderRegistry(allowsDevelopmentProfiles: true).profile(
      id: RuntimeProfile.directOpenAIRealtimeTest.id
    )

    XCTAssertEqual(profile.spokenBrain.providerID, ProviderID.openAIRealtime)
    XCTAssertEqual(profile.editBrain.providerID, ProviderID.openAIRealtime)
    XCTAssertEqual(profile.spokenBrain.modelID, "gpt-realtime-2")
    XCTAssertEqual(profile.voice.transcriptionProviderID, ProviderID.openAIRealtime)
    XCTAssertEqual(profile.voice.synthesisProviderID, ProviderID.openAIRealtime)
    XCTAssertEqual(profile.voice.turnModeID, TurnModeID.realtimeConversation)
    XCTAssertTrue(profile.developmentOnly)
    XCTAssertTrue(profile.spokenBrain.capability.supportsStreaming)
    XCTAssertTrue(profile.spokenBrain.capability.requiresCredential)
    // Planning helpers on, matching hosted — advances must stamp review marks.
    XCTAssertEqual(profile.deterministicPolicyMode, .enabled)
  }

  func testRuntimeProfileRoundTripsProviderComponents() throws {
    let profile = RuntimeProfile.hostedOpenRouter
    let data = try JSONEncoder().encode(profile)
    let decoded = try JSONDecoder().decode(RuntimeProfile.self, from: data)

    XCTAssertEqual(decoded, profile)
    XCTAssertEqual(decoded.spokenBrain.providerID, ProviderID.openRouter)
    XCTAssertEqual(decoded.editBrain.providerID, ProviderID.openRouter)
    XCTAssertEqual(decoded.voice.transcriptionProviderID, ProviderID.parakeetCppSTT)
  }

  func testOpenRouterProfileAppliesBrainModelOverride() {
    let profile = RuntimeProfile.hostedOpenRouter.applyingBrainModelOverride(
      "x-ai/grok-build-0.1",
      providerID: ProviderID.openRouter
    )

    XCTAssertEqual(profile.spokenBrain.modelID, "x-ai/grok-build-0.1")
    XCTAssertEqual(profile.editBrain.modelID, "x-ai/grok-build-0.1")
  }

  func testOpenRouterProfileAppliesSplitBrainModelOverrides() {
    let profile = RuntimeProfile.hostedOpenRouter.applyingBrainModelOverrides(
      defaultModelID: "mistralai/devstral-2512",
      spokenModelID: "google/gemma-4-31b-it",
      editModelID: "mistralai/mistral-large-2512",
      providerID: ProviderID.openRouter
    )

    XCTAssertEqual(profile.spokenBrain.modelID, "google/gemma-4-31b-it")
    XCTAssertEqual(profile.editBrain.modelID, "mistralai/mistral-large-2512")
  }

  func testBrainModelOverrideIgnoresBlankValues() {
    let profile = RuntimeProfile.hostedOpenRouter.applyingBrainModelOverride(
      "   ",
      providerID: ProviderID.openRouter
    )

    XCTAssertEqual(profile, .hostedOpenRouter)
  }

  func testOpenRouterProviderRequiresCredential() async {
    let factory = BrainProviderFactory(credentialStore: DictionaryCredentialStore(values: [:]))

    do {
      _ = try await factory.makeBrain(profile: .hostedOpenRouter)
      XCTFail("Expected missing credential")
    } catch let error as CredentialStoreError {
      XCTAssertEqual(error, .missingCredential("OPENROUTER_API_KEY"))
    } catch {
      XCTFail("Unexpected error: \(error)")
    }
  }

  func testOpenAIRealtimeProviderRequiresCredential() async {
    let factory = BrainProviderFactory(credentialStore: DictionaryCredentialStore(values: [:]))

    do {
      _ = try await factory.makeBrain(profile: .directOpenAIRealtimeTest)
      XCTFail("Expected missing credential")
    } catch let error as CredentialStoreError {
      XCTAssertEqual(error, .missingCredential("OPENAI_API_KEY"))
    } catch {
      XCTFail("Unexpected error: \(error)")
    }
  }

  func testCredentialNormalizerAcceptsCommonPastedAuthHeaderShapes() {
    XCTAssertEqual(
      CredentialNormalizer.normalized("  sk-or-v1-example\n"),
      "sk-or-v1-example"
    )
    XCTAssertEqual(
      CredentialNormalizer.normalized("Bearer sk-or-v1-example"),
      "sk-or-v1-example"
    )
    XCTAssertEqual(
      CredentialNormalizer.normalized("Authorization: Bearer sk-or-v1-example"),
      "sk-or-v1-example"
    )
    XCTAssertNil(CredentialNormalizer.normalized("  "))
  }

  func testDotEnvCredentialStoreReadsQuotedAndExportedValues() async throws {
    let store = DotEnvCredentialStore(fileURLs: [])
    let contents = """
    # local dev credentials
    export OPENAI_API_KEY="Bearer sk-test-openai"
    OPENROUTER_API_KEY='sk-test-openrouter'
    """

    XCTAssertEqual(
      store.credential(named: "OPENAI_API_KEY", in: contents),
      "sk-test-openai"
    )
    XCTAssertEqual(
      store.credential(named: "OPENROUTER_API_KEY", in: contents),
      "sk-test-openrouter"
    )
  }

  func testAppRuntimeAppliesOpenRouterModelAndPolicySelection() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: RuntimeProfile.hostedOpenRouter.id,
      useLocalVoice: false,
      credentialStore: DictionaryCredentialStore(values: ["OPENROUTER_API_KEY": "test-key"]),
      openRouterSpokenModelID: "google/gemini-2.5-flash",
      openRouterEditModelID: "google/gemini-2.5-flash",
      openRouterEditRequestPolicy: OpenRouterRequestPolicy(id: .schemaNoReasoningParam),
      openRouterModelCatalogSnapshot: Self.openRouterCatalogSnapshot()
    )

    XCTAssertEqual(runtime.profile.id, RuntimeProfile.hostedOpenRouter.id)
    XCTAssertEqual(runtime.profile.spokenBrain.modelID, "google/gemini-2.5-flash")
    XCTAssertEqual(runtime.profile.editBrain.modelID, "google/gemini-2.5-flash")
    XCTAssertNil(runtime.turnControllerProvider)
  }

  func testHostedProfileDefaultsToSchemaNoReasoningEditPolicy() {
    // Hosted default is google/gemini-3.1-flash-lite, whose structured output only stays valid
    // under schema-no-reasoning-param (reasoning policies corrupt its submit-turn JSON).
    XCTAssertEqual(
      RuntimeProfile.hostedOpenRouter.editRequestPolicyID,
      OpenRouterRequestPolicy.ID.schemaNoReasoningParam.rawValue
    )
  }

  func testAppRuntimeResolvesHostedSchemaNoReasoningEditPolicyByDefault() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: RuntimeProfile.hostedOpenRouter.id,
      useLocalVoice: false,
      credentialStore: DictionaryCredentialStore(values: ["OPENROUTER_API_KEY": "test-key"]),
      openRouterModelCatalogSnapshot: Self.openRouterCatalogSnapshot()
    )

    XCTAssertEqual(runtime.openRouterEditPolicyID, "schema-no-reasoning-param")
  }

  func testAppRuntimeExplicitEditPolicyOverridesHostedDefault() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: RuntimeProfile.hostedOpenRouter.id,
      useLocalVoice: false,
      credentialStore: DictionaryCredentialStore(values: ["OPENROUTER_API_KEY": "test-key"]),
      openRouterEditRequestPolicy: OpenRouterRequestPolicy(id: .schemaNoReasoningParam),
      openRouterModelCatalogSnapshot: Self.openRouterCatalogSnapshot()
    )

    XCTAssertEqual(runtime.openRouterEditPolicyID, "schema-no-reasoning-param")
  }

  func testAppRuntimeAutoSelectsOpenRouterWhenCredentialExists() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: nil,
      useLocalVoice: false,
      credentialStore: DictionaryCredentialStore(values: ["OPENROUTER_API_KEY": "test-key"]),
      openRouterModelCatalogSnapshot: Self.openRouterCatalogSnapshot()
    )

    XCTAssertEqual(runtime.profile.id, RuntimeProfile.hostedOpenRouter.id)
    XCTAssertEqual(runtime.profile.spokenBrain.providerID, ProviderID.openRouter)
    XCTAssertEqual(runtime.profile.editBrain.providerID, ProviderID.openRouter)
    XCTAssertNil(runtime.turnControllerProvider)
  }

  func testAppRuntimeAutoSelectsResponsesNotRealtimeWhenOnlyOpenAIKeyExists() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: nil,
      useLocalVoice: false,
      credentialStore: DictionaryCredentialStore(values: ["OPENAI_API_KEY": "test-key"])
    )

    XCTAssertEqual(runtime.profile.id, RuntimeProfile.directOpenAI.id)
    XCTAssertEqual(runtime.profile.spokenBrain.providerID, ProviderID.openAIResponses)
    XCTAssertNil(runtime.turnControllerProvider)
  }

  func testAppRuntimeCanOptIntoRealtimeProfileWithDevProfilesEnabled() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: RuntimeProfile.directOpenAIRealtimeTest.id,
      useLocalVoice: false,
      allowsDevelopmentProfiles: true,
      credentialStore: DictionaryCredentialStore(values: ["OPENAI_API_KEY": "test-key"])
    )

    XCTAssertEqual(runtime.profile.id, RuntimeProfile.directOpenAIRealtimeTest.id)
    XCTAssertEqual(runtime.profile.spokenBrain.providerID, ProviderID.openAIRealtime)
    XCTAssertNil(runtime.turnControllerProvider)
    XCTAssertNil(runtime.speechSynthesizer)
    XCTAssertNotNil(runtime.realtimeSessionProvider)
    XCTAssertEqual(runtime.profile.voice.turnModeID, TurnModeID.realtimeConversation)
  }

  func testAppRuntimeUsesRealtimeAudioControllerForRealtimeProfile() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: RuntimeProfile.directOpenAIRealtimeTest.id,
      useLocalVoice: true,
      allowsDevelopmentProfiles: true,
      credentialStore: DictionaryCredentialStore(values: ["OPENAI_API_KEY": "test-key"])
    )

    XCTAssertEqual(runtime.profile.id, RuntimeProfile.directOpenAIRealtimeTest.id)
    XCTAssertEqual(runtime.profile.spokenBrain.providerID, ProviderID.openAIRealtime)
    XCTAssertNil(runtime.turnControllerProvider)
    XCTAssertNil(runtime.speechSynthesizer)
    XCTAssertNotNil(runtime.realtimeSessionProvider)
    XCTAssertEqual(runtime.profile.voice.turnModeID, TurnModeID.realtimeConversation)
  }

  func testAppRuntimeRejectsStrictOpenRouterModelWithoutSchemaSupport() {
    XCTAssertThrowsError(
      try AppBackendFactory.makeRuntime(
        profileID: RuntimeProfile.hostedOpenRouter.id,
        useLocalVoice: false,
        credentialStore: DictionaryCredentialStore(values: ["OPENROUTER_API_KEY": "test-key"]),
        openRouterSpokenModelID: "test/no-schema",
        openRouterEditModelID: "test/no-schema",
        openRouterEditRequestPolicy: OpenRouterRequestPolicy(id: .strictExcludeReasoning),
        openRouterModelCatalogSnapshot: Self.openRouterCatalogSnapshot()
      )
    ) { error in
      XCTAssertEqual(
        error as? AppBackendFactoryError,
        .openRouterModelMissingRequiredParameter(modelID: "test/no-schema", parameter: "response_format")
      )
    }
  }

  private static func openRouterCatalogSnapshot() -> OpenRouterModelCatalogSnapshot {
    OpenRouterModelCatalogSnapshot(data: [
      OpenRouterModelMetadata(
        id: "google/gemma-4-31b-it",
        supportedParameters: ["max_tokens", "response_format", "temperature", "reasoning"]
      ),
      OpenRouterModelMetadata(
        id: "google/gemini-2.5-flash",
        supportedParameters: ["max_tokens", "response_format", "temperature", "reasoning"]
      ),
      OpenRouterModelMetadata(
        id: "z-ai/glm-5.2",
        supportedParameters: ["max_tokens", "response_format", "temperature", "reasoning"]
      ),
      OpenRouterModelMetadata(
        id: "google/gemini-3.1-flash-lite",
        supportedParameters: ["max_tokens", "response_format", "temperature", "reasoning"]
      ),
      OpenRouterModelMetadata(
        id: "test/no-schema",
        supportedParameters: ["max_tokens", "temperature"]
      )
    ])
  }
}

final class InProcessReviewBackendTests: XCTestCase {
  func testSeedRecordsProfileAndProviderTrace() async throws {
    let session = ReviewSession.previewStageA()
    let store = InMemorySessionStore(session: session)
    let backend = InProcessReviewBackend(
      session: session,
      brain: FixtureCoachBrain(),
      store: store,
      commitCoordinator: CommitCoordinator(applier: PreviewBackendTestApplier()),
      profile: .fixtureOffline
    )

    _ = try await backend.seedConversation("Start the review.")
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertTrue(loaded?.events.contains {
      $0.name == "backend.profile.selected" && $0.metadata["profileID"] == RuntimeProfile.fixtureOffline.id
    } == true)
    XCTAssertTrue(loaded?.events.contains {
      $0.name == "backend.providerTrace" && $0.metadata["providerID"] == ProviderID.fixture
    } == true)
  }

  func testBackendReplayRunnerUsesProfileContract() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Call the plumber and mark tile done",
        expectedOperations: [.createNextAction, .markTaskDone],
        expectedFlowSignal: .stay
      )
    ]

    let report = try await BackendReplayRunner(profileID: RuntimeProfile.fixtureOffline.id).run(cases)

    XCTAssertEqual(report.profileID, RuntimeProfile.fixtureOffline.id)
    XCTAssertEqual(report.replayReport.passedCount, 1)
    XCTAssertEqual(report.scorecard.totalTurns, 1)
  }

  func testFixtureOfflineClarifiesVagueLookingIntoPhrasing() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Looking into the installed-app startup problem",
        expectedOperations: [],
        expectedFlowSignal: .clarify,
        bannedSpokenPhrases: ["staged", "saved", "applied"]
      )
    ]

    let report = try await BackendReplayRunner(profileID: RuntimeProfile.fixtureOffline.id).run(cases)

    XCTAssertEqual(report.replayReport.semanticPassedCount, 1)
    XCTAssertEqual(report.scorecard.averageOperationPrecision, 1)
    XCTAssertEqual(report.scorecard.providerErrorCount, 0)
  }

  func testBackendReplayRunnerEnforcesRequiredSpokenPhrases() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Looking into the installed-app startup problem",
        expectedOperations: [],
        expectedFlowSignal: .clarify,
        requiredSpokenPhrases: ["not a phrase the fixture brain says"]
      )
    ]

    let report = try await BackendReplayRunner(profileID: RuntimeProfile.fixtureOffline.id).run(cases)

    XCTAssertEqual(report.scorecard.totalTurns, 1)
    XCTAssertEqual(report.scorecard.semanticPassedTurns, 0)
    XCTAssertEqual(
      report.replayReport.turns.first?.missingRequiredSpokenPhrases,
      ["not a phrase the fixture brain says"]
    )
  }

  func testFixtureOfflineRunsCommittedGoldenCorpus() async throws {
    let manifestFixtures = try manifestFixtures()
    let fixtures = try fixtureOfflineSmokeManifestFixtures()
    let hostedOnlyFixtures = manifestFixtures.filter { !$0.runsInFixtureOfflineSmoke }

    var totalTurns = 0
    var semanticPassedTurns = 0

    for fixture in fixtures {
      let cases = try GoldenTurnCase.loadJSONL(from: fixture.fixtureURL)
      XCTAssertFalse(cases.isEmpty, "\(fixture.path) should contain at least one replay turn")
      let session = try reviewSession(forManifestFixtureID: fixture.sessionFixtureID)

      let report = try await BackendReplayRunner(
        profileID: RuntimeProfile.fixtureOffline.id,
        credentialStore: FailingCredentialStore(),
        sessionFactory: { session }
      ).run(cases)
      totalTurns += report.scorecard.totalTurns
      semanticPassedTurns += report.scorecard.semanticPassedTurns

      XCTAssertEqual(report.profileID, RuntimeProfile.fixtureOffline.id)
      XCTAssertEqual(report.replayReport.turns.count, cases.count)
      XCTAssertEqual(report.scorecard.totalTurns, cases.count)
      XCTAssertEqual(report.scorecard.providerErrorCount, 0)
      XCTAssertEqual(
        report.scorecard.semanticPassedTurns,
        report.scorecard.totalTurns,
        "\(fixture.path) should pass fixture-offline replay"
      )
      XCTAssertEqual(report.scorecard.averageOperationRecall, 1)
      XCTAssertEqual(report.scorecard.averageOperationPrecision, 1)
      XCTAssertEqual(report.scorecard.averageArgumentAccuracy, 1)
      XCTAssertEqual(report.scorecard.averageTargetAccuracy, 1)
      XCTAssertTrue(report.scorecard.voiceBudgetPassed)
    }

    let hostedTotalTurns = try manifestFixtures.reduce(0) { total, fixture in
      total + (try GoldenTurnCase.loadJSONL(from: fixture.fixtureURL)).count
    }

    XCTAssertEqual(totalTurns, 42)
    XCTAssertEqual(hostedOnlyFixtures.count, 1)
    XCTAssertTrue(hostedOnlyFixtures.allSatisfy(\.heldOut))
    XCTAssertEqual(hostedTotalTurns, 43)
    XCTAssertEqual(semanticPassedTurns, totalTurns)
  }

  func testFixtureOfflineFailsSemanticReplayWhenNonStageACorpusArgumentsDrift() async throws {
    let fixture = try XCTUnwrap(try manifestFixture(pathSuffix: "transcript-ground-truth-regressions.jsonl"))
    var cases = try GoldenTurnCase.loadJSONL(from: fixture.fixtureURL)
    XCTAssertEqual(cases.count, 1)
    let session = try reviewSession(forManifestFixtureID: fixture.sessionFixtureID)

    cases[0].expectedOperationAssertions[0].title = "Wrong project name"
    cases[0].expectedOperationAssertions[0].target = "currentProject"

    let report = try await BackendReplayRunner(
      profileID: RuntimeProfile.fixtureOffline.id,
      credentialStore: FailingCredentialStore(),
      sessionFactory: { session }
    ).run(cases)

    XCTAssertEqual(report.scorecard.totalTurns, 1)
    XCTAssertEqual(report.replayReport.turns.first?.score.exactMatchPassed, true)
    XCTAssertEqual(report.scorecard.semanticPassedTurns, 0)
    XCTAssertLessThan(report.scorecard.averageArgumentAccuracy, 1)
    XCTAssertLessThan(report.scorecard.averageTargetAccuracy, 1)
    XCTAssertEqual(report.scorecard.providerErrorCount, 0)
  }

  func testFixtureCoachBrainDoesNotKnowOffScriptDueDateCase() async throws {
    let cases = [
      GoldenTurnCase(
        utterance: "Change the due date on this action to next Friday.",
        expectedOperations: [.setDueDate],
        expectedFlowSignal: .stay,
        expectedOperationAssertions: [
          ExpectedOperationAssertion(op: .setDueDate, target: "currentTask", dateSource: "utterance")
        ]
      )
    ]
    let report = try await BackendReplayRunner(
      profileID: RuntimeProfile.fixtureOffline.id,
      profileOverride: fixtureBrainOnlyProfile(),
      credentialStore: FailingCredentialStore(),
      sessionFactory: {
        ReviewSession(
          stage: .projectWalk,
          focusObjects: [
            .project(
              ProjectSnapshot(
                id: "held_out_due_project",
                name: "Held-out due-date project",
                folder: "Harness",
                remainingTaskCount: 1,
                tasks: [
                  TaskSnapshot(id: "held_out_due_task", name: "Check the hosted gate")
                ]
              )
            )
          ]
        )
      }
    ).run(cases)

    XCTAssertEqual(report.scorecard.totalTurns, 1)
    XCTAssertEqual(report.scorecard.providerErrorCount, 0)
    XCTAssertEqual(report.scorecard.semanticPassedTurns, 0)
    XCTAssertFalse(report.replayReport.passed)
    let turn = try XCTUnwrap(report.replayReport.turns.first)
    XCTAssertLessThan(turn.score.operationRecall, 1)
    XCTAssertLessThan(turn.score.argumentAccuracy, 1)
  }

  func testFixtureCoachBrainDoesNotKnowHeldOutManifestFixtures() async throws {
    let heldOutFixtures = try manifestFixtures().filter(\.heldOut)
    XCTAssertFalse(heldOutFixtures.isEmpty)

    for fixture in heldOutFixtures {
      let cases = try GoldenTurnCase.loadJSONL(from: fixture.fixtureURL)
      let session = try reviewSession(forManifestFixtureID: fixture.sessionFixtureID)
      let report = try await BackendReplayRunner(
        profileID: RuntimeProfile.fixtureOffline.id,
        profileOverride: fixtureBrainOnlyProfile(),
        credentialStore: FailingCredentialStore(),
        sessionFactory: { session }
      ).run(cases)

      XCTAssertEqual(
        report.scorecard.semanticPassedTurns,
        0,
        "\(fixture.id) must not pass fixture-offline; held-out answers must stay unknown to FixtureCoachBrain"
      )
    }
  }

  func testProviderScorecardCountsProviderErrors() {
    let scorecard = ProviderScorecard(
      turns: [
        ReplayTurnResult(
          utterance: "Call plumber",
          expectedOperations: [.createNextAction],
          actualOperations: [],
          expectedFlowSignal: .stay,
          actualFlowSignal: .stay,
          actualSpokenReply: "",
          bannedSpokenPhrases: [],
          providerError: "timeout"
        )
      ]
    )

    XCTAssertEqual(scorecard.providerErrorCount, 1)
    XCTAssertEqual(scorecard.passedTurns, 0)
  }

  func testProviderScorecardExcludesProviderErrorsFromPlannerAverages() {
    let scorecard = ProviderScorecard(
      turns: [
        ReplayTurnResult(
          utterance: "Timeout turn",
          expectedOperations: [.createNextAction],
          actualOperations: [],
          expectedFlowSignal: .stay,
          actualFlowSignal: .stay,
          actualSpokenReply: "",
          bannedSpokenPhrases: [],
          providerError: "providerTimeout(seconds: 90.0)"
        ),
        ReplayTurnResult(
          utterance: "Planner turn",
          expectedOperations: [.createNextAction],
          actualOperations: [.createNextAction],
          expectedFlowSignal: .stay,
          actualFlowSignal: .stay,
          actualSpokenReply: "Staged the next action.",
          bannedSpokenPhrases: []
        )
      ]
    )

    XCTAssertEqual(scorecard.providerErrorCount, 1)
    XCTAssertEqual(scorecard.plannerEligibleTurns, 1)
    XCTAssertEqual(scorecard.averageOperationRecall, 1)
    XCTAssertEqual(scorecard.averageOperationPrecision, 1)
    XCTAssertEqual(scorecard.averageArgumentAccuracy, 1)
    XCTAssertEqual(scorecard.averageTargetAccuracy, 1)
  }
}

private struct PreviewBackendTestApplier: OperationApplier {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    AppliedOperation(stagedRef: operation.ref, sink: "Preview", externalID: operation.targetID, verified: true)
  }
}

private struct FailingCredentialStore: CredentialStore {
  func credential(named name: String) async throws -> String? {
    throw UnexpectedCredentialAccessError.credentialRead(name)
  }
}

private enum UnexpectedCredentialAccessError: Error, Equatable {
  case credentialRead(String)
}

private func fixtureBrainOnlyProfile() -> RuntimeProfile {
  var profile = RuntimeProfile.fixtureOffline
  profile.deterministicPolicyMode = .disabled
  return profile
}

private struct CorpusManifest: Decodable {
  var fixtures: [CorpusManifestFixture]
}

private struct CorpusManifestFixture: Decodable {
  var id: String
  var path: String
  var sessionFixtureID: String
  var heldOut: Bool
  var fixtureOfflineSmoke: Bool?

  private enum CodingKeys: String, CodingKey {
    case id
    case path
    case sessionFixtureID = "session_fixture_id"
    case heldOut = "held_out"
    case fixtureOfflineSmoke = "fixture_offline_smoke"
  }
}

private func manifestFixtures() throws -> [CorpusManifestFixture] {
  let manifestURL = goldenFixtureDirectoryURL().appendingPathComponent("corpus-manifest.json")
  let manifest = try JSONDecoder().decode(CorpusManifest.self, from: Data(contentsOf: manifestURL))
  guard !manifest.fixtures.isEmpty else {
    throw ManifestFixtureError.emptyManifest
  }
  return manifest.fixtures
}

private func fixtureOfflineSmokeManifestFixtures() throws -> [CorpusManifestFixture] {
  let fixtures = try manifestFixtures().filter(\.runsInFixtureOfflineSmoke)
  try fixtures.forEach { try $0.validateGoldenFixturePath() }
  return fixtures
}

private func manifestFixture(pathSuffix: String) throws -> CorpusManifestFixture? {
  let fixtures = try manifestFixtures()
  return fixtures.first { $0.path.hasSuffix(pathSuffix) }
}

private func repositoryRootURL() -> URL {
  goldenFixtureDirectoryURL()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
}

private func sessionFixture(named fileName: String) throws -> ReviewSession {
  let url = goldenFixtureDirectoryURL()
    .deletingLastPathComponent()
    .appendingPathComponent("session-fixtures")
    .appendingPathComponent(fileName)
  let decoder = JSONDecoder()
  decoder.dateDecodingStrategy = .iso8601
  let data = try Data(contentsOf: url)
  return try decoder.decode(ReviewSession.self, from: data)
}

private func reviewSession(forManifestFixtureID sessionFixtureID: String) throws -> ReviewSession {
  if sessionFixtureID == "stage-a" {
    return ReviewSession.previewStageA()
  }
  if sessionFixtureID == "inbox-project" {
    return ReviewSession(
      stage: .projectWalk,
      focusObjects: [
        .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
      ]
    )
  }
  if sessionFixtureID.hasPrefix("file:") {
    let path = String(sessionFixtureID.dropFirst("file:".count))
    return try sessionFixture(named: URL(fileURLWithPath: path).lastPathComponent)
  }
  throw ManifestFixtureError.unsupportedSessionFixture(sessionFixtureID)
}

private enum ManifestFixtureError: Error, Equatable {
  case emptyManifest
  case invalidFixturePath(String)
  case unsupportedSessionFixture(String)
}

private extension CorpusManifestFixture {
  var fixtureURL: URL {
    repositoryRootURL().appendingPathComponent(path)
  }

  var runsInFixtureOfflineSmoke: Bool {
    fixtureOfflineSmoke != false
  }

  func validateGoldenFixturePath() throws {
    guard path.hasPrefix("Fixtures/golden-opsets/"),
          URL(fileURLWithPath: path).pathExtension == "jsonl" else {
      throw ManifestFixtureError.invalidFixturePath(path)
    }
  }
}

private func goldenFixtureDirectoryURL() -> URL {
  URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .appendingPathComponent("Fixtures/golden-opsets")
}
