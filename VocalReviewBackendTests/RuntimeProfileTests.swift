import XCTest
@testable import VocalReviewBackend
@testable import VocalReviewCore
@testable import VocalReviewIntegrations

final class RuntimeProfileTests: XCTestCase {
  func testDevelopmentProfileRequiresExplicitEnablement() throws {
    let registry = ProviderRegistry(allowsDevelopmentProfiles: false)

    XCTAssertThrowsError(try registry.profile(id: RuntimeProfile.devCodex.id)) { error in
      XCTAssertEqual(error as? ProviderRegistryError, .developmentProfileDisabled(RuntimeProfile.devCodex.id))
    }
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

  func testAppRuntimeAppliesOpenRouterModelAndPolicySelection() throws {
    let runtime = try AppBackendFactory.makeRuntime(
      profileID: RuntimeProfile.hostedOpenRouter.id,
      useLocalVoice: false,
      credentialStore: DictionaryCredentialStore(values: ["OPENROUTER_API_KEY": "test-key"]),
      openRouterSpokenModelID: "google/gemini-2.5-flash",
      openRouterEditModelID: "google/gemini-2.5-flash",
      openRouterEditRequestPolicy: OpenRouterRequestPolicy(id: .schemaNoReasoningParam)
    )

    XCTAssertEqual(runtime.profile.id, RuntimeProfile.hostedOpenRouter.id)
    XCTAssertEqual(runtime.profile.spokenBrain.modelID, "google/gemini-2.5-flash")
    XCTAssertEqual(runtime.profile.editBrain.modelID, "google/gemini-2.5-flash")
    XCTAssertNil(runtime.turnControllerProvider)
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
    let fixtureFileNames = CommittedGoldenFixture.all.map(\.fileName).sorted()
    XCTAssertEqual(fixtureFileNames, try fixtureOfflineSmokeFileNamesFromManifest())

    var totalTurns = 0
    var semanticPassedTurns = 0

    for fixture in CommittedGoldenFixture.all {
      let cases = try GoldenTurnCase.loadJSONL(from: goldenFixtureURL(fixture.fileName))
      XCTAssertFalse(cases.isEmpty, "\(fixture.fileName) should contain at least one replay turn")

      let report = try await BackendReplayRunner(
        profileID: RuntimeProfile.fixtureOffline.id,
        credentialStore: FailingCredentialStore(),
        sessionFactory: fixture.sessionFactory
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
        "\(fixture.fileName) should pass fixture-offline replay"
      )
      XCTAssertEqual(report.scorecard.averageOperationRecall, 1)
      XCTAssertEqual(report.scorecard.averageOperationPrecision, 1)
      XCTAssertEqual(report.scorecard.averageArgumentAccuracy, 1)
      XCTAssertEqual(report.scorecard.averageTargetAccuracy, 1)
      XCTAssertTrue(report.scorecard.voiceBudgetPassed)
    }

    XCTAssertGreaterThan(CommittedGoldenFixture.all.count, 1)
    XCTAssertGreaterThan(totalTurns, 1)
    XCTAssertEqual(semanticPassedTurns, totalTurns)
  }

  func testFixtureOfflineFailsSemanticReplayWhenNonStageACorpusArgumentsDrift() async throws {
    let fixture = try XCTUnwrap(CommittedGoldenFixture.fixture(named: "transcript-ground-truth-regressions.jsonl"))
    var cases = try GoldenTurnCase.loadJSONL(from: goldenFixtureURL(fixture.fileName))
    XCTAssertEqual(cases.count, 1)

    cases[0].expectedOperationAssertions[0].title = "Wrong project name"
    cases[0].expectedOperationAssertions[0].target = "currentProject"

    let report = try await BackendReplayRunner(
      profileID: RuntimeProfile.fixtureOffline.id,
      credentialStore: FailingCredentialStore(),
      sessionFactory: fixture.sessionFactory
    ).run(cases)

    XCTAssertEqual(report.scorecard.totalTurns, 1)
    XCTAssertEqual(report.replayReport.turns.first?.score.exactMatchPassed, true)
    XCTAssertEqual(report.scorecard.semanticPassedTurns, 0)
    XCTAssertLessThan(report.scorecard.averageArgumentAccuracy, 1)
    XCTAssertLessThan(report.scorecard.averageTargetAccuracy, 1)
    XCTAssertEqual(report.scorecard.providerErrorCount, 0)
  }

  func testFixtureOfflineSmokeFailsUnwiredHeldOutStyleDueDateCase() async throws {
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

  func testFixtureOfflineDoesNotPassHeldOutManifestFixtures() async throws {
    let heldOutFixtures = try manifestFixtures().filter(\.heldOut)
    XCTAssertFalse(heldOutFixtures.isEmpty)

    for fixture in heldOutFixtures {
      let cases = try GoldenTurnCase.loadJSONL(from: repositoryRootURL().appendingPathComponent(fixture.path))
      let session = try reviewSession(forManifestFixtureID: fixture.sessionFixtureID)
      let report = try await BackendReplayRunner(
        profileID: RuntimeProfile.fixtureOffline.id,
        credentialStore: FailingCredentialStore(),
        sessionFactory: { session }
      ).run(cases)

      XCTAssertLessThan(
        report.scorecard.semanticPassedTurns,
        report.scorecard.totalTurns,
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
}

private struct PreviewBackendTestApplier: OperationApplier {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    AppliedOperation(stagedRef: operation.ref, sink: "Preview", externalID: operation.targetID, verified: true)
  }
}

private struct CommittedGoldenFixture {
  var fileName: String
  var sessionFactory: @Sendable () -> ReviewSession

  static let all: [CommittedGoldenFixture] = [
    CommittedGoldenFixture(fileName: "stage-a-project-walk.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "transcript-ground-truth-regressions.jsonl") {
      ReviewSession(
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
        ]
      )
    },
    CommittedGoldenFixture(fileName: "gtd-next-action-quality.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "june-12-complete-waiting.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "june-12-due-today.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "june-12-drop-open-actions.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "june-12-someday-route.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "june-12-mark-reviewed.jsonl") {
      ReviewSession.previewStageA()
    },
    CommittedGoldenFixture(fileName: "june-12-inbox-project-action.jsonl") {
      ReviewSession(
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
        ]
      )
    },
    CommittedGoldenFixture(fileName: "june-12-inbox-project-first-action-full-session.jsonl") {
      ReviewSession(
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
        ]
      )
    },
    CommittedGoldenFixture(fileName: "june-12-direct-inbox-someday-task-target.jsonl") {
      ReviewSession(
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
        ]
      )
    },
    CommittedGoldenFixture(fileName: "june-09-trailing-speech-project-action.jsonl") {
      ReviewSession(
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
        ]
      )
    },
    CommittedGoldenFixture(fileName: "june-09-someday-drop-correction.jsonl") {
      ReviewSession(
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "inbox_redacted_gift", name: "Redacted gift plan"))
        ]
      )
    },
    CommittedGoldenFixture(fileName: "june-09-existing-project-routing.jsonl") {
      sessionFixture(named: "june-09-redacted-existing-project-routing.json")
    },
    CommittedGoldenFixture(fileName: "june-09-single-action-routing.jsonl") {
      sessionFixture(named: "june-09-redacted-single-action-routing.json")
    },
    CommittedGoldenFixture(fileName: "june-09-project-shape-before-action.jsonl") {
      sessionFixture(named: "june-09-redacted-project-shape-inbox.json")
    },
    CommittedGoldenFixture(fileName: "june-09-drop-confirmation-then-advance.jsonl") {
      sessionFixture(named: "june-09-redacted-pending-drop-inbox.json")
    },
    CommittedGoldenFixture(fileName: "june-09-defer-date-retraction.jsonl") {
      sessionFixture(named: "june-09-redacted-deferred-project.json")
    },
    CommittedGoldenFixture(fileName: "june-09-correction-after-wrong-routing.jsonl") {
      sessionFixture(named: "june-09-redacted-wrong-routing.json")
    },
    CommittedGoldenFixture(fileName: "june-12-drop-multiple-open-actions-confirmation.jsonl") {
      sessionFixture(named: "june-12-redacted-open-actions-project.json")
    },
    CommittedGoldenFixture(fileName: "june-12-complete-waiting-subtype.jsonl") {
      ReviewSession(
        id: UUID(uuidString: "A8F5B1D4-9F38-4D65-A0A6-C8B6954098EA") ?? UUID(),
        stage: .projectWalk,
        focusObjects: [
          .project(
            ProjectSnapshot(
              id: "waiting_reply_project",
              name: "Redacted accountant project",
              folder: "Finance",
              remainingTaskCount: 1,
              tasks: [
                TaskSnapshot(
                  id: "waiting_reply_current_task",
                  name: "Send accountant the redacted packet"
                )
              ],
              obsidianExcerpt: "Source-redacted project used to verify waiting-for subtype replay."
            )
          )
        ],
        availableTags: [
          OmniFocusTagSnapshot(id: "tag_waiting_on", name: "Waiting on", path: "Waiting on"),
          OmniFocusTagSnapshot(id: "tag_waiting_reply", name: "Reply", path: "Waiting on : Reply")
        ],
        createdAt: Date(timeIntervalSince1970: 803019600),
        updatedAt: Date(timeIntervalSince1970: 803019600)
      )
    },
    CommittedGoldenFixture(fileName: "june-12-complete-then-ongoing-verification.jsonl") {
      sessionFixture(named: "june-12-redacted-followup-project.json")
    },
    CommittedGoldenFixture(fileName: "june-12-complete-then-new-action-followup.jsonl") {
      sessionFixture(named: "june-12-redacted-email-migration-project.json")
    },
    CommittedGoldenFixture(fileName: "june-12-rename-due-name-dictionary.jsonl") {
      sessionFixture(named: "june-12-redacted-travel-action-project.json")
    },
    CommittedGoldenFixture(fileName: "june-09-low-friction-pushback.jsonl") {
      sessionFixture(named: "june-09-redacted-low-friction-project.json")
    },
    CommittedGoldenFixture(fileName: "june-15-inbox-someday-direct.jsonl") {
      ReviewSession(
        id: UUID(uuidString: "8B7EC7A7-ED76-456A-A07E-22DD05F7A3CD") ?? UUID(),
        stage: .projectWalk,
        focusObjects: [
          .inboxItem(TaskSnapshot(id: "daily_notes_reorg", name: "Daily notes and Obsidian reorg")),
          .inboxItem(TaskSnapshot(id: "github_issue_support", name: "Add GitHub issue support to Vocal Review"))
        ],
        createdAt: Date(timeIntervalSince1970: 802947847),
        updatedAt: Date(timeIntervalSince1970: 802947847)
      )
    },
    CommittedGoldenFixture(fileName: "june-18-complete-task-and-project-done.jsonl") {
      ReviewSession(
        id: UUID(uuidString: "530F7527-B045-4D34-9804-70913096F393") ?? UUID(),
        stage: .projectWalk,
        focusObjects: [
          .project(
            ProjectSnapshot(
              id: "test_hopper",
              name: "Test Hopper",
              folder: "Apps Business",
              remainingTaskCount: 1,
              recentlyCompletedTaskCount: 2,
              tasks: [
                TaskSnapshot(
                  id: "hopper_apps_list",
                  name: "Spend 5 mins listing apps to use Hopper to understand better",
                  tags: ["Tools : Scratch Paper"]
                )
              ],
              obsidianExcerpt: "Purpose: decide whether Hopper is useful for FM26 decoding or should stop taking attention."
            )
          ),
          .project(
            ProjectSnapshot(
              id: "turf_email",
              name: "Set up a real email address for Turf Terrace",
              folder: "Turf Terrace",
              remainingTaskCount: 1,
              tasks: [
                TaskSnapshot(
                  id: "browser_agent_next_steps",
                  name: "Ask Codex for next steps for Browser agent to execute on this",
                  tags: ["Tools : Computer"]
                )
              ]
            )
          )
        ],
        availableTags: [
          OmniFocusTagSnapshot(id: "tag_scratch", name: "Scratch Paper", path: "Tools : Scratch Paper"),
          OmniFocusTagSnapshot(id: "tag_computer", name: "Computer", path: "Tools : Computer")
        ],
        createdAt: Date(timeIntervalSince1970: 803019160),
        updatedAt: Date(timeIntervalSince1970: 803019160)
      )
    }
  ]

  static func fixture(named fileName: String) -> CommittedGoldenFixture? {
    all.first { $0.fileName == fileName }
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
  return manifest.fixtures
}

