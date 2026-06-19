import Foundation
import VocalReviewCore

public struct BackendReplayRunner: Sendable {
  private let profileID: String
  private let profileOverride: RuntimeProfile?
  private let openRouterOptions: OpenRouterProviderOptions?
  private let credentialStore: any CredentialStore
  private let sessionFactory: @Sendable () -> ReviewSession

  public init(
    profileID: String = RuntimeProfile.fixtureOffline.id,
    profileOverride: RuntimeProfile? = nil,
    openRouterOptions: OpenRouterProviderOptions? = nil,
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    sessionFactory: @escaping @Sendable () -> ReviewSession = { ReviewSession.previewStageA() }
  ) {
    self.profileID = profileID
    self.profileOverride = profileOverride
    self.openRouterOptions = openRouterOptions
    self.credentialStore = credentialStore
    self.sessionFactory = sessionFactory
  }

  public func run(_ cases: [GoldenTurnCase]) async throws -> ProviderEvaluationReport {
    let replaySession = sessionFactory()
    let backend: InProcessReviewBackend
    if let profileOverride {
      backend = try await AppBackendFactory.makeReplayBackend(
        profile: profileOverride,
        credentialStore: credentialStore,
        sessionFactory: { replaySession },
        openRouterOptions: openRouterOptions
      )
    } else {
      backend = try await AppBackendFactory.makeReplayBackend(
        profileID: profileID,
        credentialStore: credentialStore,
        sessionFactory: { replaySession },
        openRouterOptions: openRouterOptions
      )
    }
    var latestSnapshot = replaySession.snapshot
    var turns: [ReplayTurnResult] = []

    for testCase in cases {
      let expectedTargetAliases = ReplayTurnDetails.expectedTargetAliases(from: latestSnapshot)
      do {
        let output = try await backend.submitText(testCase.utterance, asrConfidence: 1)
        turns.append(
          ReplayTurnResult(
            utterance: testCase.utterance,
            expectedOperations: testCase.expectedOperations,
            expectedOperationAssertions: testCase.expectedOperationAssertions,
            orderSensitive: testCase.orderSensitive,
            forbiddenOperations: testCase.forbiddenOperations,
            actualOperations: output.operations,
            actualAffectedStagedRefs: output.affectedStagedRefs,
            actualStagedOperations: ReplayTurnDetails.affectedStagedOperations(from: output),
            actualOperationAttributions: output.operationAttributions,
            expectedTargetAliases: expectedTargetAliases,
            expectedFlowSignal: testCase.expectedFlowSignal,
            actualFlowSignal: output.flowSignal,
            actualSpokenReply: output.spokenReply,
            actualClarifyingQuestion: nil,
            bannedSpokenPhrases: testCase.bannedSpokenPhrases,
            requiredSpokenPhrases: testCase.requiredSpokenPhrases,
            expectedSnapshot: testCase.expectedSnapshot,
            actualPostSnapshot: output.snapshot,
            providerCallTraces: output.providerCallTraces
          )
        )
        latestSnapshot = output.snapshot
      } catch {
        turns.append(
          ReplayTurnResult(
            utterance: testCase.utterance,
            expectedOperations: testCase.expectedOperations,
            expectedOperationAssertions: testCase.expectedOperationAssertions,
            orderSensitive: testCase.orderSensitive,
            forbiddenOperations: testCase.forbiddenOperations,
            actualOperations: [],
            expectedTargetAliases: expectedTargetAliases,
            expectedFlowSignal: testCase.expectedFlowSignal,
            actualFlowSignal: .stay,
            actualSpokenReply: "",
            actualClarifyingQuestion: nil,
            bannedSpokenPhrases: testCase.bannedSpokenPhrases,
            requiredSpokenPhrases: testCase.requiredSpokenPhrases,
            expectedSnapshot: testCase.expectedSnapshot,
            actualPostSnapshot: nil,
            providerCallTraces: ReplayTurnDetails.providerCallTraces(from: error),
            providerError: String(describing: error)
          )
        )
      }
    }

    let replayReport = ReplayReport(turns: turns)
    return ProviderEvaluationReport(
      profileID: profileID,
      replayReport: replayReport,
      scorecard: ProviderScorecard(turns: turns)
    )
  }
}
