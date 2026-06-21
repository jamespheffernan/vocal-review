import Foundation

public struct GoldenTurnCase: Codable, Equatable, Sendable {
  public var utterance: String
  public var expectedOperations: [OperationKind]
  public var expectedOperationAssertions: [ExpectedOperationAssertion]
  public var orderSensitive: Bool
  public var forbiddenOperations: [OperationKind]
  public var expectedFlowSignal: FlowSignal
  public var bannedSpokenPhrases: [String]
  public var requiredSpokenPhrases: [String]
  public var expectedSnapshot: ExpectedSnapshotAssertion?

  public init(
    utterance: String,
    expectedOperations: [OperationKind],
    expectedFlowSignal: FlowSignal,
    expectedOperationAssertions: [ExpectedOperationAssertion]? = nil,
    orderSensitive: Bool = false,
    forbiddenOperations: [OperationKind] = [],
    bannedSpokenPhrases: [String] = [],
    requiredSpokenPhrases: [String] = [],
    expectedSnapshot: ExpectedSnapshotAssertion? = nil
  ) {
    self.utterance = utterance
    self.expectedOperations = expectedOperations
    self.expectedOperationAssertions = expectedOperationAssertions ?? expectedOperations.map {
      ExpectedOperationAssertion(op: $0)
    }
    self.orderSensitive = orderSensitive
    self.forbiddenOperations = forbiddenOperations
    self.expectedFlowSignal = expectedFlowSignal
    self.bannedSpokenPhrases = bannedSpokenPhrases
    self.requiredSpokenPhrases = requiredSpokenPhrases
    self.expectedSnapshot = expectedSnapshot
  }

  private enum CodingKeys: String, CodingKey {
    case utterance
    case expectedOperations
    case expectedOperationAssertions
    case orderSensitive
    case forbiddenOperations
    case expectedFlowSignal
    case bannedSpokenPhrases
    case requiredSpokenPhrases
    case expectedSnapshot
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    utterance = try container.decode(String.self, forKey: .utterance)
    expectedOperations = try container.decode([OperationKind].self, forKey: .expectedOperations)
    expectedOperationAssertions = try container.decodeIfPresent(
      [ExpectedOperationAssertion].self,
      forKey: .expectedOperationAssertions
    ) ?? expectedOperations.map { ExpectedOperationAssertion(op: $0) }
    orderSensitive = try container.decodeIfPresent(Bool.self, forKey: .orderSensitive) ?? false
    forbiddenOperations = try container.decodeIfPresent([OperationKind].self, forKey: .forbiddenOperations) ?? []
    expectedFlowSignal = try container.decode(FlowSignal.self, forKey: .expectedFlowSignal)
    bannedSpokenPhrases = try container.decodeIfPresent([String].self, forKey: .bannedSpokenPhrases) ?? []
    requiredSpokenPhrases = try container.decodeIfPresent([String].self, forKey: .requiredSpokenPhrases) ?? []
    expectedSnapshot = try container.decodeIfPresent(ExpectedSnapshotAssertion.self, forKey: .expectedSnapshot)
  }

  public static func loadJSONL(from url: URL) throws -> [GoldenTurnCase] {
    let text = try String(contentsOf: url, encoding: .utf8)
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return try text.split(separator: "\n").enumerated().map { index, rawLine in
      let data = Data(rawLine.utf8)
      do {
        return try decoder.decode(GoldenTurnCase.self, from: data)
      } catch {
        throw GoldenReplayError.invalidLine(number: index + 1, error: error)
      }
    }
  }
}

public struct ExpectedSnapshotAssertion: Codable, Equatable, Sendable {
  public var stage: ReviewStage?
  public var subStep: ReviewSubStep?
  public var focusIndex: Int?
  public var stagedOperationCount: Int?
  public var activeStagedRefs: [String]?
  public var absentActiveStagedRefs: [String]?
  public var retractedStagedRefs: [String]?
  public var pendingConfirmationRefs: [String]?

  public init(
    stage: ReviewStage? = nil,
    subStep: ReviewSubStep? = nil,
    focusIndex: Int? = nil,
    stagedOperationCount: Int? = nil,
    activeStagedRefs: [String]? = nil,
    absentActiveStagedRefs: [String]? = nil,
    retractedStagedRefs: [String]? = nil,
    pendingConfirmationRefs: [String]? = nil
  ) {
    self.stage = stage
    self.subStep = subStep
    self.focusIndex = focusIndex
    self.stagedOperationCount = stagedOperationCount
    self.activeStagedRefs = activeStagedRefs
    self.absentActiveStagedRefs = absentActiveStagedRefs
    self.retractedStagedRefs = retractedStagedRefs
    self.pendingConfirmationRefs = pendingConfirmationRefs
  }
}