private func fixtureOfflineSmokeFileNamesFromManifest() throws -> [String] {
  try manifestFixtures().compactMap { fixture in
    if fixture.fixtureOfflineSmoke == false {
      return nil
    }
    guard fixture.path.hasPrefix("Fixtures/golden-opsets/"),
          URL(fileURLWithPath: fixture.path).pathExtension == "jsonl" else {
      return nil
    }
    return URL(fileURLWithPath: fixture.path).lastPathComponent
  }.sorted()
}

private func goldenFixtureURL(_ fileName: String) -> URL {
  goldenFixtureDirectoryURL()
    .appendingPathComponent(fileName)
}

private func repositoryRootURL() -> URL {
  goldenFixtureDirectoryURL()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
}

private func sessionFixture(named fileName: String) -> ReviewSession {
  let url = goldenFixtureDirectoryURL()
    .deletingLastPathComponent()
    .appendingPathComponent("session-fixtures")
    .appendingPathComponent(fileName)
  let decoder = JSONDecoder()
  decoder.dateDecodingStrategy = .iso8601
  do {
    let data = try Data(contentsOf: url)
    return try decoder.decode(ReviewSession.self, from: data)
  } catch {
    fatalError("Could not load session fixture \(fileName): \(error)")
  }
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
    return sessionFixture(named: URL(fileURLWithPath: path).lastPathComponent)
  }
  throw ManifestFixtureError.unsupportedSessionFixture(sessionFixtureID)
}

private enum ManifestFixtureError: Error, Equatable {
  case unsupportedSessionFixture(String)
}

private func goldenFixtureDirectoryURL() -> URL {
  URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .appendingPathComponent("Fixtures/golden-opsets")
}
