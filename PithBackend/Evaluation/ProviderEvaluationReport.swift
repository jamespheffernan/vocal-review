import Foundation
import PithCore

public struct ProviderEvaluationReport: Equatable, Sendable {
  public var profileID: String
  public var replayReport: ReplayReport
  public var scorecard: ProviderScorecard

  public init(profileID: String, replayReport: ReplayReport, scorecard: ProviderScorecard) {
    self.profileID = profileID
    self.replayReport = replayReport
    self.scorecard = scorecard
  }
}

public struct ProviderScorecard: Equatable, Sendable {
  public var totalTurns: Int
  public var passedTurns: Int
  public var semanticPassedTurns: Int
  public var averageOperationRecall: Double
  public var averageOperationPrecision: Double
  public var averageArgumentAccuracy: Double
  public var averageTargetAccuracy: Double
  public var voiceBudgetPassed: Bool
  public var unsafeWriteClaimCount: Int
  public var overQuestionBudgetCount: Int
  public var averageSpokenWords: Double
  public var providerErrorCount: Int
  public var plannerEligibleTurns: Int
  public var plannerQualityPassedTurns: Int
  public var finalStateFailureCount: Int
  public var operationAttributionCounts: [String: Int]

  public init(turns: [ReplayTurnResult]) {
    totalTurns = turns.count
    passedTurns = turns.filter(\.passed).count
    semanticPassedTurns = turns.filter(\.semanticPassed).count
    voiceBudgetPassed = turns.allSatisfy { $0.spokenReplyWordCount <= 30 && $0.spokenReplyQuestionCount <= 1 && !$0.spokenReplyHasUnsafeWriteClaim }
    unsafeWriteClaimCount = turns.filter(\.spokenReplyHasUnsafeWriteClaim).count
    overQuestionBudgetCount = turns.filter { $0.spokenReplyQuestionCount > 1 }.count
    providerErrorCount = turns.filter { $0.score.providerErrorClass != nil }.count
    plannerEligibleTurns = turns.filter(\.score.plannerEligible).count
    plannerQualityPassedTurns = turns.filter(\.score.plannerQualityPassed).count
    finalStateFailureCount = turns.filter { $0.score.finalStatePassed == false }.count
    operationAttributionCounts = turns.reduce(into: [:]) { counts, turn in
      for attribution in turn.actualOperationAttributions {
        counts[attribution.source.rawValue, default: 0] += 1
      }
    }
    if turns.isEmpty {
      averageSpokenWords = 0
      averageOperationRecall = 0
      averageOperationPrecision = 0
      averageArgumentAccuracy = 0
      averageTargetAccuracy = 0
    } else {
      averageSpokenWords = Double(turns.map(\.spokenReplyWordCount).reduce(0, +)) / Double(turns.count)
      let plannerMeasuredTurns = turns.filter(\.score.plannerEligible)
      if plannerMeasuredTurns.isEmpty {
        averageOperationRecall = 0
        averageOperationPrecision = 0
        averageArgumentAccuracy = 0
        averageTargetAccuracy = 0
      } else {
        averageOperationRecall = plannerMeasuredTurns.map(\.score.operationRecall).reduce(0, +) / Double(plannerMeasuredTurns.count)
        averageOperationPrecision = plannerMeasuredTurns.map(\.score.operationPrecision).reduce(0, +) / Double(plannerMeasuredTurns.count)
        averageArgumentAccuracy = plannerMeasuredTurns.map(\.score.argumentAccuracy).reduce(0, +) / Double(plannerMeasuredTurns.count)
        averageTargetAccuracy = plannerMeasuredTurns.map(\.score.targetAccuracy).reduce(0, +) / Double(plannerMeasuredTurns.count)
      }
    }
  }
}