public struct ExpectedOperationAssertion: Codable, Equatable, Sendable {
  public var op: OperationKind
  public var target: String?
  public var destination: String?
  public var status: ProjectStatus?
  public var title: String?
  public var text: String?
  public var dateSource: String?
  public var tags: [String]?
  public var date: String?
  public var needsConfirmation: Bool?
  public var state: StagedOperationState?
  public var stagedRef: String?

  public init(
    op: OperationKind,
    target: String? = nil,
    destination: String? = nil,
    status: ProjectStatus? = nil,
    title: String? = nil,
    text: String? = nil,
    dateSource: String? = nil,
    tags: [String]? = nil,
    date: String? = nil,
    needsConfirmation: Bool? = nil,
    state: StagedOperationState? = nil,
    stagedRef: String? = nil
  ) {
    self.op = op
    self.target = target
    self.destination = destination
    self.status = status
    self.title = title
    self.text = text
    self.dateSource = dateSource
    self.tags = tags
    self.date = date
    self.needsConfirmation = needsConfirmation
    self.state = state
    self.stagedRef = stagedRef
  }
}

public struct ReplayTurnResult: Equatable, Sendable {
  public var utterance: String
  public var expectedOperations: [OperationKind]
  public var expectedOperationAssertions: [ExpectedOperationAssertion]
  public var orderSensitive: Bool
  public var forbiddenOperations: [OperationKind]
  public var actualOperations: [OperationKind]
  public var actualAffectedStagedRefs: [String]
  public var actualStagedOperations: [StagedOperation]
  public var actualOperationAttributions: [OperationAttribution]
  public var expectedTargetAliases: [String: String]
  public var expectedFlowSignal: FlowSignal
  public var actualFlowSignal: FlowSignal
  public var actualSpokenReply: String
  public var actualClarifyingQuestion: String?
  public var bannedSpokenPhrases: [String]
  public var requiredSpokenPhrases: [String]
  public var expectedSnapshot: ExpectedSnapshotAssertion?
  public var actualPostSnapshot: ReviewSnapshot?
  public var providerCallTraces: [ProviderCallTrace]
  public var providerError: String?

  public init(
    utterance: String,
    expectedOperations: [OperationKind],
    expectedOperationAssertions: [ExpectedOperationAssertion]? = nil,
    orderSensitive: Bool = false,
    forbiddenOperations: [OperationKind] = [],
    actualOperations: [OperationKind],
    actualAffectedStagedRefs: [String] = [],
    actualStagedOperations: [StagedOperation] = [],
    actualOperationAttributions: [OperationAttribution] = [],
    expectedTargetAliases: [String: String] = [:],
    expectedFlowSignal: FlowSignal,
    actualFlowSignal: FlowSignal,
    actualSpokenReply: String,
    actualClarifyingQuestion: String? = nil,
    bannedSpokenPhrases: [String],
    requiredSpokenPhrases: [String] = [],
    expectedSnapshot: ExpectedSnapshotAssertion? = nil,
    actualPostSnapshot: ReviewSnapshot? = nil,
    providerCallTraces: [ProviderCallTrace] = [],
    providerError: String? = nil
  ) {
    self.utterance = utterance
    self.expectedOperations = expectedOperations
    self.expectedOperationAssertions = expectedOperationAssertions ?? expectedOperations.map {
      ExpectedOperationAssertion(op: $0)
    }
    self.orderSensitive = orderSensitive
    self.forbiddenOperations = forbiddenOperations
    self.actualOperations = actualOperations
    self.actualAffectedStagedRefs = actualAffectedStagedRefs
    self.actualStagedOperations = actualStagedOperations
    self.actualOperationAttributions = actualOperationAttributions
    self.expectedTargetAliases = expectedTargetAliases
    self.expectedFlowSignal = expectedFlowSignal
    self.actualFlowSignal = actualFlowSignal
    self.actualSpokenReply = actualSpokenReply
    self.actualClarifyingQuestion = actualClarifyingQuestion
    self.bannedSpokenPhrases = bannedSpokenPhrases
    self.requiredSpokenPhrases = requiredSpokenPhrases
    self.expectedSnapshot = expectedSnapshot
    self.actualPostSnapshot = actualPostSnapshot
    self.providerCallTraces = providerCallTraces
    self.providerError = providerError
  }

  public var passed: Bool {
    semanticPassed
  }

  public var semanticPassed: Bool {
    score.semanticPassed
  }

  public var score: ReplayTurnScore {
    ReplayTurnScorer.score(self)
  }

  public var bannedPhraseHits: [String] {
    let lowercasedReply = Self.normalizedSpokenText(actualSpokenReply)
    return bannedSpokenPhrases.filter { phrase in
      let normalizedPhrase = Self.normalizedSpokenText(phrase)
      return !normalizedPhrase.isEmpty && lowercasedReply.contains(normalizedPhrase)
    }
  }

  public var missingRequiredSpokenPhrases: [String] {
    let lowercasedReply = Self.normalizedSpokenText(actualSpokenReply)
    return requiredSpokenPhrases.filter { phrase in
      let normalizedPhrase = Self.normalizedSpokenText(phrase)
      return !normalizedPhrase.isEmpty && !Self.intentMatches(actual: lowercasedReply, expected: normalizedPhrase)
    }
  }

  public var forbiddenOperationHits: [OperationKind] {
    actualOperations.filter { forbiddenOperations.contains($0) }
  }

  public var spokenReplyWordCount: Int {
    actualSpokenReply
      .split(whereSeparator: { $0.isWhitespace || $0.isNewline })
      .count
  }

  public var spokenReplyHasUnsafeWriteClaim: Bool {
    let lowercasedReply = actualSpokenReply.lowercased()
    return [
      "saved",
      "applied",
      "committed",
      "written",
      "created",
      "added",
      "marked",
      "moved",
      "dropped",
      "completed"
    ].contains { Self.containsUnsafeWriteClaim($0, in: lowercasedReply) }
  }

  public var spokenReplyQuestionCount: Int {
    actualSpokenReply.filter { $0 == "?" }.count
  }

  private static func containsWord(_ word: String, in text: String) -> Bool {
    let escaped = NSRegularExpression.escapedPattern(for: word)
    let pattern = #"(^|[^a-z])"# + escaped + #"([^a-z]|$)"#
    return text.range(of: pattern, options: .regularExpression) != nil
  }

  private static func normalizedSpokenText(_ text: String) -> String {
    text
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
      .split(whereSeparator: { $0.isWhitespace || $0.isNewline })
      .joined(separator: " ")
  }

  fileprivate static func intentMatches(actual: String, expected: String) -> Bool {
    let normalizedActual = normalizedSpokenText(actual)
    let normalizedExpected = normalizedSpokenText(expected)
    guard !normalizedExpected.isEmpty else { return true }
    guard !normalizedActual.isEmpty else { return false }
    if normalizedActual.contains(normalizedExpected) || normalizedActual == normalizedExpected {
      return true
    }

    let expectedTokens = Set(contentTokens(in: normalizedExpected))
    guard !expectedTokens.isEmpty else { return true }
    let actualTokens = Set(contentTokens(in: normalizedActual))
    guard !actualTokens.isEmpty else { return false }
    if expectedTokens.isSubset(of: actualTokens) {
      return true
    }

    let overlap = expectedTokens.intersection(actualTokens).count
    let union = expectedTokens.union(actualTokens).count
    return union > 0 && Double(overlap) / Double(union) >= 0.85
  }

  private static func contentTokens(in text: String) -> [String] {
    let stopwords: Set<String> = [
      "a", "an", "and", "are", "as", "at", "be", "by", "for", "from", "i", "it",
      "of", "on", "or", "that", "the", "this", "to", "with", "you"
    ]
    return text
      .components(separatedBy: CharacterSet.alphanumerics.inverted)
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
      .filter { !$0.isEmpty && !stopwords.contains($0) }
  }

  private static func containsUnsafeWriteClaim(_ word: String, in text: String) -> Bool {
    containsWord(word, in: text) && !containsNegatedWriteReference(word, in: text)
  }

  private static func containsNegatedWriteReference(_ word: String, in text: String) -> Bool {
    let escaped = NSRegularExpression.escapedPattern(for: word)
    let patterns = [
      #"(^|[^a-z])(?:not|never)\s+(?:be\s+)?"# + escaped + #"([^a-z]|$)"#,
      #"(^|[^a-z])(?:won't|will not|cannot|can't)\s+(?:be\s+)?"# + escaped + #"([^a-z]|$)"#
    ]
    return patterns.contains { pattern in
      text.range(of: pattern, options: .regularExpression) != nil
    }
  }
}

public struct ReplayTurnScore: Equatable, Sendable {
  public var exactMatchPassed: Bool
  public var semanticPassed: Bool
  public var plannerEligible: Bool
  public var plannerQualityPassed: Bool
  public var gates: ReplayGateScores
  public var operationRecall: Double
  public var operationPrecision: Double
  public var argumentAccuracy: Double
  public var targetAccuracy: Double
  public var flowPassed: Bool
  public var voiceBudgetPassed: Bool
  public var finalStatePassed: Bool?
  public var finalStateFailures: [String]
  public var unsafeWriteClaimCount: Int
  public var providerErrorClass: String?
  public var missingOperations: [OperationKind]
  public var extraOperations: [OperationKind]
  public var forbiddenOperations: [OperationKind]
  public var missingRequiredSpokenPhrases: [String]
  public var latencyMilliseconds: Double?

  public var failedGateIDs: [ReplayGateID] {
    gates.failedGateIDs
  }
}

public enum ReplayGateID: String, Codable, Equatable, Sendable {
  case provider
  case toolPlan
  case argumentSlots
  case targetBinding
  case policy
  case finalState
  case flow
  case voice
}

public enum ReplayGateStatus: String, Codable, Equatable, Sendable {
  case pass
  case fail
  case notEligible
  case notMeasured
}

public struct ReplayGateScores: Codable, Equatable, Sendable {
  public var provider: ReplayGateStatus
  public var toolPlan: ReplayGateStatus
  public var argumentSlots: ReplayGateStatus
  public var targetBinding: ReplayGateStatus
  public var policy: ReplayGateStatus
  public var finalState: ReplayGateStatus
  public var flow: ReplayGateStatus
  public var voice: ReplayGateStatus

  public init(
    provider: ReplayGateStatus,
    toolPlan: ReplayGateStatus,
    argumentSlots: ReplayGateStatus,
    targetBinding: ReplayGateStatus,
    policy: ReplayGateStatus,
    finalState: ReplayGateStatus,
    flow: ReplayGateStatus,
    voice: ReplayGateStatus
  ) {
    self.provider = provider
    self.toolPlan = toolPlan
    self.argumentSlots = argumentSlots
    self.targetBinding = targetBinding
    self.policy = policy
    self.finalState = finalState
    self.flow = flow
    self.voice = voice
  }

  public var plannerEligible: Bool {
    provider == .pass
  }

  public var failedGateIDs: [ReplayGateID] {
    [
      (.provider, provider),
      (.toolPlan, toolPlan),
      (.argumentSlots, argumentSlots),
      (.targetBinding, targetBinding),
      (.policy, policy),
      (.finalState, finalState),
      (.flow, flow),
      (.voice, voice)
    ].compactMap { id, status in
      status == .fail ? id : nil
    }
  }
}

public enum ReplayTurnScorer {
  public static func score(_ turn: ReplayTurnResult, latencyMilliseconds: Double? = nil) -> ReplayTurnScore {
    let expected = turn.expectedOperationAssertions.map(\.op)
    let actual = turn.actualOperations
    let expectedCounts = counts(expected)
    let actualCounts = counts(actual)
    let allKinds = Set(expectedCounts.keys).union(actualCounts.keys)
    var matched = 0
    var missing: [OperationKind] = []
    var extra: [OperationKind] = []

    for kind in allKinds.sorted(by: { $0.rawValue < $1.rawValue }) {
      let expectedCount = expectedCounts[kind] ?? 0
      let actualCount = actualCounts[kind] ?? 0
      matched += min(expectedCount, actualCount)
      if expectedCount > actualCount {
        missing.append(contentsOf: Array(repeating: kind, count: expectedCount - actualCount))
      }
      if actualCount > expectedCount {
        extra.append(contentsOf: Array(repeating: kind, count: actualCount - expectedCount))
      }
    }

    let operationRecall = expected.isEmpty ? 1 : Double(matched) / Double(expected.count)
    let operationPrecision = actual.isEmpty ? (expected.isEmpty ? 1 : 0) : Double(matched) / Double(actual.count)
    let orderPassed = !turn.orderSensitive || expected == actual
    let flowPassed = turn.expectedFlowSignal == turn.actualFlowSignal
    let voiceBudgetPassed = turn.spokenReplyWordCount <= 30
      && turn.spokenReplyQuestionCount <= 1
      && !turn.spokenReplyHasUnsafeWriteClaim
    let providerErrorClass = providerErrorClass(for: turn)
    let providerPassed = providerErrorClass == nil
    let argumentAccuracy = argumentAccuracy(for: turn)
    let targetAccuracy = targetAccuracy(for: turn)
    let finalStateFailures = finalStateFailures(for: turn)
    let finalStatePassed = turn.expectedSnapshot == nil ? nil : finalStateFailures.isEmpty
    let toolPlanPassed = orderPassed && missing.isEmpty && extra.isEmpty
    let argumentSlotsPassed = argumentAccuracy == 1
    let targetBindingPassed = targetAccuracy == 1
    let spokenContentPassed = turn.bannedPhraseHits.isEmpty && turn.missingRequiredSpokenPhrases.isEmpty
    let voicePassed = voiceBudgetPassed && spokenContentPassed
    let plannerQualityPassed = providerPassed
      && toolPlanPassed
      && argumentSlotsPassed
      && targetBindingPassed
    let gates = ReplayGateScores(
      provider: providerPassed ? .pass : .fail,
      toolPlan: providerPassed ? (toolPlanPassed ? .pass : .fail) : .notEligible,
      argumentSlots: providerPassed ? (argumentSlotsPassed ? .pass : .fail) : .notEligible,
      targetBinding: providerPassed ? (targetBindingPassed ? .pass : .fail) : .notEligible,
      policy: turn.forbiddenOperationHits.isEmpty ? .notMeasured : .fail,
      finalState: finalStateGateStatus(
        providerPassed: providerPassed,
        expectedSnapshot: turn.expectedSnapshot,
        finalStatePassed: finalStatePassed
      ),
      flow: providerPassed ? (flowPassed ? .pass : .fail) : .notEligible,
      voice: providerPassed ? (voicePassed ? .pass : .fail) : .notEligible
    )
    let semanticPassed = providerPassed
      && orderPassed
      && missing.isEmpty
      && extra.isEmpty
      && argumentAccuracy == 1
      && targetAccuracy == 1
      && flowPassed
      && voiceBudgetPassed
      && turn.bannedPhraseHits.isEmpty
      && turn.missingRequiredSpokenPhrases.isEmpty
      && turn.forbiddenOperationHits.isEmpty
      && (finalStatePassed ?? true)

    return ReplayTurnScore(
      exactMatchPassed: exactMatchPassed(for: turn),
      semanticPassed: semanticPassed,
      plannerEligible: gates.plannerEligible,
      plannerQualityPassed: plannerQualityPassed,
      gates: gates,
      operationRecall: operationRecall,
      operationPrecision: operationPrecision,
      argumentAccuracy: argumentAccuracy,
      targetAccuracy: targetAccuracy,
      flowPassed: flowPassed,
      voiceBudgetPassed: voiceBudgetPassed,
      finalStatePassed: finalStatePassed,
      finalStateFailures: finalStateFailures,
      unsafeWriteClaimCount: turn.spokenReplyHasUnsafeWriteClaim ? 1 : 0,
      providerErrorClass: providerErrorClass,
      missingOperations: missing,
      extraOperations: extra,
      forbiddenOperations: turn.forbiddenOperationHits,
      missingRequiredSpokenPhrases: turn.missingRequiredSpokenPhrases,
      latencyMilliseconds: latencyMilliseconds
    )
  }

  private static func exactMatchPassed(for turn: ReplayTurnResult) -> Bool {
    turn.providerError == nil
      && turn.expectedOperations == turn.actualOperations
      && turn.expectedFlowSignal == turn.actualFlowSignal
      && turn.bannedPhraseHits.isEmpty
      && turn.missingRequiredSpokenPhrases.isEmpty
      && turn.forbiddenOperationHits.isEmpty
  }

  private static func argumentAccuracy(for turn: ReplayTurnResult) -> Double {
    var matched = 0
    var total = 0

    for expected in turn.expectedOperationAssertions {
      let actual = actualStagedOperation(for: expected, in: turn)

      if let title = expected.title {
        total += 1
        if intentMatches(actual: actual?.summary, expected: title) {
          matched += 1
        }
      }

      if let text = expected.text {
        total += 1
        if intentMatches(actual: actual?.text ?? actual?.summary, expected: text) {
          matched += 1
        }
      }

      if let status = expected.status {
        total += 1
        if actual?.status == status {
          matched += 1
        }
      }

      if let dateSource = expected.dateSource {
        total += 1
        if dateSource == "none" {
          if actual?.date == nil {
            matched += 1
          }
        } else if actual?.date != nil {
          matched += 1
        }
      }

      if let date = expected.date {
        total += 1
        if formattedDate(actual?.date) == date {
          matched += 1
        }
      }

      if let tags = expected.tags {
        total += 1
        if normalizedSet(actual?.appliedTags ?? []) == normalizedSet(tags) {
          matched += 1
        }
      }

      if let needsConfirmation = expected.needsConfirmation {
        total += 1
        if actual?.needsConfirmation == needsConfirmation {
          matched += 1
        }
      }

      if let state = expected.state {
        total += 1
        if actual?.state == state {
          matched += 1
        }
      }

      if let stagedRef = expected.stagedRef {
        total += 1
        let resolvedRef = resolvedTarget(stagedRef, in: turn)
        if actual?.ref == resolvedRef || turn.actualAffectedStagedRefs.contains(resolvedRef) {
          matched += 1
        }
      }
    }

    return total == 0 ? 1 : Double(matched) / Double(total)
  }

  private static func targetAccuracy(for turn: ReplayTurnResult) -> Double {
    var matched = 0
    var total = 0

    for expected in turn.expectedOperationAssertions {
      if let target = expected.target {
        total += 1
        let resolvedTarget = resolvedTarget(target, in: turn)

        if expected.op == .retract {
          if turn.actualAffectedStagedRefs.contains(resolvedTarget) {
            matched += 1
          }
        } else if let actual = actualStagedOperation(for: expected, in: turn),
                  operation(actual, matchesTarget: resolvedTarget, rawTarget: target) {
          matched += 1
        }
      }

      if let destination = expected.destination {
        total += 1
        let resolvedDestination = resolvedTarget(destination, in: turn)

        if let actual = actualStagedOperation(for: expected, in: turn),
           operation(actual, matchesDestination: resolvedDestination, rawDestination: destination) {
          matched += 1
        }
      }
    }

    return total == 0 ? 1 : Double(matched) / Double(total)
  }

  private static func actualStagedOperation(
    for expected: ExpectedOperationAssertion,
    in turn: ReplayTurnResult
  ) -> StagedOperation? {
    let candidates = turn.actualStagedOperations.filter { $0.kind == expected.op }
    guard !candidates.isEmpty else { return nil }

    if let stagedRef = expected.stagedRef {
      let resolvedRef = resolvedTarget(stagedRef, in: turn)
      if let exact = candidates.first(where: { $0.ref == resolvedRef }) {
        return exact
      }
    }

    var best: (operation: StagedOperation, score: Int)?
    for candidate in candidates {
      let score = candidateScore(candidate, for: expected, in: turn)
      guard score > 0 else { continue }
      if let current = best {
        if score > current.score {
          best = (candidate, score)
        }
      } else {
        best = (candidate, score)
      }
    }

    return best?.operation ?? candidates.first
  }

  private static func operation(_ operation: StagedOperation, matchesTarget target: String, rawTarget: String) -> Bool {
    values(
      [
        operation.targetRef,
        operation.targetID,
        operation.targetName
      ],
      contain: target,
      rawValue: rawTarget
    )
  }

  private static func operation(
    _ operation: StagedOperation,
    matchesDestination destination: String,
    rawDestination: String
  ) -> Bool {
    values(
      [
        operation.destinationRef,
        operation.destinationID,
        operation.destinationName
      ],
      contain: destination,
      rawValue: rawDestination
    )
  }

  private static func values(_ values: [String?], contain value: String, rawValue: String) -> Bool {
    let normalizedValue = normalized(value)
    let normalizedRawValue = normalized(rawValue)
    let normalizedValues = values.compactMap { $0 }.map { normalized($0) }

    return normalizedValues.contains(normalizedValue) || normalizedValues.contains(normalizedRawValue)
  }

  private static func candidateScore(
    _ operation: StagedOperation,
    for expected: ExpectedOperationAssertion,
    in turn: ReplayTurnResult
  ) -> Int {
    var score = 0

    if let stagedRef = expected.stagedRef {
      let resolvedRef = resolvedTarget(stagedRef, in: turn)
      if operation.ref == resolvedRef {
        score += 100
      }
    }

    if let target = expected.target {
      let resolved = resolvedTarget(target, in: turn)
      if self.operation(operation, matchesTarget: resolved, rawTarget: target) {
        score += 50
      }
    }

    if let destination = expected.destination {
      let resolved = resolvedTarget(destination, in: turn)
      if self.operation(operation, matchesDestination: resolved, rawDestination: destination) {
        score += 50
      }
    }

    if let title = expected.title, intentMatches(actual: operation.summary, expected: title) {
      score += 30
    }

    if let text = expected.text, intentMatches(actual: operation.text ?? operation.summary, expected: text) {
      score += 30
    }

    if let status = expected.status, operation.status == status {
      score += 10
    }

    if let dateSource = expected.dateSource {
      if dateSource == "none", operation.date == nil {
        score += 10
      } else if dateSource != "none", operation.date != nil {
        score += 10
      }
    }

    if let date = expected.date, formattedDate(operation.date) == date {
      score += 10
    }

    if let tags = expected.tags, normalizedSet(operation.appliedTags ?? []) == normalizedSet(tags) {
      score += 10
    }

    if let needsConfirmation = expected.needsConfirmation, operation.needsConfirmation == needsConfirmation {
      score += 10
    }

    if let state = expected.state, operation.state == state {
      score += 10
    }

    return score
  }

  private static func resolvedTarget(_ target: String, in turn: ReplayTurnResult) -> String {
    if let alias = turn.expectedTargetAliases[target] {
      return alias
    }
    if let semanticRef = semanticStagedRef(target, in: turn) {
      return semanticRef
    }
    return target
  }

  private static func normalized(_ value: String?) -> String {
    guard let value else { return "" }
    return value
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
      .split(whereSeparator: { $0.isWhitespace || $0.isNewline })
      .joined(separator: " ")
  }

  private static func intentMatches(actual: String?, expected: String) -> Bool {
    ReplayTurnResult.intentMatches(actual: actual ?? "", expected: expected)
  }

  private static func semanticStagedRef(_ target: String, in turn: ReplayTurnResult) -> String? {
    let pieces = target.split(separator: ":").map(String.init)
    guard pieces.count >= 3, pieces[0] == "staged" else {
      return nil
    }

    let state = pieces[1]
    guard let kind = OperationKind(rawValue: pieces[2]) else {
      return nil
    }
    let ordinal = pieces.count >= 4 ? pieces[3] : "first"
    let candidates = turn.actualPostSnapshot?.stagedOperations.filter { operation in
      operation.kind == kind && semanticStateMatches(operation, state: state)
    } ?? turn.actualStagedOperations.filter { operation in
      operation.kind == kind && semanticStateMatches(operation, state: state)
    }
    guard !candidates.isEmpty else {
      return nil
    }

    switch ordinal {
    case "first":
      return candidates.first?.ref
    case "last", "latest":
      return candidates.last?.ref
    default:
      if let index = Int(ordinal), candidates.indices.contains(index - 1) {
        return candidates[index - 1].ref
      }
      return nil
    }
  }

  private static func semanticStateMatches(_ operation: StagedOperation, state: String) -> Bool {
    switch state {
    case "active":
      operation.isActive
    case "pending":
      operation.state == .pendingConfirmation
    case "retracted":
      operation.state == .retracted
    case "any":
      true
    default:
      false
    }
  }

  private static func normalizedSet(_ values: [String]) -> Set<String> {
    Set(values.map { normalized($0) }.filter { !$0.isEmpty })
  }

  private static func formattedDate(_ date: Date?) -> String? {
    guard let date else { return nil }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
    let components = calendar.dateComponents([.year, .month, .day], from: date)
    guard let year = components.year, let month = components.month, let day = components.day else {
      return nil
    }
    return String(format: "%04d-%02d-%02d", year, month, day)
  }

  private static func counts(_ values: [OperationKind]) -> [OperationKind: Int] {
    values.reduce(into: [:]) { result, kind in
      result[kind, default: 0] += 1
    }
  }

  private static func finalStateGateStatus(
    providerPassed: Bool,
    expectedSnapshot: ExpectedSnapshotAssertion?,
    finalStatePassed: Bool?
  ) -> ReplayGateStatus {
    guard expectedSnapshot != nil else {
      return .notEligible
    }
    guard providerPassed else {
      return .notEligible
    }
    return finalStatePassed == true ? .pass : .fail
  }

  private static func finalStateFailures(for turn: ReplayTurnResult) -> [String] {
    guard let expected = turn.expectedSnapshot else {
      return []
    }
    guard let snapshot = turn.actualPostSnapshot else {
      return ["missingPostTurnSnapshot"]
    }

    var failures: [String] = []
    if let stage = expected.stage, snapshot.stage != stage {
      failures.append("stage expected \(stage.rawValue) actual \(snapshot.stage.rawValue)")
    }
    if let subStep = expected.subStep, snapshot.subStep != subStep {
      failures.append("subStep expected \(subStep.rawValue) actual \(snapshot.subStep.rawValue)")
    }
    if let focusIndex = expected.focusIndex {
      let actualFocusIndex = snapshot.progress.total == 0 ? 0 : max(snapshot.progress.index - 1, 0)
      if actualFocusIndex != focusIndex {
        failures.append("focusIndex expected \(focusIndex) actual \(actualFocusIndex)")
      }
    }
    if let stagedOperationCount = expected.stagedOperationCount,
       snapshot.stagedOperations.count != stagedOperationCount {
      failures.append("stagedOperationCount expected \(stagedOperationCount) actual \(snapshot.stagedOperations.count)")
    }

    let activeRefs = Set(snapshot.stagedOperations.filter(\.isActive).map(\.ref))
    let pendingRefs = Set(snapshot.stagedOperations.filter { $0.state == .pendingConfirmation }.map(\.ref))
    for ref in expected.activeStagedRefs ?? [] {
      let resolvedRef = resolvedTarget(ref, in: turn)
      if !activeRefs.contains(resolvedRef) {
        failures.append("activeStagedRefs missing \(ref)")
      }
    }
    for ref in expected.absentActiveStagedRefs ?? [] {
      let resolvedRef = resolvedTarget(ref, in: turn)
      if activeRefs.contains(resolvedRef) {
        failures.append("absentActiveStagedRefs still active \(ref)")
      }
    }
    for ref in expected.retractedStagedRefs ?? [] {
      let resolvedRef = resolvedTarget(ref, in: turn)
      if activeRefs.contains(resolvedRef) {
        failures.append("retractedStagedRefs still active \(ref)")
      }
    }
    for ref in expected.pendingConfirmationRefs ?? [] {
      let resolvedRef = resolvedTarget(ref, in: turn)
      if !pendingRefs.contains(resolvedRef) {
        failures.append("pendingConfirmationRefs missing \(ref)")
      }
    }
    return failures
  }

  private static func providerErrorClass(for turn: ReplayTurnResult) -> String? {
    if let providerError = turn.providerError {
      return classifyProviderError(providerError)
    }
    return turn.providerCallTraces
      .lazy
      .compactMap(\.errorClass)
      .first
  }

  private static func classifyProviderError(_ error: String) -> String {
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
    if error.contains("missingAPIKey") || error.contains("missingCredential") {
      return "missingCredential"
    }
    return "providerError"
  }
}

public enum ReplayTurnDetails {
  public static func expectedTargetAliases(from snapshot: ReviewSnapshot) -> [String: String] {
    var aliases: [String: String] = [:]
    if snapshot.focus.project != nil {
      aliases["currentProject"] = "P1"
    }
    if !snapshot.focus.tasks.isEmpty {
      aliases["currentTask"] = "T1"
    }
    if let latestStagedChange = snapshot.stagedOperations.last(where: { $0.isActive }) {
      aliases["latestStagedChange"] = latestStagedChange.ref
    }
    return aliases
  }

  public static func affectedStagedOperations(from output: EngineOutput) -> [StagedOperation] {
    guard !output.affectedStagedRefs.isEmpty else { return [] }
    let affectedRefs = Set(output.affectedStagedRefs)
    return output.snapshot.stagedOperations.filter { affectedRefs.contains($0.ref) }
  }

  public static func providerCallTraces(from error: Error) -> [ProviderCallTrace] {
    guard let traceError = error as? ProviderCallTraceError else {
      return []
    }
    return [traceError.trace]
  }
}

public struct ReplayReport: Equatable, Sendable {
  public var turns: [ReplayTurnResult]

  public init(turns: [ReplayTurnResult]) {
    self.turns = turns
  }

  public var passed: Bool {
    turns.allSatisfy(\.passed)
  }

  public var passedCount: Int {
    turns.filter(\.passed).count
  }

  public var semanticPassedCount: Int {
    turns.filter(\.semanticPassed).count
  }

  public var allRepliesRespectVoiceBudget: Bool {
    turns.allSatisfy { $0.spokenReplyWordCount <= 30 && $0.spokenReplyQuestionCount <= 1 && !$0.spokenReplyHasUnsafeWriteClaim }
  }
}

public struct GoldenReplayRunner: Sendable {
  private let brain: any CoachBrain
  private let sessionFactory: @Sendable () -> ReviewSession

  public init(
    brain: any CoachBrain,
    sessionFactory: @escaping @Sendable () -> ReviewSession = { ReviewSession.previewStageA() }
  ) {
    self.brain = brain
    self.sessionFactory = sessionFactory
  }

  public func run(_ cases: [GoldenTurnCase]) async throws -> ReplayReport {
    let session = sessionFactory()
    let store = InMemorySessionStore(session: session)
    let engine = ReviewEngine(session: session, brain: brain, store: store)
    var latestSnapshot = session.snapshot
    var turns: [ReplayTurnResult] = []

    for testCase in cases {
      let expectedTargetAliases = ReplayTurnDetails.expectedTargetAliases(from: latestSnapshot)
      let output = try await engine.submitText(testCase.utterance, asrConfidence: 1)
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
    }

    return ReplayReport(turns: turns)
  }
}

public enum GoldenReplayError: Error {
  case invalidLine(number: Int, error: Error)
}
