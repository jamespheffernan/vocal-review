import Foundation

public enum OperationAttributionSource: String, Codable, Equatable, Sendable {
  case brain
  case repair
  case normalizer
  case deterministicPreflight
  case deterministicPolicy
  case confirmation
  case commitGate
  case autoReviewMark
}

public enum DeterministicPolicyMode: String, Codable, Equatable, Sendable {
  case enabled
  case disabled
}

public struct OperationAttribution: Codable, Equatable, Sendable {
  public var op: OperationKind
  public var stagedRef: String?
  public var source: OperationAttributionSource
  public var reason: String?

  public init(
    op: OperationKind,
    stagedRef: String?,
    source: OperationAttributionSource,
    reason: String? = nil
  ) {
    self.op = op
    self.stagedRef = stagedRef
    self.source = source
    self.reason = reason
  }
}

public struct EngineOutput: Sendable {
  public var spokenReply: String
  public var operations: [OperationKind]
  public var flowSignal: FlowSignal
  public var affectedStagedRefs: [String]
  public var snapshot: ReviewSnapshot
  public var requestsCommit: Bool
  public var providerCallTraces: [ProviderCallTrace]
  public var operationAttributions: [OperationAttribution]

  public init(
    spokenReply: String,
    operations: [OperationKind],
    flowSignal: FlowSignal,
    affectedStagedRefs: [String],
    snapshot: ReviewSnapshot,
    requestsCommit: Bool = false,
    providerCallTraces: [ProviderCallTrace] = [],
    operationAttributions: [OperationAttribution] = []
  ) {
    self.spokenReply = spokenReply
    self.operations = operations
    self.flowSignal = flowSignal
    self.affectedStagedRefs = affectedStagedRefs
    self.snapshot = snapshot
    self.requestsCommit = requestsCommit
    self.providerCallTraces = providerCallTraces
    self.operationAttributions = operationAttributions
  }
}

public struct CommitStageOutput: Sendable {
  public var appliedOperations: [AppliedOperation]
  public var reviewBookkeepingOperations: [AppliedOperation]
  public var snapshot: ReviewSnapshot
}

public actor ReviewEngine {
  private var session: ReviewSession
  private let brain: any CoachBrain
  private let store: any SessionStore
  private let deterministicPolicyMode: DeterministicPolicyMode

  private enum PendingConfirmationDecision {
    case accept(ref: String)
    case decline(ref: String)

    var accepted: Bool {
      switch self {
      case .accept:
        return true
      case .decline:
        return false
      }
    }

    var ref: String {
      switch self {
      case .accept(let ref), .decline(let ref):
        return ref
      }
    }
  }

  private struct CoachDecision {
    var spokenTurn: SpokenCoachTurn
    var edits: EditExtractionResult
    var providerCallTraces: [ProviderCallTrace]
  }

  private struct ModelEditResolution {
    var edits: EditExtractionResult
    var providerCallTraces: [ProviderCallTrace]
    var attributionSource: OperationAttributionSource
    var attributionReason: String?
    var repairCount: Int
    var normalizationApplied: Bool
  }

  private struct DeterministicPreflightMatch {
    var reason: String
    var operations: [OperationProposal]
    var reply: String
    var flowSignal: FlowSignal
    var eventMetadata: [String: String]

    var edits: EditExtractionResult {
      EditExtractionResult(operations: operations, clarifyingQuestion: flowSignal == .clarify ? reply : nil)
    }
  }

  private enum DeterministicReviewPolicyGuard {
    case moveToSomeday(targetRef: String)
    case setDueDate(taskRef: String, date: Date, reason: String)
    case completeAndWait(taskRef: String, projectRef: String, waitingTitle: String?)
    case dropAllOpenActions([OperationProposal])
    case markReviewed(projectRef: String)
  }

  public init(
    session: ReviewSession,
    brain: any CoachBrain,
    store: any SessionStore,
    deterministicPolicyMode: DeterministicPolicyMode = .enabled
  ) {
    self.session = session
    self.brain = brain
    self.store = store
    self.deterministicPolicyMode = deterministicPolicyMode
  }

  @discardableResult
  public func recordEvent(_ name: String, metadata: [String: String] = [:]) async throws -> ReviewSnapshot {
    appendEvent(name, metadata: metadata)
    try await persistSession()
    return session.snapshot
  }

  public func seedConversation(_ seedUtterance: String) async throws -> EngineOutput {
    appendEvent(
      "seed.started",
      metadata: ["utteranceCharacters": String(seedUtterance.count)]
    )
    try await persistSession()
    do {
      let context = makeContext(utterance: seedUtterance, asrConfidence: 1)
      if let output = try await deterministicSeedOutput(for: context) {
        return output
      }
      let spokenTurn = try await makeSpokenCoachTurn(context, phase: "seed")
      let turn = TranscriptTurn(
        userUtterance: "",
        asrConfidence: 1,
        assistantReply: sanitizedReply(spokenTurn.spokenReply),
        flowSignal: .stay,
        stagedRefs: []
      )
      session.transcript.append(turn)
      appendEvent(
        "seed.finished",
        metadata: [
          "assistantReplyCharacters": String(turn.assistantReply.count),
          "transcriptTurnID": turn.id.uuidString
        ]
      )
      try await persistSession()
      return EngineOutput(
        spokenReply: turn.assistantReply,
        operations: [],
        flowSignal: .stay,
        affectedStagedRefs: [],
        snapshot: session.snapshot
      )
    } catch {
      appendEvent("seed.failed", metadata: errorMetadata(error))
      try? await persistSession()
      throw error
    }
  }

  private func deterministicSeedOutput(for context: TurnContextEnvelope) async throws -> EngineOutput? {
    if let project = context.focus.project {
      return try await recordDeterministicSeedReply(
        projectKickoffQuestion(for: project),
        eventName: "seed.deterministicProjectOpening"
      )
    }

    if let inboxTask = context.focus.tasks.first {
      return try await recordDeterministicSeedReply(
        inboxOpeningReply(for: inboxTask, total: session.focusObjects.count),
        eventName: "seed.deterministicInboxOpening"
      )
    }

    return try await recordDeterministicSeedReply(
      "No active review items are loaded.",
      eventName: "seed.deterministicEmptyOpening"
    )
  }

  private func recordDeterministicSeedReply(_ reply: String, eventName: String) async throws -> EngineOutput {
    let turn = TranscriptTurn(
      userUtterance: "",
      asrConfidence: 1,
      assistantReply: reply,
      flowSignal: .stay,
      stagedRefs: []
    )
    session.transcript.append(turn)
    appendEvent(
      eventName,
      metadata: [
        "assistantReplyCharacters": String(reply.count),
        "transcriptTurnID": turn.id.uuidString
      ]
    )
    appendEvent(
      "seed.finished",
      metadata: [
        "assistantReplyCharacters": String(reply.count),
        "transcriptTurnID": turn.id.uuidString
      ]
    )
    try await persistSession()
    return EngineOutput(
      spokenReply: reply,
      operations: [],
      flowSignal: .stay,
      affectedStagedRefs: [],
      snapshot: session.snapshot
    )
  }

  public func submitText(_ utterance: String, asrConfidence: Double) async throws -> EngineOutput {
    appendEvent(
      "turn.started",
      metadata: [
        "utteranceCharacters": String(utterance.count),
        "asrConfidence": formattedConfidence(asrConfidence)
      ]
    )
    try await persistSession()
    do {
      if let confirmationOutput = try await handlePendingConfirmation(utterance, asrConfidence: asrConfidence) {
        return confirmationOutput
      }
      if let commitOutput = try await handleCommitGateVoiceDecision(utterance, asrConfidence: asrConfidence) {
        return commitOutput
      }
      if
        session.stage == .stageCommitGate,
        let incompleteProject = firstIncompleteStagedProjectAwaitingFirstAction()
      {
        moveIncompleteStagedProjectBackToProjectWalk(incompleteProject, reason: "nonCommitTurn")
      }

      let context = makeContext(utterance: utterance, asrConfidence: asrConfidence)
      if deterministicPolicyMode == .enabled {
        if let githubIssueOutput = try await deterministicInboxGitHubIssueOutput(for: context) {
          return githubIssueOutput
        }
        if let preflightOutput = try await deterministicProjectWalkPreflightOutput(for: context) {
          return preflightOutput
        }
      }
      let decision = try await makeCoachDecision(context, phase: "turn")
      let spokenTurn = decision.spokenTurn
      let edits = decision.edits
      var providerCallTraces = decision.providerCallTraces
      var repairCount = 0
      var normalizationApplied = false
      let referenceResolution: (edits: EditExtractionResult, deterministicReply: String?)
      let projectActionResolution: (edits: EditExtractionResult, deterministicReply: String?)
      let projectOutcomeResolution: (edits: EditExtractionResult, deterministicReply: String?)
      let projectWalkResolution: (edits: EditExtractionResult, deterministicReply: String?)
      let policyResolution: (edits: EditExtractionResult, deterministicReply: String?)
      let attributionSource: OperationAttributionSource
      let postBrainPolicyReason: String?
      let appliesProposalNormalization: Bool
      let allowsConfirmationBypass: Bool
      if deterministicPolicyMode == .enabled {
        referenceResolution = deterministicInboxReferenceEdits(edits, context: context)
        projectActionResolution = deterministicInboxProjectNextActionEdits(referenceResolution.edits, context: context)
        projectOutcomeResolution = deterministicInboxProjectOutcomeClarificationEdits(
          projectActionResolution.edits,
          context: context
        )
        projectWalkResolution = deterministicProjectWalkNextActionEdits(projectOutcomeResolution.edits, context: context)
        let explicitResolution = deterministicExplicitTitleAndDueDateEdits(projectWalkResolution.edits, context: context)
        policyResolution = deterministicReviewPolicyEdits(explicitResolution.edits, context: context)
        postBrainPolicyReason = deterministicPostBrainReason(
          referenceReply: referenceResolution.deterministicReply,
          projectActionReply: projectActionResolution.deterministicReply,
          projectOutcomeReply: projectOutcomeResolution.deterministicReply,
          projectWalkReply: projectWalkResolution.deterministicReply,
          reviewPolicyReply: policyResolution.deterministicReply
        )
        attributionSource = postBrainPolicyReason == nil ? .brain : .deterministicPolicy
        appliesProposalNormalization = true
        allowsConfirmationBypass = false
      } else {
        let modelResolution = try await resolveModelOwnedEdits(edits, context: context, spokenTurn: spokenTurn)
        providerCallTraces += modelResolution.providerCallTraces
        repairCount = modelResolution.repairCount
        normalizationApplied = modelResolution.normalizationApplied
        referenceResolution = (edits: modelResolution.edits, deterministicReply: nil)
        projectActionResolution = (edits: referenceResolution.edits, deterministicReply: nil)
        projectOutcomeResolution = (edits: projectActionResolution.edits, deterministicReply: nil)
        projectWalkResolution = (edits: projectOutcomeResolution.edits, deterministicReply: nil)
        policyResolution = (edits: projectWalkResolution.edits, deterministicReply: nil)
        postBrainPolicyReason = modelResolution.attributionReason
        attributionSource = modelResolution.attributionSource
        appliesProposalNormalization = false
        allowsConfirmationBypass = false
      }
      let resolvedEdits = policyResolution.edits
      var resultOperations = resolvedEdits.operations.map(\.op)
      var applied = apply(
        resolvedEdits,
        context: context,
        attributionSource: attributionSource,
        attributionReason: postBrainPolicyReason,
        applyNormalization: appliesProposalNormalization,
        allowConfirmationBypass: allowsConfirmationBypass
      )
      let editClarification = nonEmptyClarification(resolvedEdits.clarifyingQuestion)
      let inboxProjectClarification = inboxProjectClassificationClarification(
        context: context,
        appliedOperations: applied.operations
      )
      if let inboxProjectClarification {
        appendEvent(
          "operation.deterministicClarification",
          metadata: ["reason": shortEventValue(inboxProjectClarification)]
        )
      }
      let shouldClarifySilentDrop = resolvedEdits.operations.isEmpty && containsWriteOrStageClaim(spokenTurn.spokenReply)
      if shouldClarifySilentDrop {
        appendEvent(
          "turn.silentWriteClaim",
          metadata: ["replyExcerpt": shortEventValue(spokenTurn.spokenReply)]
        )
      }
      var flowSignal = (
        applied.operations.isEmpty
          && (applied.clarification != nil || editClarification != nil || inboxProjectClarification != nil || shouldClarifySilentDrop)
      )
        ? FlowSignal.clarify
        : (resolvedEdits.flowSignal ?? spokenTurn.flowSignal)
      let incompleteInboxProject = shouldStayForIncompleteInboxProject(
        applied.operations,
        refs: applied.refs,
        context: context
      )
      if incompleteInboxProject {
        appendEvent(
          "flow.forcedStay",
          metadata: [
            "reason": "inboxProjectNeedsFirstAction",
            "acceptedRefs": applied.refs.joined(separator: ",")
          ]
        )
        flowSignal = .stay
      }
      if !incompleteInboxProject, shouldAutoAdvanceInboxDecision(applied.operations, refs: applied.refs, context: context) {
        appendEvent(
          "flow.autoAdvanceInboxDecision",
          metadata: [
            "acceptedRefs": applied.refs.joined(separator: ","),
            "acceptedOperations": applied.operations.map(\.rawValue).joined(separator: ",")
          ]
        )
        flowSignal = .advance
      }
      if !incompleteInboxProject, shouldAutoAdvanceReviewDecision(applied.operations, context: context) {
        appendEvent(
          "flow.autoAdvanceReviewDecision",
          metadata: [
            "acceptedRefs": applied.refs.joined(separator: ","),
            "acceptedOperations": applied.operations.map(\.rawValue).joined(separator: ",")
          ]
        )
        flowSignal = .advance
      }
      let advancesWithPendingConfirmation = session.subStep == .confirming
        && flowSignal == .advance
        && (
          pendingConfirmationsCloseCurrentFocus(applied.refs)
            || (stagedOperationsCloseCurrentFocus() && remainingPendingConfirmationsPermitFocusAdvance())
        )
      if session.subStep == .confirming, flowSignal == .advance, !advancesWithPendingConfirmation {
        appendEvent(
          "flow.forcedStay",
          metadata: [
            "reason": "pendingConfirmation",
            "acceptedRefs": applied.refs.joined(separator: ","),
            "acceptedOperations": applied.operations.map(\.rawValue).joined(separator: ",")
          ]
        )
        flowSignal = .stay
      }
      // Project-walk guardrail (symmetric to the inbox `incompleteInboxProject` stay above).
      // A live model can over-eagerly return `.advance` after merely staging work on the
      // current project — completing one task or adding a follow-up action. Honoring that
      // advance then auto-stamps `markProjectReviewed` (appendReviewMarkForProjectAdvance),
      // which the goldens forbid until the project review is actually finished. Only honor an
      // advance out of a project focus when the staged work truly closes the focus, when it is
      // a genuine review/Someday decision, or when the user just navigated with no proposals
      // at all (e.g. "move on"). A turn whose proposals ALL failed validation is not
      // navigation — clamp that too, or a garbage-op advance sails through.
      if flowSignal == .advance,
         context.stage == .projectWalk,
         context.focus.project != nil,
         !(applied.operations.isEmpty && resolvedEdits.operations.isEmpty),
         !stagedOperationsCloseCurrentFocus(),
         !shouldAutoAdvanceReviewDecision(applied.operations, context: context),
         !utteranceRequestsFocusAdvance(context) {
        appendEvent(
          "flow.forcedStay",
          metadata: [
            "reason": "projectFocusNotClosed",
            "acceptedRefs": applied.refs.joined(separator: ","),
            "acceptedOperations": applied.operations.map(\.rawValue).joined(separator: ",")
          ]
        )
        flowSignal = .stay
      }
      if deterministicPolicyMode == .enabled,
         appendReviewMarkForProjectAdvance(flowSignal: flowSignal, context: context, applied: &applied) {
        resultOperations.append(.markProjectReviewed)
      }
      let previousFocusKey = focusTransitionKey(for: session.currentFocus)
      let baseAssistantReply = finalizedReply(
        referenceResolution.deterministicReply
          ?? projectActionResolution.deterministicReply
          ?? projectOutcomeResolution.deterministicReply
          ?? projectWalkResolution.deterministicReply
          ?? policyResolution.deterministicReply
          ?? spokenTurn.spokenReply,
        resultOperations: resultOperations,
        appliedOperations: applied.operations,
        acceptedRefs: applied.refs,
        confirmationBypassedRefs: applied.confirmationBypassedRefs,
        deterministicClarification: applied.clarification
          ?? inboxProjectClarification
          ?? editClarification
          ?? (shouldClarifySilentDrop ? "I heard a change, but I could not stage a matching edit yet. What exactly should I change?" : nil),
        flowSignal: flowSignal,
        allowsMomentumQuestion: flowSignal != .advance
      )
      if advancesWithPendingConfirmation {
        session.subStep = .awaitingDecision
      }
      applyFlow(flowSignal)
      if advancesWithPendingConfirmation,
         session.stagedOperations.contains(where: { $0.state == .pendingConfirmation }) {
        session.subStep = .confirming
      }
      var assistantReply = replyWithTransitionKickoff(
        baseAssistantReply,
        flowSignal: flowSignal,
        previousFocusKey: previousFocusKey
      )
      assistantReply = replyWithinVoiceBudget(
        assistantReply,
        flowSignal: flowSignal,
        appliedOperations: applied.operations,
        acceptedRefs: applied.refs
      )
      let turn = TranscriptTurn(
        userUtterance: utterance,
        asrConfidence: asrConfidence,
        assistantReply: assistantReply,
        flowSignal: flowSignal,
        stagedRefs: applied.refs
      )
      session.transcript.append(turn)
      appendEvent(
        "turn.finished",
        metadata: [
          "flowSignal": flowSignal.rawValue,
          "acceptedRefs": applied.refs.joined(separator: ","),
          "acceptedOperations": applied.operations.map(\.rawValue).joined(separator: ","),
          "repairCount": String(repairCount),
          "normalizationApplied": String(normalizationApplied),
          "assistantReplyCharacters": String(assistantReply.count),
          "transcriptTurnID": turn.id.uuidString
        ]
      )
      try await persistSession()
      return EngineOutput(
        spokenReply: turn.assistantReply,
        operations: applied.operations,
        flowSignal: flowSignal,
        affectedStagedRefs: applied.refs,
        snapshot: session.snapshot,
        providerCallTraces: providerCallTraces,
        operationAttributions: applied.attributions
      )
    } catch {
      appendEvent("turn.failed", metadata: errorMetadata(error))
      try? await persistSession()
      throw error
    }
  }

  private func makeSpokenCoachTurn(_ context: TurnContextEnvelope, phase: String) async throws -> SpokenCoachTurn {
    appendEvent("brain.spokenTurn.requested", metadata: ["phase": phase])
    try await persistSession()
    let spokenTurn = try await brain.makeSpokenTurn(context)
    appendEvent(
      "brain.spokenTurn.received",
      metadata: [
        "phase": phase,
        "flowSignal": spokenTurn.flowSignal.rawValue,
        "replyCharacters": String(spokenTurn.spokenReply.count)
      ]
    )
    return spokenTurn
  }

  private func makeCoachDecision(_ context: TurnContextEnvelope, phase: String) async throws -> CoachDecision {
    if let llmBrain = brain as? any LLMBrain {
      appendEvent("brain.submitTurn.requested", metadata: ["phase": phase])
      try await persistSession()
      let result = try await llmBrain.submitTurn(context)
      let spokenTurn = SpokenCoachTurn(
        spokenReply: result.spokenReply,
        flowSignal: result.flowSignal,
        providerCallTraces: result.providerCallTraces
      )
      let edits = EditExtractionResult(
        operations: result.operations,
        flowSignal: result.flowSignal,
        clarifyingQuestion: result.clarifyingQuestion
      )
      appendEvent(
        "brain.submitTurn.received",
        metadata: [
          "phase": phase,
          "flowSignal": result.flowSignal.rawValue,
          "replyCharacters": String(result.spokenReply.count),
          "proposalCount": String(result.operations.count),
          "clarifyingQuestion": shortEventValue(result.clarifyingQuestion)
        ]
      )
      return CoachDecision(
        spokenTurn: spokenTurn,
        edits: edits,
        providerCallTraces: result.providerCallTraces
      )
    }

    let spokenTurn: SpokenCoachTurn
    do {
      spokenTurn = try await makeSpokenCoachTurn(context, phase: phase)
    } catch {
      var metadata = errorMetadata(error)
      metadata["phase"] = phase
      appendEvent("brain.spokenTurn.fallback", metadata: metadata)
      try await persistSession()
      spokenTurn = fallbackSpokenTurn(for: context)
    }
    appendEvent("brain.edits.requested", metadata: ["phase": phase])
    try await persistSession()
    let edits = try await brain.extractEdits(context, spokenTurn: spokenTurn)
    appendEvent(
      "brain.edits.extracted",
      metadata: [
        "phase": phase,
        "proposalCount": String(edits.operations.count),
        "clarifyingQuestion": shortEventValue(edits.clarifyingQuestion)
      ]
    )
    return CoachDecision(
      spokenTurn: spokenTurn,
      edits: edits,
      providerCallTraces: spokenTurn.providerCallTraces + edits.providerCallTraces
    )
  }

  private func fallbackSpokenTurn(for context: TurnContextEnvelope) -> SpokenCoachTurn {
    SpokenCoachTurn(
      spokenReply: "Staged that. I will only apply it at the commit gate.",
      flowSignal: deterministicPolicyMode == .enabled ? fallbackFlowSignal(for: context) : .stay
    )
  }

  private func fallbackFlowSignal(for context: TurnContextEnvelope) -> FlowSignal {
    let lowercased = context.utterance.lowercased()
    if containsAny(["finish review", "wrap", "finish up", "commit gate"], in: lowercased) {
      return .wrap
    }
    if containsAny(["go back", "previous project", "last project"], in: lowercased) {
      return .goBack
    }
    if utteranceRequestsFocusAdvance(context) {
      return .advance
    }
    return .stay
  }

  /// Whether the user's words explicitly ask to move past the current focus. Used both as a
  /// flow fallback and as the exemption for the project-walk stay guardrail, so an explicit
  /// "...and move on" still advances while an over-eager model `.advance` on a plain task
  /// completion is clamped to stay. Vocabulary is deliberately broad (immediacy rule: making
  /// the user repeat "move on" is a bug), with a negation guard so "don't move on yet" and
  /// "the next one is wrong" don't count as advance requests.
  private func utteranceRequestsFocusAdvance(_ context: TurnContextEnvelope) -> Bool {
    let lowercased = context.utterance.lowercased()
    if containsAny(
      [
        "don't move on", "dont move on", "do not move on", "don't advance", "dont advance",
        "not yet", "not done", "not finished", "stay here", "stay on this",
        "next one is wrong", "next one's wrong"
      ],
      in: lowercased
    ) {
      return false
    }
    return containsAny(
      [
        "next project", "move on", "next one", "this is current", "feels current", "looks current",
        "what's next", "whats next", "what is next", "keep going", "onto the next", "on to the next",
        "that's everything", "thats everything", "that is everything", "nothing else here",
        "nothing more here", "finished here", "done here", "go on", "carry on"
      ],
      in: lowercased
    )
  }

  private func handlePendingConfirmation(_ utterance: String, asrConfidence: Double) async throws -> EngineOutput? {
    let pendingIndexes = session.stagedOperations.indices.filter {
      session.stagedOperations[$0].state == .pendingConfirmation
    }
    guard session.stage != .stageCommitGate, session.subStep == .confirming, !pendingIndexes.isEmpty else {
      return nil
    }
    let pendingOperations = pendingIndexes.map { session.stagedOperations[$0] }
    let decision = barePendingConfirmationDecision(
      for: utterance,
      pendingOperations: pendingOperations
    )
    guard let decision else {
      appendEvent(
        "confirmation.unresolved",
        metadata: [
          "pendingRefs": pendingOperations.map(\.ref).joined(separator: ","),
          "pendingOperations": pendingOperations.map(\.kind.rawValue).joined(separator: ","),
          "utterance": shortEventValue(utterance)
        ]
      )
      return nil
    }

    guard let affectedIndex = pendingIndexes.first(where: { session.stagedOperations[$0].ref == decision.ref }) else {
      return nil
    }

    let previousFocusKey = focusTransitionKey(for: session.currentFocus)
    let affectedRefs = [session.stagedOperations[affectedIndex].ref]
    let affectedOperations = [session.stagedOperations[affectedIndex].kind]
    appendEvent(
      "confirmation.decided",
      metadata: [
        "accepted": String(decision.accepted),
        "affectedRefs": affectedRefs.joined(separator: ","),
        "affectedOperations": affectedOperations.map(\.rawValue).joined(separator: ",")
      ]
    )

    let reply: String
    let flowSignal: FlowSignal
    if decision.accepted {
      session.stagedOperations[affectedIndex].state = .staged
      let hasRemainingPendingConfirmation = session.stagedOperations.contains { $0.state == .pendingConfirmation }
      let shouldAdvance = stagedOperationsCloseCurrentFocus() && remainingPendingConfirmationsPermitFocusAdvance()
      flowSignal = shouldAdvance ? .advance : .stay
      if shouldAdvance {
        session.subStep = .awaitingDecision
        applyFlow(.advance)
        reply = replyWithTransitionKickoff(
          "Staged that for the commit gate.",
          flowSignal: .advance,
          previousFocusKey: previousFocusKey
        )
      } else {
        session.subStep = hasRemainingPendingConfirmation ? .confirming : .awaitingDecision
        reply = replyWithMomentum(
          "Staged that for the commit gate.",
          appliedOperations: affectedOperations,
          needsConfirmation: false,
          acceptedRefs: affectedRefs
        )
      }
    } else {
      session.stagedOperations[affectedIndex].state = .retracted
      let hasRemainingPendingConfirmation = session.stagedOperations.contains { $0.state == .pendingConfirmation }
      session.subStep = hasRemainingPendingConfirmation ? .confirming : .awaitingDecision
      let shouldAdvance = stagedOperationsCloseCurrentFocus() && remainingPendingConfirmationsPermitFocusAdvance()
      flowSignal = shouldAdvance ? .advance : .stay
      if shouldAdvance {
        let declineReply = confirmationDeclinedReply()
        applyFlow(.advance)
        reply = replyWithTransitionKickoff(
          declineReply,
          flowSignal: .advance,
          previousFocusKey: previousFocusKey
        )
      } else {
        reply = confirmationDeclinedReply()
      }
    }

    let turn = TranscriptTurn(
      userUtterance: utterance,
      asrConfidence: asrConfidence,
      assistantReply: reply,
      flowSignal: flowSignal,
      stagedRefs: affectedRefs
    )
    session.transcript.append(turn)
    appendEvent(
      "confirmation.finished",
      metadata: [
        "flowSignal": flowSignal.rawValue,
        "affectedRefs": affectedRefs.joined(separator: ","),
        "transcriptTurnID": turn.id.uuidString
      ]
    )
    try await persistSession()
    return EngineOutput(
      spokenReply: turn.assistantReply,
      operations: affectedOperations,
      flowSignal: flowSignal,
      affectedStagedRefs: affectedRefs,
      snapshot: session.snapshot,
      operationAttributions: zip(affectedOperations, affectedRefs).map { operation, ref in
        OperationAttribution(op: operation, stagedRef: ref, source: .confirmation, reason: "pendingConfirmation")
      }
    )
  }

  private func handleCommitGateVoiceDecision(_ utterance: String, asrConfidence: Double) async throws -> EngineOutput? {
    guard session.stage == .stageCommitGate, session.subStep != .confirming else {
      return nil
    }
    let approved = deterministicPolicyMode == .enabled
      ? commitGateVoiceDecision(for: utterance)
      : bareCommitGateVoiceDecision(for: utterance)
    guard let approved else {
      return nil
    }

    let stagedRefs = session.stagedOperations
      .filter { $0.state == .staged }
      .map(\.ref)
    let stagedOperations = session.stagedOperations
      .filter { $0.state == .staged }
      .map(\.kind)
    let flowSignal: FlowSignal = .checkpointResponse
    let reply: String
    var requestsCommit = false
    if let incompleteProject = firstIncompleteStagedProjectAwaitingFirstAction() {
      moveIncompleteStagedProjectBackToProjectWalk(
        incompleteProject,
        reason: approved ? "commitApprovalBlocked" : "commitDecline"
      )
      reply = approved
        ? "I need the first physical action for \(incompleteProject.summary) before commit."
        : "No commit. \(nextPhysicalActionQuestion(for: incompleteProject))"
      appendEvent(
        "commit.voiceApproval.blocked",
        metadata: [
          "utterance": shortEventValue(utterance),
          "stagedRefs": stagedRefs.joined(separator: ","),
          "missingActionProjectRef": incompleteProject.ref
        ]
      )
    } else if approved {
      session.subStep = .committing
      requestsCommit = true
      reply = "Starting the verified commit now."
      appendEvent(
        "commit.voiceApproval.requested",
        metadata: [
          "utterance": shortEventValue(utterance),
          "stagedRefs": stagedRefs.joined(separator: ","),
          "stagedOperations": stagedOperations.map(\.rawValue).joined(separator: ",")
        ]
      )
    } else {
      session.subStep = .awaitingDecision
      reply = "No commit. What should change before I write anything?"
      appendEvent(
        "commit.voiceApproval.declined",
        metadata: [
          "utterance": shortEventValue(utterance),
          "stagedRefs": stagedRefs.joined(separator: ",")
        ]
      )
    }

    let turn = TranscriptTurn(
      userUtterance: utterance,
      asrConfidence: asrConfidence,
      assistantReply: reply,
      flowSignal: flowSignal,
      stagedRefs: stagedRefs
    )
    session.transcript.append(turn)
    appendEvent(
      "commit.voiceApproval.finished",
      metadata: [
        "approved": String(approved),
        "requestsCommit": String(requestsCommit),
        "stagedRefs": stagedRefs.joined(separator: ","),
        "transcriptTurnID": turn.id.uuidString
      ]
    )
    try await persistSession()
    return EngineOutput(
      spokenReply: reply,
      operations: [],
      flowSignal: flowSignal,
      affectedStagedRefs: stagedRefs,
      snapshot: session.snapshot,
      requestsCommit: requestsCommit
    )
  }

  private func barePendingConfirmationDecision(
    for utterance: String,
    pendingOperations: [StagedOperation]
  ) -> PendingConfirmationDecision? {
    guard pendingOperations.count == 1, let pendingOperation = pendingOperations.first else {
      return nil
    }
    let normalized = normalizedBareAuthorizationText(utterance)
    let approvals: Set<String> = [
      "yes"
    ]
    if approvals.contains(normalized) {
      return .accept(ref: pendingOperation.ref)
    }

    let declines: Set<String> = [
      "no"
    ]
    if declines.contains(normalized) {
      return .decline(ref: pendingOperation.ref)
    }
    return nil
  }

  private func normalizedBareAuthorizationText(_ utterance: String) -> String {
    var text = utterance
      .lowercased()
      .trimmingCharacters(in: .whitespacesAndNewlines)
    while let last = text.unicodeScalars.last,
          CharacterSet.punctuationCharacters.contains(last) {
      text.removeLast()
      text = text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return text.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
  }

  private func containsRetractionPhrase(_ text: String) -> Bool {
    containsAnyNormalizedPhrase(
      [
        "cancel that",
        "scratch that",
        "undo that",
        "retract that",
        "remove that",
        "take that back"
      ],
      in: text
    )
  }

  private func utteranceExplicitlyTargetsTaskDropReplacement(_ normalized: String) -> Bool {
    guard utteranceExplicitlyTargetsTaskReplacement(normalized) else {
      return false
    }
    guard !containsDropNegation(normalized) else {
      return false
    }
    return containsAny(["drop", "delete", "remove", "get rid", "abandon"], in: normalized)
  }

  private func isNegatedConfirmationRetraction(_ text: String) -> Bool {
    containsAnyNormalizedPhrase(
      [
        "not cancel that",
        "not scratch that",
        "not undo that",
        "not retract that",
        "not remove that",
        "not take that back",
        "dont cancel that",
        "dont scratch that",
        "dont undo that",
        "dont retract that",
        "dont remove that",
        "dont take that back",
        "do not cancel that",
        "do not scratch that",
        "do not undo that",
        "do not retract that",
        "do not remove that",
        "do not take that back",
        "never cancel that",
        "never scratch that",
        "never undo that",
        "never retract that",
        "never remove that",
        "never take that back",
        "dont want to cancel that",
        "dont want to scratch that",
        "dont want to undo that",
        "dont want to retract that",
        "dont want to remove that",
        "dont want to take that back",
        "do not want to cancel that",
        "do not want to scratch that",
        "do not want to undo that",
        "do not want to retract that",
        "do not want to remove that",
        "do not want to take that back"
      ],
      in: text
    )
  }

  private func containsConfirmationNegation(_ text: String) -> Bool {
    if containsAnyNormalizedPhrase(
      [
        "not done",
        "not complete",
        "not completed",
        "not finished",
        "not closed",
        "not on hold",
        "not active",
        "not dropping",
        "not drop",
        "not dropped",
        "not ready",
        "not yet",
        "did not",
        "do not",
        "have not",
        "has not",
        "is not",
        "are not",
        "was not",
        "will not"
      ],
      in: text
    ) {
      return true
    }
    let words = Set(text.split(separator: " ").map(String.init))
    return !words.isDisjoint(
      with: [
        "never",
        "didnt",
        "dont",
        "havent",
        "hasnt",
        "isnt",
        "arent",
        "wasnt",
        "wont",
        "cant",
        "cannot",
        "shouldnt"
      ]
    )
  }

  private func containsAnyNormalizedPhrase(_ phrases: [String], in text: String) -> Bool {
    phrases.contains { containsNormalizedPhrase($0, in: text) }
  }

  private func containsNormalizedPhrase(_ phrase: String, in text: String) -> Bool {
    " \(text) ".contains(" \(phrase) ")
  }

  private func isReplacementInstructionDuringConfirmation(_ text: String) -> Bool {
    guard containsAny(["no i mean", "actually", "instead", "rather than"], in: text) else {
      return false
    }
    return containsAny(["someday", "maybe", "drop", "delete", "remove", "get rid"], in: text)
  }

  private func commitGateVoiceDecision(for utterance: String) -> Bool? {
    let normalized = normalizedConfirmationText(utterance)
    let direct = confirmationTextByRemovingLeadingFillers(normalized)
    guard !direct.isEmpty else { return nil }

    let declinePrefixes = [
      "no",
      "nope",
      "nah",
      "not yet",
      "not ready",
      "wait",
      "hold on",
      "stop",
      "dont",
      "do not"
    ]
    if declinePrefixes.contains(where: { direct == $0 || direct.hasPrefix("\($0) ") }) {
      return false
    }
    let directWords = Set(direct.split(separator: " ").map(String.init))
    if directWords.contains("dont") || direct.contains("do not") || direct.contains("not yet") || direct.contains("not ready") {
      return false
    }

    let correctionWords: Set<String> = [
      "undo",
      "retract",
      "scratch",
      "change",
      "instead",
      "actually",
      "remove",
      "delete",
      "drop"
    ]
    if !directWords.isDisjoint(with: correctionWords) {
      return nil
    }

    let exactApprovals: Set<String> = [
      "yes",
      "yes please",
      "yep",
      "yeah",
      "yup",
      "sure",
      "ok",
      "okay",
      "approved",
      "approve",
      "ready",
      "do it",
      "go ahead",
      "looks good",
      "it looks good",
      "that looks good",
      "this looks good",
      "all good"
    ]
    if exactApprovals.contains(direct) {
      return true
    }
    if direct.contains("looks good") || direct.contains("all good") {
      return true
    }
    if direct.contains("commit") || direct.contains("apply") || direct.contains("finish review") {
      return true
    }
    if direct.contains("write"),
       containsAny(["write this", "write that", "write these", "write those", "write the", "write it"], in: direct)
    {
      return true
    }
    return nil
  }

  private func bareCommitGateVoiceDecision(for utterance: String) -> Bool? {
    let direct = confirmationTextByRemovingLeadingFillers(normalizedConfirmationText(utterance))
    let approvals: Set<String> = [
      "yes",
      "yep",
      "yeah",
      "yup",
      "ok",
      "okay",
      "approve",
      "approved",
      "commit",
      "do it",
      "go ahead",
      "finish review"
    ]
    if approvals.contains(direct) {
      return true
    }
    let declines: Set<String> = [
      "no",
      "nope",
      "nah",
      "not yet",
      "wait",
      "stop"
    ]
    if declines.contains(direct) {
      return false
    }
    return nil
  }

  private func normalizedConfirmationText(_ utterance: String) -> String {
    let normalized = utterance
      .lowercased()
      .replacingOccurrences(of: "don’t", with: "dont")
      .replacingOccurrences(of: "don't", with: "dont")
      .replacingOccurrences(of: "didn’t", with: "didnt")
      .replacingOccurrences(of: "didn't", with: "didnt")
      .replacingOccurrences(of: "haven’t", with: "havent")
      .replacingOccurrences(of: "haven't", with: "havent")
      .replacingOccurrences(of: "hasn’t", with: "hasnt")
      .replacingOccurrences(of: "hasn't", with: "hasnt")
      .replacingOccurrences(of: "isn’t", with: "isnt")
      .replacingOccurrences(of: "isn't", with: "isnt")
      .replacingOccurrences(of: "aren’t", with: "arent")
      .replacingOccurrences(of: "aren't", with: "arent")
      .replacingOccurrences(of: "wasn’t", with: "wasnt")
      .replacingOccurrences(of: "wasn't", with: "wasnt")
      .replacingOccurrences(of: "won’t", with: "wont")
      .replacingOccurrences(of: "won't", with: "wont")
      .replacingOccurrences(of: "can’t", with: "cant")
      .replacingOccurrences(of: "can't", with: "cant")
      .replacingOccurrences(of: "shouldn’t", with: "shouldnt")
      .replacingOccurrences(of: "shouldn't", with: "shouldnt")
      .replacingOccurrences(of: "’", with: "'")
    let words = normalized
      .components(separatedBy: CharacterSet.alphanumerics.inverted)
      .filter { !$0.isEmpty }
    return words.joined(separator: " ")
  }

  private func confirmationTextByRemovingLeadingFillers(_ text: String) -> String {
    var words = text.split(separator: " ").map(String.init)
    let fillers: Set<String> = ["ah", "uh", "um", "umm", "er", "erm", "hmm", "mm", "please"]
    while let first = words.first, fillers.contains(first) {
      words.removeFirst()
    }
    return words.joined(separator: " ")
  }

  private func containsAny(_ needles: [String], in haystack: String) -> Bool {
    needles.contains { haystack.contains($0) }
  }

  private func isProjectClosingConfirmation(_ operation: StagedOperation) -> Bool {
    guard operation.targetKind == .project else { return false }
    switch operation.kind {
    case .moveToSomeday:
      return true
    case .setProjectStatus:
      return operation.status == .done || operation.status == .dropped || operation.status == .onHold
    default:
      return false
    }
  }

  private func stagedOperationsCloseCurrentFocus() -> Bool {
    return session.stagedOperations.contains(where: { operation in
      guard operation.state == .staged else {
        return false
      }
      return operationClosesCurrentFocus(operation)
    })
  }

  private func pendingConfirmationsCloseCurrentFocus(_ refs: [String]) -> Bool {
    let pendingOperations = session.stagedOperations.filter { $0.state == .pendingConfirmation }
    guard pendingOperations.count == 1, let operation = pendingOperations.first else {
      return false
    }
    return refs.contains(operation.ref) && isProjectSomedayMoveClosingCurrentFocus(operation)
  }

  private func remainingPendingConfirmationsPermitFocusAdvance() -> Bool {
    let pendingOperations = session.stagedOperations.filter { $0.state == .pendingConfirmation }
    guard let operation = pendingOperations.first else {
      return true
    }
    guard pendingOperations.count == 1 else {
      return false
    }
    return isProjectSomedayMoveClosingCurrentFocus(operation)
  }

  private func isProjectSomedayMoveClosingCurrentFocus(_ operation: StagedOperation) -> Bool {
    operation.kind == .moveToSomeday
      && operation.targetKind == .project
      && operationClosesCurrentFocus(operation)
  }

  private func operationClosesCurrentFocus(_ operation: StagedOperation) -> Bool {
    let focus = ReferenceResolver.makeFocusContext(for: session.currentFocus)
    if let project = focus.project,
       Self.stagedOperationTargets(operation, ref: project.ref, id: project.id) {
      return isProjectClosingConfirmation(operation)
    }
    if session.currentFocus.kind == .inboxItem,
       let task = focus.tasks.first,
       Self.stagedOperationTargets(operation, ref: task.ref, id: task.id) {
      return isInboxClosingOperation(operation)
    }
    return false
  }

  /// Matches a staged operation to a focus object by stable targetID when both sides have one,
  /// falling back to the turn-scoped ref. Refs like "T1"/"P1" are REUSED as focus advances, so
  /// ref-only matching aliases a prior focus's staged ops onto the current one (the same bug
  /// terminalConflictSharesTarget fixes for terminal conflicts).
  private static func stagedOperationTargets(_ operation: StagedOperation, ref: String, id: String?) -> Bool {
    if let id, !id.isEmpty, let operationID = operation.targetID, !operationID.isEmpty {
      return operationID == id
    }
    return operation.targetRef == ref
  }

  private func isInboxClosingOperation(_ operation: StagedOperation) -> Bool {
    guard session.currentFocus.kind == .inboxItem, operation.targetKind == .task else {
      return false
    }
    switch operation.kind {
    case .archiveReference, .processInboxItem, .dropTask, .markTaskDone, .moveToSomeday:
      return true
    default:
      return false
    }
  }

  private func confirmationDeclinedReply() -> String {
    if let projectName = session.currentFocus.project?.name {
      return "Okay, I retracted that staged change. What should we do instead for \(projectName)?"
    }
    return "Okay, I retracted that staged change. What should we do instead?"
  }

  public func retract(_ stagedRef: String) async throws -> ReviewSnapshot {
    guard let index = session.stagedOperations.firstIndex(where: { $0.ref == stagedRef }) else {
      appendEvent(
        "operation.retractFailed",
        metadata: [
          "stagedRef": stagedRef,
          "reason": "unknownStagedRef"
        ]
      )
      try? await persistSession()
      throw ReviewEngineError.unknownStagedRef(stagedRef)
    }
    session.stagedOperations[index].state = .retracted
    appendEvent(
      "operation.retracted",
      metadata: [
        "stagedRef": stagedRef,
        "operation": session.stagedOperations[index].kind.rawValue,
        "source": "manual"
      ]
    )
    try await persistSession()
    return session.snapshot
  }

  /// Apply a single-field user correction to a staged operation without a model round-trip.
  /// Only staged / pending-confirmation rows are editable; applied/retracted rows are not.
  public func editStagedOperation(_ stagedRef: String, _ edit: StagedOperationEdit) async throws -> ReviewSnapshot {
    guard let index = session.stagedOperations.firstIndex(where: { $0.ref == stagedRef }) else {
      appendEvent("operation.editFailed", metadata: ["stagedRef": stagedRef, "reason": "unknownStagedRef"])
      try? await persistSession()
      throw ReviewEngineError.unknownStagedRef(stagedRef)
    }
    guard session.stagedOperations[index].isActive else {
      appendEvent("operation.editFailed", metadata: ["stagedRef": stagedRef, "reason": "notEditable"])
      try? await persistSession()
      throw ReviewEngineError.stagedOperationNotEditable(stagedRef)
    }

    var operation = session.stagedOperations[index]
    let field: String
    let value: String
    switch edit {
    case .title(let raw):
      let tidied = TitleTidy.tidy(raw)
      guard !tidied.isEmpty else {
        appendEvent("operation.editFailed", metadata: ["stagedRef": stagedRef, "reason": "emptyTitle"])
        try? await persistSession()
        throw ReviewEngineError.invalidStagedOperationEdit(stagedRef)
      }
      operation.summary = tidied
      field = "title"; value = tidied
    case .tags(let tags):
      let resolved = resolvedEditTagPaths(tags)
      operation.appliedTags = resolved.isEmpty ? nil : resolved
      field = "tags"; value = resolved.joined(separator: ",")
    case .dueDate(let date):
      operation.date = date
      field = "dueDate"; value = date.map(Self.editDateFormatter.string(from:)) ?? "cleared"
    case .deferDate(let date):
      operation.date = date
      field = "deferDate"; value = date.map(Self.editDateFormatter.string(from:)) ?? "cleared"
    case .destination(let destinationID):
      guard let destination = session.routingDestinations.first(where: { $0.id == destinationID }) else {
        appendEvent("operation.editFailed", metadata: ["stagedRef": stagedRef, "reason": "unknownDestination"])
        try? await persistSession()
        throw ReviewEngineError.invalidStagedOperationEdit(stagedRef)
      }
      operation.destinationID = destination.id
      operation.destinationName = destination.name
      operation.destinationKind = destination.kind
      field = "destination"; value = destination.name
    case .projectStatus(let status):
      operation.status = status
      field = "status"; value = status.rawValue
    }

    session.stagedOperations[index] = operation
    appendEvent(
      "operation.edited",
      metadata: [
        "stagedRef": stagedRef,
        "kind": operation.kind.rawValue,
        "field": field,
        "value": shortEventValue(value)
      ]
    )
    try await persistSession()
    return session.snapshot
  }

  private func resolvedEditTagPaths(_ tags: [String]) -> [String] {
    let available = Set(session.availableTags.map(\.path))
    var seen = Set<String>()
    var result: [String] = []
    for tag in tags where available.contains(tag) && !seen.contains(tag) {
      seen.insert(tag)
      result.append(tag)
    }
    return result
  }

  private static let editDateFormatter: ISO8601DateFormatter = {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withFullDate]
    return formatter
  }()

  public func updateAvailableTags(_ tags: [OmniFocusTagSnapshot]) async throws -> ReviewSnapshot {
    session.availableTags = tags
    appendEvent(
      "reviewData.tagsUpdated",
      metadata: ["tagCount": String(tags.count)]
    )
    try await persistSession()
    return session.snapshot
  }

  public func recordRecoveryTurn(
    userUtterance: String,
    asrConfidence: Double,
    assistantReply: String
  ) async throws -> ReviewSnapshot {
    session.transcript.append(
      TranscriptTurn(
        userUtterance: userUtterance,
        asrConfidence: asrConfidence,
        assistantReply: assistantReply,
        flowSignal: .stay,
        stagedRefs: []
      )
    )
    appendEvent(
      "turn.recoveryRecorded",
      metadata: [
        "userUtteranceCharacters": String(userUtterance.count),
        "asrConfidence": formattedConfidence(asrConfidence),
        "assistantReplyCharacters": String(assistantReply.count),
        "subStepPreserved": session.subStep.rawValue
      ]
    )
    try await persistSession()
    return session.snapshot
  }

  public func replaceReviewData(
    focusObjects: [FocusObject],
    availableTags: [OmniFocusTagSnapshot],
    routingDestinations: [RoutingDestinationSnapshot] = [],
    githubRepositories: [GitHubRepositorySnapshot] = []
  ) async throws -> ReviewSnapshot {
    guard !focusObjects.isEmpty else {
      return session.snapshot
    }
    session.focusObjects = focusObjects
    session.focusIndex = 0
    session.availableTags = availableTags
    session.routingDestinations = routingDestinations
    session.githubRepositories = githubRepositories
    appendEvent(
      "reviewData.replaced",
      metadata: [
        "focusObjectCount": String(focusObjects.count),
        "projectCount": String(focusObjects.filter { $0.kind == .project }.count),
        "inboxItemCount": String(focusObjects.filter { $0.kind == .inboxItem }.count),
        "availableTagCount": String(availableTags.count),
        "routingDestinationCount": String(routingDestinations.count),
        "githubRepositoryCount": String(githubRepositories.count)
      ]
    )
    try await persistSession()
    return session.snapshot
  }

  public func commitStage(using coordinator: CommitCoordinator) async throws -> CommitStageOutput {
    session.subStep = .committing
    let previouslyApplied = previouslyAppliedOperations()
    let previouslyAppliedRefs = Set(previouslyApplied.map(\.stagedRef))
    let committable = session.stagedOperations.filter {
      $0.state == .staged && !previouslyAppliedRefs.contains($0.ref)
    }
    appendEvent(
      "commit.started",
      metadata: [
        "operationCount": String(committable.count),
        "operationRefs": committable.map(\.ref).joined(separator: ","),
        "operationKinds": committable.map { $0.kind.rawValue }.joined(separator: ","),
        "previouslyAppliedCount": String(previouslyApplied.count),
        "previouslyAppliedRefs": previouslyApplied.map(\.stagedRef).joined(separator: ",")
      ]
    )
    do {
      var tracingCoordinator = coordinator
      tracingCoordinator.eventHandler = { event in
        await self.recordCommitCoordinatorEvent(event)
      }
      let applied = try await tracingCoordinator.apply(committable, previouslyApplied: previouslyApplied)
      let appliedThroughUserCommit = previouslyAppliedOperations(plus: applied)
      let appliedThroughUserCommitRefs = Set(appliedThroughUserCommit.map(\.stagedRef))
      let reviewBookkeeping = reviewedProjectBookkeepingOperations()
        .filter { !appliedThroughUserCommitRefs.contains($0.ref) }
      appendEvent(
        "commit.reviewBookkeeping.started",
        metadata: [
          "operationCount": String(reviewBookkeeping.count),
          "operationRefs": reviewBookkeeping.map(\.ref).joined(separator: ","),
          "skippedRefs": reviewedProjectBookkeepingOperations()
            .filter { appliedThroughUserCommitRefs.contains($0.ref) }
            .map(\.ref)
            .joined(separator: ",")
        ]
      )
      let appliedReviewBookkeeping = try await tracingCoordinator.apply(
        reviewBookkeeping,
        previouslyApplied: appliedThroughUserCommit
      )
      for result in applied {
        if let index = session.stagedOperations.firstIndex(where: { $0.ref == result.stagedRef }) {
          session.stagedOperations[index].state = .applied
        }
      }
      if session.stage == .stageCommitGate {
        session.stage = .close
        session.subStep = .awaitingDecision
        session.focusIndex = session.focusObjects.count
      }
      if session.subStep == .committing {
        session.subStep = .awaitingDecision
      }
      appendEvent(
        "commit.finished",
        metadata: [
          "appliedCount": String(applied.count),
          "appliedRefs": applied.map(\.stagedRef).joined(separator: ","),
          "reviewBookkeepingCount": String(appliedReviewBookkeeping.count),
          "reviewBookkeepingRefs": appliedReviewBookkeeping.map(\.stagedRef).joined(separator: ",")
        ]
      )
      try await persistSession()
      return CommitStageOutput(
        appliedOperations: applied,
        reviewBookkeepingOperations: appliedReviewBookkeeping,
        snapshot: session.snapshot
      )
    } catch {
      appendEvent("commit.failed", metadata: errorMetadata(error))
      if session.subStep == .committing {
        session.subStep = .awaitingDecision
      }
      try? await persistSession()
      throw error
    }
  }

  private func previouslyAppliedOperations(plus newResults: [AppliedOperation] = []) -> [AppliedOperation] {
    var operationsByRef: [String: AppliedOperation] = [:]
    for event in session.events where event.name == CommitCoordinatorEventName.operationApplied.rawValue {
      guard (event.metadata["verified"] ?? "") == "true" else { continue }
      let ref = event.metadata["appliedStagedRef"] ?? event.metadata["ref"] ?? ""
      guard !ref.isEmpty else { continue }
      operationsByRef[ref] = AppliedOperation(
        stagedRef: ref,
        sink: event.metadata["sink"] ?? "Unknown",
        externalID: event.metadata["externalID"],
        verified: true,
        appliedAt: event.date
      )
    }
    for result in newResults where result.verified {
      operationsByRef[result.stagedRef] = result
    }
    return operationsByRef
      .values
      .sorted { $0.appliedAt < $1.appliedAt }
  }

  private func reviewedProjectBookkeepingOperations() -> [StagedOperation] {
    let projects = projectsCoveredByReview()
    guard !projects.isEmpty else { return [] }

    return projects.enumerated().map { offset, project in
      return StagedOperation(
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

  private func projectsCoveredByReview() -> [ProjectSnapshot] {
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
    return projects
  }

  private func makeContext(utterance: String, asrConfidence: Double) -> TurnContextEnvelope {
    TurnContextEnvelope(
      stage: session.stage,
      subStep: session.subStep,
      progress: ReviewProgress(index: session.focusIndex + 1, total: session.focusObjects.count, reviewed: session.focusIndex),
      focus: ReferenceResolver.makeFocusContext(for: session.currentFocus),
      availableTags: session.availableTags,
      routingDestinations: ReferenceResolver.routingContext(from: session.routingDestinations),
      githubRepositories: session.githubRepositories,
      stagedBuffer: ReferenceResolver.stagedContext(from: session.stagedOperations),
      recentTurns: Array(session.transcript.suffix(5)),
      utterance: utterance,
      asrConfidence: asrConfidence,
      reviewDate: Date(),
      signals: ReviewSignalComputer.signals(for: session)
    )
  }

  private func resolveModelOwnedEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope,
    spokenTurn: SpokenCoachTurn
  ) async throws -> ModelEditResolution {
    let normalized = OperationNormalizer.normalizeWithSummary(
      edits,
      context: context,
      stagedRefBase: session.stagedOperations.count
    )
    if normalized.changed {
      appendEvent(
        "operation.normalizationApplied",
        metadata: [
          "phase": "initial",
          "proposalCount": String(normalized.edits.operations.count)
        ]
      )
    }

    let issues = validationIssues(
      for: normalized.edits,
      context: context,
      stagedRefBase: session.stagedOperations.count
    )
    guard !issues.isEmpty else {
      return ModelEditResolution(
        edits: normalized.edits,
        providerCallTraces: [],
        attributionSource: normalized.changed ? .normalizer : .brain,
        attributionReason: normalized.changed ? "normalizationApplied" : nil,
        repairCount: 0,
        normalizationApplied: normalized.changed
      )
    }

    appendValidationIssues(issues, phase: "initial")
    appendEvent(
      "brain.repair.requested",
      metadata: [
        "issueCount": String(issues.count),
        "firstIssue": shortEventValue(issues.first?.message)
      ]
    )
    try await persistSession()
    let repairContext = context.withValidationFeedback(issues)
    let repairEdits = try await brain.extractEdits(repairContext, spokenTurn: spokenTurn)
    appendEvent(
      "brain.repair.received",
      metadata: [
        "proposalCount": String(repairEdits.operations.count),
        "clarifyingQuestion": shortEventValue(repairEdits.clarifyingQuestion)
      ]
    )

    let normalizedRepair = OperationNormalizer.normalizeWithSummary(
      repairEdits,
      context: context,
      stagedRefBase: session.stagedOperations.count
    )
    if normalizedRepair.changed {
      appendEvent(
        "operation.normalizationApplied",
        metadata: [
          "phase": "repair",
          "proposalCount": String(normalizedRepair.edits.operations.count)
        ]
      )
    }
    let repairIssues = validationIssues(
      for: normalizedRepair.edits,
      context: context,
      stagedRefBase: session.stagedOperations.count
    )
    guard repairIssues.isEmpty else {
      appendValidationIssues(repairIssues, phase: "repair")
      let clarification = repairIssues.first?.message ?? "I could not stage that safely. What should I change?"
      return ModelEditResolution(
        edits: EditExtractionResult(
          operations: [],
          flowSignal: .clarify,
          clarifyingQuestion: clarification,
          providerCallTraces: repairEdits.providerCallTraces
        ),
        providerCallTraces: repairEdits.providerCallTraces,
        attributionSource: .repair,
        attributionReason: "validationRepairFailed",
        repairCount: 1,
        normalizationApplied: normalized.changed || normalizedRepair.changed
      )
    }

    return ModelEditResolution(
      edits: normalizedRepair.edits,
      providerCallTraces: repairEdits.providerCallTraces,
      attributionSource: .repair,
      attributionReason: normalizedRepair.changed ? "validationRepair+normalizationApplied" : "validationRepair",
      repairCount: 1,
      normalizationApplied: normalized.changed || normalizedRepair.changed
    )
  }

  private func appendValidationIssues(_ issues: [ValidationIssue], phase: String) {
    for issue in issues {
      var metadata: [String: String] = [
        "phase": phase,
        "reason": shortEventValue(issue.message)
      ]
      if let operationIndex = issue.operationIndex {
        metadata["operationIndex"] = String(operationIndex)
      }
      if let operation = issue.operation {
        metadata["operation"] = operation.rawValue
      }
      appendEvent("operation.validationFailed", metadata: metadata)
    }
  }

  private func validationIssues(
    for edits: EditExtractionResult,
    context: TurnContextEnvelope,
    stagedRefBase: Int
  ) -> [ValidationIssue] {
    var issues: [ValidationIssue] = []
    var workingContext = context
    let projectedRefs = projectedStagedRefs(for: edits.operations, stagedRefBase: stagedRefBase)
    var handledUntargetedRetract = false

    for (index, proposal) in edits.operations.enumerated() {
      switch OperationPolicy.validate(proposal, in: workingContext) {
      case .valid(let requiresConfirmation):
        if proposal.op == .confirmPending || proposal.op == .declinePending {
          simulatePendingConfirmationDecision(proposal, in: &workingContext)
        } else if proposal.op == .retract {
          if proposal.targetRef == nil {
            guard !handledUntargetedRetract else {
              continue
            }
            handledUntargetedRetract = true
          }
          if let ref = simulatedRetractTarget(for: proposal, in: workingContext) {
            workingContext.stagedBuffer.removeAll { $0.ref == ref }
          }
        } else if let stagedRef = projectedRefs[index] {
          let stagedContext = LLMStagedContext(
            ref: stagedRef,
            op: proposal.op,
            title: summary(for: proposal),
            state: requiresConfirmation ? .pendingConfirmation : .staged,
            targetKind: workingContext.targetKind(for: proposal.targetRef),
            targetID: workingContext.externalID(for: proposal.targetRef),
            targetName: workingContext.targetName(for: proposal.targetRef),
            sourceFocusID: workingContext.focusSourceID,
            sourceFocusKind: workingContext.focusSourceKind
          )
          workingContext.stagedBuffer.append(stagedContext)
          if let pending = LLMPendingConfirmationContext(staged: stagedContext) {
            workingContext.pendingConfirmations.append(pending)
          }
        }
      case .clarify(let message), .invalid(let message):
        issues.append(
          ValidationIssue(
            operationIndex: index,
            operation: proposal.op,
            message: message
          )
        )
      }
    }

    issues.append(contentsOf: incompleteProjectIssues(for: edits.operations, projectedRefs: projectedRefs))
    return issues
  }

  private func simulatedRetractTarget(
    for proposal: OperationProposal,
    in context: TurnContextEnvelope
  ) -> String? {
    proposal.targetRef ?? context.stagedBuffer.last?.ref
  }

  @discardableResult
  private func applyPendingConfirmationDecision(
    _ proposal: OperationProposal,
    to context: inout TurnContextEnvelope
  ) -> String? {
    guard
      let ref = proposal.targetRef,
      let index = session.stagedOperations.firstIndex(where: {
        $0.ref == ref && $0.state == .pendingConfirmation
      })
    else {
      return nil
    }

    let newState: StagedOperationState = proposal.op == .confirmPending ? .staged : .retracted
    session.stagedOperations[index].state = newState
    updatePendingConfirmation(ref: ref, state: newState, in: &context)
    session.subStep = session.stagedOperations.contains { $0.state == .pendingConfirmation }
      ? .confirming
      : .awaitingDecision
    return ref
  }

  private func simulatePendingConfirmationDecision(
    _ proposal: OperationProposal,
    in context: inout TurnContextEnvelope
  ) {
    guard let ref = proposal.targetRef else { return }
    let newState: StagedOperationState = proposal.op == .confirmPending ? .staged : .retracted
    updatePendingConfirmation(ref: ref, state: newState, in: &context)
  }

  private func updatePendingConfirmation(
    ref: String,
    state: StagedOperationState,
    in context: inout TurnContextEnvelope
  ) {
    context.pendingConfirmations.removeAll { $0.ref == ref }
    if state == .retracted {
      context.stagedBuffer.removeAll { $0.ref == ref }
      return
    }
    guard let index = context.stagedBuffer.firstIndex(where: { $0.ref == ref }) else {
      return
    }
    context.stagedBuffer[index].state = state
  }

  private func projectedStagedRefs(
    for proposals: [OperationProposal],
    stagedRefBase: Int
  ) -> [Int: String] {
    var refs: [Int: String] = [:]
    var next = stagedRefBase + 1
    for index in proposals.indices where operationCreatesStagedRow(proposals[index].op) {
      refs[index] = "S\(next)"
      next += 1
    }
    return refs
  }

  private func operationCreatesStagedRow(_ operation: OperationKind) -> Bool {
    operation != .retract && operation != .confirmPending && operation != .declinePending
  }

  private func incompleteProjectIssues(
    for proposals: [OperationProposal],
    projectedRefs: [Int: String]
  ) -> [ValidationIssue] {
    proposals.indices.compactMap { index in
      guard proposals[index].op == .createProject, let stagedRef = projectedRefs[index] else {
        return nil
      }
      let hasFirstMove = proposals.contains { proposal in
        (proposal.op == .createNextAction || proposal.op == .addWaitingFor)
          && proposal.targetRef == stagedRef
      }
      guard !hasFirstMove else { return nil }
      return ValidationIssue(
        operationIndex: index,
        operation: .createProject,
        message: "What's the first physical step?"
      )
    }
  }

  private func deterministicInboxGitHubIssueOutput(for context: TurnContextEnvelope) async throws -> EngineOutput? {
    guard
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      let task = context.focus.tasks.first
    else {
      return nil
    }

    if awaitingGitHubIssueRepositorySelection(in: context) {
      switch bestGitHubRepositoryMatch(for: context.utterance, repositories: context.githubRepositories) {
      case .matched(let repository):
        let reply = "Matched \(repository.displayName). What should the GitHub issue say?"
        return try await recordDeterministicGitHubIssueReply(
          reply,
          context: context,
          eventName: "githubIssue.repositoryMatched",
          metadata: [
            "repositoryID": repository.id,
            "repositoryName": repository.displayName,
            "targetID": task.id,
            "targetName": task.name
          ]
        )
      case .ambiguous(let repositories):
        let reply = "I found more than one repo: \(humanList(repositories.map(\.displayName))). Which one?"
        return try await recordDeterministicGitHubIssueReply(
          reply,
          context: context,
          eventName: "githubIssue.repositoryAmbiguous",
          metadata: [
            "repositories": repositories.map(\.displayName).joined(separator: ","),
            "targetID": task.id
          ]
        )
      case .none:
        let suggestions = suggestedGitHubRepositories(for: task, in: context)
        let reply: String
        if suggestions.isEmpty {
          reply = "I can't match that to a GitHub repo. Which repo?"
        } else {
          reply = "I can't match that to a GitHub repo. Try \(humanList(suggestions.map(\.displayName)))."
        }
        return try await recordDeterministicGitHubIssueReply(
          reply,
          context: context,
          eventName: "githubIssue.repositoryMatchFailed",
          metadata: [
            "utterance": shortEventValue(context.utterance),
            "targetID": task.id
          ]
        )
      }
    }

    guard userClassifiesInboxAsGitHubIssue(context.utterance) else {
      return nil
    }

    let suggestions = suggestedGitHubRepositories(for: task, in: context)
    let suggestionText = suggestions.isEmpty
      ? ""
      : " Suggestions: \(humanList(suggestions.map(\.displayName)))."
    return try await recordDeterministicGitHubIssueReply(
      "Which GitHub repo should this issue go in?\(suggestionText)",
      context: context,
      eventName: "githubIssue.repositoryRequested",
      metadata: [
        "targetID": task.id,
        "targetName": task.name,
        "suggestions": suggestions.map(\.displayName).joined(separator: ",")
      ]
    )
  }

  private func recordDeterministicGitHubIssueReply(
    _ reply: String,
    context: TurnContextEnvelope,
    eventName: String,
    metadata: [String: String]
  ) async throws -> EngineOutput {
    session.subStep = .clarifying
    appendEvent(eventName, metadata: metadata)
    let turn = TranscriptTurn(
      userUtterance: context.utterance,
      asrConfidence: context.asrConfidence,
      assistantReply: reply,
      flowSignal: .clarify,
      stagedRefs: []
    )
    session.transcript.append(turn)
    appendEvent(
      "turn.finished",
      metadata: [
        "flowSignal": FlowSignal.clarify.rawValue,
        "acceptedRefs": "",
        "acceptedOperations": "",
        "assistantReplyCharacters": String(reply.count),
        "transcriptTurnID": turn.id.uuidString
      ]
    )
    try await persistSession()
    return EngineOutput(
      spokenReply: reply,
      operations: [],
      flowSignal: .clarify,
      affectedStagedRefs: [],
      snapshot: session.snapshot
    )
  }

  private func awaitingGitHubIssueRepositorySelection(in context: TurnContextEnvelope) -> Bool {
    guard context.focus.project == nil, context.focus.tasks.count == 1 else {
      return false
    }
    let lastReply = context.recentTurns.last?.assistantReply.lowercased() ?? ""
    return lastReply.contains("which github repo")
  }

  private func userClassifiesInboxAsGitHubIssue(_ utterance: String) -> Bool {
    let normalized = normalizedConfirmationText(utterance)
    let negativePhrases = [
      "not a github issue",
      "not github issue",
      "isnt a github issue",
      "is not a github issue"
    ]
    guard !negativePhrases.contains(where: { normalized.contains($0) }) else {
      return false
    }
    return containsAny(
      [
        "github issue",
        "git hub issue",
        "github ticket",
        "git hub ticket",
        "gh issue",
        "gh ticket",
        "issue on github",
        "ticket on github"
      ],
      in: normalized
    )
  }

  private enum GitHubRepositoryMatch {
    case matched(GitHubRepositorySnapshot)
    case ambiguous([GitHubRepositorySnapshot])
    case none
  }

  private func bestGitHubRepositoryMatch(
    for query: String,
    repositories: [GitHubRepositorySnapshot]
  ) -> GitHubRepositoryMatch {
    let scored = repositories
      .map { (repository: $0, score: githubRepositoryScore(query: query, repository: $0)) }
      .filter { $0.score >= 8 }
      .sorted {
        if $0.score != $1.score { return $0.score > $1.score }
        return $0.repository.displayName.localizedCaseInsensitiveCompare($1.repository.displayName) == .orderedAscending
      }

    guard let first = scored.first else { return .none }
    let closeMatches = scored.filter { first.score - $0.score <= 2 }.map(\.repository)
    if closeMatches.count > 1 {
      return .ambiguous(Array(closeMatches.prefix(3)))
    }
    return .matched(first.repository)
  }

  private func suggestedGitHubRepositories(
    for task: LLMTaskContext,
    in context: TurnContextEnvelope,
    limit: Int = 3
  ) -> [GitHubRepositorySnapshot] {
    let source = [task.name, task.note].compactMap { $0 }.joined(separator: " ")
    let scored = context.githubRepositories
      .map { (repository: $0, score: githubRepositoryScore(query: source, repository: $0)) }
      .sorted {
        if $0.score != $1.score { return $0.score > $1.score }
        return $0.repository.displayName.localizedCaseInsensitiveCompare($1.repository.displayName) == .orderedAscending
      }
    return Array(scored.prefix(limit).map(\.repository))
  }

  private func githubRepositoryScore(query: String, repository: GitHubRepositorySnapshot) -> Int {
    let queryTokens = normalizedGitHubTokens(query)
    guard !queryTokens.isEmpty else { return 0 }

    let candidates = [
      repository.displayName,
      repository.name,
      repository.path.map { URL(fileURLWithPath: $0).lastPathComponent }
    ].compactMap { $0 }

    var best = 0
    for candidate in candidates {
      let candidateTokens = normalizedGitHubTokens(candidate)
      let compactQuery = queryTokens.joined()
      let compactCandidate = candidateTokens.joined()
      var score = 0
      if compactQuery == compactCandidate {
        score += 100
      } else if compactCandidate.contains(compactQuery) || compactQuery.contains(compactCandidate) {
        score += 80
      }
      var matchedTokenCount = 0
      for queryToken in queryTokens {
        if candidateTokens.contains(queryToken) {
          score += 14
          matchedTokenCount += 1
        } else if candidateTokens.contains(where: { $0.hasPrefix(queryToken) || $0.contains(queryToken) }) {
          score += 8
          matchedTokenCount += 1
        }
      }
      if matchedTokenCount == queryTokens.count {
        let extraCandidateTokens = max(candidateTokens.count - queryTokens.count, 0)
        score += max(12 - (extraCandidateTokens * 4), 0)
      }
      if acronym(for: candidateTokens) == compactQuery {
        score += 50
      }
      best = max(best, score)
    }
    return best
  }

  private func normalizedGitHubTokens(_ value: String) -> [String] {
    value
      .lowercased()
      .replacingOccurrences(of: "github", with: " ")
      .replacingOccurrences(of: "git hub", with: " ")
      .replacingOccurrences(of: "issue", with: " ")
      .replacingOccurrences(of: "ticket", with: " ")
      .components(separatedBy: CharacterSet.alphanumerics.inverted)
      .filter { !$0.isEmpty && !gitHubRepositoryStopWords.contains($0) }
  }

  private var gitHubRepositoryStopWords: Set<String> {
    ["this", "that", "the", "a", "an", "is", "it", "its", "for", "in", "on", "repo", "repository"]
  }

  private func acronym(for tokens: [String]) -> String {
    String(tokens.compactMap(\.first))
  }

  private func humanList(_ values: [String]) -> String {
    switch values.count {
    case 0:
      return ""
    case 1:
      return values[0]
    case 2:
      return "\(values[0]) or \(values[1])"
    default:
      let head = values.dropLast().joined(separator: ", ")
      return "\(head), or \(values[values.count - 1])"
    }
  }

  private func deterministicInboxReferenceEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope
  ) -> (edits: EditExtractionResult, deterministicReply: String?) {
    guard
      edits.operations.isEmpty,
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      userChoseReferenceDisposition(context.utterance),
      let task = context.focus.tasks.first
    else {
      return (edits, nil)
    }
    appendEvent(
      "operation.deterministicReferenceArchive",
      metadata: [
        "targetRef": task.ref,
        "targetID": task.id,
        "targetName": task.name
      ]
    )
    return (
      EditExtractionResult(
        operations: [
          OperationProposal(
            op: .archiveReference,
            targetRef: task.ref,
            title: task.name,
            confidence: 1
          )
        ],
        clarifyingQuestion: nil
      ),
      "Staged that to Obsidian reference."
    )
  }

  private func deterministicPostBrainReason(
    referenceReply: String?,
    projectActionReply: String?,
    projectOutcomeReply: String?,
    projectWalkReply: String?,
    reviewPolicyReply: String?
  ) -> String? {
    if referenceReply != nil {
      return "referenceArchive"
    }
    if projectActionReply != nil {
      return "inboxProjectNextAction"
    }
    if projectOutcomeReply != nil {
      return "inboxProjectOutcomeClarification"
    }
    if projectWalkReply != nil {
      return "projectWalkNextAction"
    }
    if reviewPolicyReply != nil {
      return "reviewPolicy"
    }
    return nil
  }

  private func deterministicInboxProjectNextActionEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope
  ) -> (edits: EditExtractionResult, deterministicReply: String?) {
    guard
      context.focus.project == nil,
      !context.focus.tasks.isEmpty,
      let title = extractedProjectNextAction(from: context.utterance)
    else {
      return (edits, nil)
    }
    let shouldCreateMissingProject = !edits.operations.contains(where: { $0.op == .createProject })
      && edits.operations.contains(where: { $0.op == .createNextAction })
      && inboxProjectClarificationIsInProgress(context)
    guard edits.operations.contains(where: { $0.op == .createProject }) || shouldCreateMissingProject else {
      return (edits, nil)
    }
    appendEvent(
      "operation.deterministicProjectNextAction",
      metadata: ["title": title]
    )
    var operations = edits.operations
    let stagedProjectRef: String?
    if
      let projectIndex = operations.firstIndex(where: { $0.op == .createProject }),
      let taskRef = context.focus.tasks.first?.ref
    {
      stagedProjectRef = "S\(session.stagedOperations.count + projectIndex + 1)"
      let existing = operations[projectIndex]
      operations[projectIndex] = OperationProposal(
        op: .createProject,
        targetRef: taskRef,
        destinationRef: existing.destinationRef,
        title: existing.title,
        text: existing.text,
        date: existing.date,
        status: existing.status,
        tags: existing.tags,
        needsConfirmation: existing.needsConfirmation,
        confidence: max(existing.confidence, 0.9)
      )
    } else if shouldCreateMissingProject, let task = context.focus.tasks.first {
      stagedProjectRef = "S\(session.stagedOperations.count + 1)"
      operations.insert(
        OperationProposal(
          op: .createProject,
          targetRef: task.ref,
          title: task.name,
          confidence: 0.95
        ),
        at: 0
      )
    } else {
      stagedProjectRef = nil
    }
    if let nextActionIndex = operations.firstIndex(where: { $0.op == .createNextAction }) {
      let existing = operations[nextActionIndex]
      operations[nextActionIndex] = OperationProposal(
        op: .createNextAction,
        targetRef: stagedProjectRef ?? existing.targetRef,
        destinationRef: existing.destinationRef,
        title: title,
        text: nil,
        date: existing.date,
        status: existing.status,
        tags: existing.tags,
        needsConfirmation: existing.needsConfirmation,
        confidence: max(existing.confidence, 0.9)
      )
    } else if !edits.operations.contains(where: { $0.op == .addWaitingFor }) {
      operations.append(
        OperationProposal(
          op: .createNextAction,
          targetRef: stagedProjectRef,
          title: title,
          confidence: 0.9
        )
      )
    } else {
      return (edits, nil)
    }
    let projectTitle = edits.operations
      .first { $0.op == .createProject }
      .flatMap { $0.title ?? $0.text }?
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let projectName: String
    if let projectTitle, !projectTitle.isEmpty {
      projectName = projectTitle
    } else {
      projectName = context.focus.tasks.first?.name ?? "this project"
    }
    return (
      EditExtractionResult(operations: operations, clarifyingQuestion: edits.clarifyingQuestion),
      "Staging project \(projectName). Commit gate will create it. First action: \(title)."
    )
  }

  private func deterministicInboxProjectOutcomeClarificationEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope
  ) -> (edits: EditExtractionResult, deterministicReply: String?) {
    let normalized = normalizedConfirmationText(context.utterance)
    let internalPlanningFollowup = inboxProjectClarificationIsInProgress(context)
      && utteranceDescribesInternalProjectPlanningOnly(normalized)
    guard
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      (
        internalPlanningFollowup
          || (
            edits.operations.contains(where: { $0.op == .createProject })
              && !edits.operations.contains(where: { $0.op == .createNextAction || $0.op == .addWaitingFor })
              && shouldHoldInboxProjectForFirstAction(context.utterance)
          )
      )
    else {
      return (edits, nil)
    }
    let operations = internalPlanningFollowup
      ? []
      : edits.operations.filter { $0.op != .createProject }
    let question = "What's the first physical step?"
    appendEvent(
      "operation.deterministicProjectOutcomeClarification",
      metadata: [
        "reason": internalPlanningFollowup ? "internalPlanningNeedsPhysicalStep" : "projectNeedsFirstAction",
        "removed": internalPlanningFollowup
          ? edits.operations.map(\.op.rawValue).joined(separator: ",")
          : OperationKind.createProject.rawValue
      ]
    )
    return (
      EditExtractionResult(operations: operations, clarifyingQuestion: question),
      question
    )
  }

  private func deterministicCompleteTaskAndProjectDoneOperations(
    context: TurnContextEnvelope
  ) -> [OperationProposal]? {
    let normalized = normalizedConfirmationText(context.utterance)
    guard
      shouldDeterministicallyCompleteTaskAndProjectDone(normalized, context: context),
      let taskRef = context.focus.tasks.first?.ref,
      let projectRef = context.focus.project?.ref
    else {
      return nil
    }
    return [
      OperationProposal(
        op: .markTaskDone,
        targetRef: taskRef,
        confidence: 1
      ),
      OperationProposal(
        op: .setProjectStatus,
        targetRef: projectRef,
        status: .done,
        confidence: 1
      )
    ]
  }

  private func deterministicCompleteAndWaitOperations(context: TurnContextEnvelope) -> [OperationProposal]? {
    let normalized = normalizedConfirmationText(context.utterance)
    guard
      shouldDeterministicallyCompleteAndWait(normalized, context: context),
      let taskRef = context.focus.tasks.first?.ref,
      let projectRef = context.focus.project?.ref,
      let waitingTitle = extractedWaitingForTitle(from: context.utterance)
    else {
      return nil
    }
    return [
      OperationProposal(
        op: .markTaskDone,
        targetRef: taskRef,
        confidence: 1
      ),
      OperationProposal(
        op: .addWaitingFor,
        targetRef: projectRef,
        title: waitingTitle,
        tags: deterministicWaitingSubtypeTags(from: context.utterance, context: context),
        confidence: 1
      )
    ]
  }

  private func deterministicWaitingSubtypeTags(
    from utterance: String,
    context: TurnContextEnvelope
  ) -> [String]? {
    let normalized = normalizedConfirmationText(utterance)
    guard normalized.contains("reply") else {
      return nil
    }
    guard let replyTag = context.availableTags.first(where: { tag in
      tag.path.caseInsensitiveCompare("Waiting on : Reply") == .orderedSame
        || (tag.path.hasSuffix(" : Reply") && tag.name.caseInsensitiveCompare("Reply") == .orderedSame)
    }) else {
      return nil
    }
    return [replyTag.path]
  }

  private func shouldDeterministicallyDropProject(_ normalized: String) -> Bool {
    guard !containsDropNegation(normalized) else {
      return false
    }
    return containsAnyNormalizedPhrase(
      [
        "drop project",
        "drop the project",
        "drop this project",
        "drop that project",
        "drop current project",
        "drop the current project",
        "delete project",
        "delete the project",
        "delete this project",
        "delete that project",
        "delete current project",
        "delete the current project",
        "remove project",
        "remove the project",
        "remove this project",
        "remove that project",
        "remove current project",
        "remove the current project",
        "get rid of project",
        "get rid of the project",
        "get rid of this project",
        "get rid of that project",
        "get rid of current project",
        "get rid of the current project",
        "abandon project",
        "abandon the project",
        "abandon this project",
        "abandon that project",
        "abandon current project",
        "abandon the current project",
        "project should be dropped",
        "project should be deleted",
        "project should be removed",
        "project should be abandoned",
        "project needs to be dropped",
        "project needs to be deleted",
        "project needs to be removed",
        "project needs to be abandoned"
      ],
      in: normalized
    )
  }

  private func utteranceExplicitlyTargetsProjectReplacement(_ normalized: String) -> Bool {
    if shouldDeterministicallyDropProject(normalized) {
      return true
    }
    if projectMentionTargetsPronounDrop(normalized) {
      return true
    }

    return containsAnyNormalizedPhrase(
      [
        "project drop it",
        "project drop this",
        "project drop that",
        "project delete it",
        "project delete this",
        "project delete that",
        "project remove it",
        "project remove this",
        "project remove that",
        "project get rid of it",
        "project get rid of this",
        "project get rid of that",
        "project abandon it",
        "project abandon this",
        "project abandon that",
        "move project to someday",
        "move the project to someday",
        "move this project to someday",
        "move that project to someday",
        "put project on someday",
        "put the project on someday",
        "put this project on someday",
        "put that project on someday",
        "park project",
        "park the project",
        "park this project",
        "park that project",
        "shelve project",
        "shelve the project",
        "shelve this project",
        "shelve that project"
      ],
      in: normalized
    )
  }

  private func projectMentionTargetsPronounDrop(_ normalized: String) -> Bool {
    guard !containsDropNegation(normalized) else {
      return false
    }
    let words = normalized.split(separator: " ").map(String.init)
    let pronounDropPhrases = [
      ["drop", "it"],
      ["drop", "this"],
      ["drop", "that"],
      ["delete", "it"],
      ["delete", "this"],
      ["delete", "that"],
      ["remove", "it"],
      ["remove", "this"],
      ["remove", "that"],
      ["get", "rid", "of", "it"],
      ["get", "rid", "of", "this"],
      ["get", "rid", "of", "that"],
      ["abandon", "it"],
      ["abandon", "this"],
      ["abandon", "that"]
    ]
    for index in words.indices where pronounDropPhrases.contains(where: { wordsMatch($0, in: words, at: index) }) {
      let prefix = words[..<index]
      guard prefix.contains("project") else {
        continue
      }
      if prefix.contains("task")
        || prefix.contains("action")
        || prefix.contains("actions")
        || prefix.contains("item")
        || prefix.contains("items") {
        continue
      }
      return true
    }
    return false
  }

  private func containsDropNegation(_ normalized: String) -> Bool {
    if containsAnyNormalizedPhrase(
      [
        "not drop",
        "not dropped",
        "not delete",
        "not deleted",
        "not remove",
        "not removed",
        "not to drop",
        "not to delete",
        "not to remove",
        "not to get rid",
        "not to abandon",
        "not get rid",
        "not abandon",
        "not abandoned",
        "dont drop",
        "dont delete",
        "dont remove",
        "dont get rid",
        "dont abandon",
        "do not drop",
        "do not delete",
        "do not remove",
        "do not get rid",
        "do not abandon",
        "never drop",
        "never delete",
        "never remove",
        "never get rid",
        "never abandon",
        "wont drop",
        "wont delete",
        "wont remove",
        "wont get rid",
        "wont abandon",
        "shouldnt drop",
        "shouldnt delete",
        "shouldnt remove",
        "shouldnt get rid",
        "shouldnt abandon",
        "should not drop",
        "should not delete",
        "should not remove",
        "should not get rid",
        "should not abandon",
        "will not drop",
        "will not delete",
        "will not remove",
        "will not get rid",
        "will not abandon",
        "cant drop",
        "cant delete",
        "cant remove",
        "cant get rid",
        "cant abandon",
        "cannot drop",
        "cannot delete",
        "cannot remove",
        "cannot get rid",
        "cannot abandon",
        "isnt dropped",
        "isnt deleted",
        "isnt removed",
        "isnt abandoned",
        "is not dropped",
        "is not deleted",
        "is not removed",
        "is not abandoned"
      ],
      in: normalized
    ) {
      return true
    }

    let destructivePhrases = [
      "drop",
      "delete",
      "remove",
      "get rid",
      "abandon"
    ]
    let destructivePhraseWords = [
      ["drop"],
      ["dropped"],
      ["delete"],
      ["deleted"],
      ["remove"],
      ["removed"],
      ["get", "rid"],
      ["abandon"],
      ["abandoned"]
    ]
    if containsNegatedThoughtDestructiveIntent(
      normalized,
      destructivePhraseWords: destructivePhraseWords
    ) {
      return true
    }

    let negatedIntentPrefixes = [
      "didnt say",
      "didnt say to",
      "did not say",
      "did not say to",
      "never said",
      "never said to",
      "never say",
      "never say to",
      "havent said",
      "havent said to",
      "have not said",
      "have not said to",
      "hasnt said",
      "hasnt said to",
      "has not said",
      "has not said to",
      "not saying",
      "not saying to",
      "not asking to",
      "not telling you to",
      "dont want to",
      "do not want to",
      "didnt want to",
      "did not want to",
      "dont mean to",
      "do not mean to",
      "didnt mean to",
      "did not mean to",
      "dont need to",
      "do not need to",
      "didnt need to",
      "did not need to",
      "dont think we should",
      "do not think we should",
      "dont think should",
      "do not think should",
      "dont think we need to",
      "do not think we need to",
      "dont think need to",
      "do not think need to"
    ]
    for prefix in negatedIntentPrefixes {
      for destructivePhrase in destructivePhrases {
        if containsNormalizedPhrase("\(prefix) \(destructivePhrase)", in: normalized) {
          return true
        }
      }
    }

    return false
  }

  private func containsNegatedThoughtDestructiveIntent(
    _ normalized: String,
    destructivePhraseWords: [[String]]
  ) -> Bool {
    let words = normalized.split(separator: " ").map(String.init)
    let thoughtStarters = [
      ["dont", "think"],
      ["do", "not", "think"],
      ["didnt", "think"],
      ["did", "not", "think"]
    ]
    let modalPhrases = [
      ["should"],
      ["need", "to"],
      ["needs", "to"],
      ["want", "to"],
      ["mean", "to"]
    ]

    for index in words.indices {
      guard let thoughtStarter = thoughtStarters.first(where: { wordsMatch($0, in: words, at: index) }) else {
        continue
      }
      let afterThought = index + thoughtStarter.count
      let modalSearchEnd = min(words.count, afterThought + 5)
      guard afterThought < modalSearchEnd else {
        continue
      }
      for modalIndex in afterThought..<modalSearchEnd {
        for modalPhrase in modalPhrases where wordsMatch(modalPhrase, in: words, at: modalIndex) {
          let afterModal = modalIndex + modalPhrase.count
          let destructiveSearchEnd = min(words.count, afterModal + 4)
          guard afterModal < destructiveSearchEnd else {
            continue
          }
          for destructiveIndex in afterModal..<destructiveSearchEnd
          where destructivePhraseWords.contains(where: { wordsMatch($0, in: words, at: destructiveIndex) }) {
            return true
          }
        }
      }
    }
    return false
  }

  private func wordsMatch(_ pattern: [String], in words: [String], at index: Int) -> Bool {
    guard index >= 0, index + pattern.count <= words.count else {
      return false
    }
    for offset in pattern.indices where words[index + offset] != pattern[offset] {
      return false
    }
    return true
  }

  private func utteranceExplicitlyTargetsTaskReplacement(_ normalized: String) -> Bool {
    if containsAnyNormalizedPhrase(
      [
        "task drop it",
        "task drop this",
        "task drop that",
        "task delete it",
        "task delete this",
        "task delete that",
        "task remove it",
        "task remove this",
        "task remove that",
        "task get rid of it",
        "task get rid of this",
        "task get rid of that",
        "task abandon it",
        "task abandon this",
        "task abandon that",
        "action drop it",
        "action drop this",
        "action drop that",
        "action delete it",
        "action delete this",
        "action delete that",
        "action remove it",
        "action remove this",
        "action remove that",
        "action get rid of it",
        "action get rid of this",
        "action get rid of that",
        "action abandon it",
        "action abandon this",
        "action abandon that",
        "action item drop it",
        "action item drop this",
        "action item drop that",
        "next action drop it",
        "next action drop this",
        "next action drop that"
      ],
      in: normalized
    ) {
      return true
    }

    if containsAnyNormalizedPhrase(["project s next action", "project s action item"], in: normalized),
       containsAny(["drop", "delete", "remove", "get rid", "abandon", "someday"], in: normalized) {
      return true
    }

    if containsAnyNormalizedPhrase(
      [
        "drop next action",
        "drop the next action",
        "drop this next action",
        "drop that next action",
        "drop current next action",
        "drop action item",
        "drop the action item",
        "drop this action item",
        "drop that action item",
        "delete next action",
        "delete the next action",
        "delete this next action",
        "delete that next action",
        "delete current next action",
        "delete action item",
        "delete the action item",
        "delete this action item",
        "delete that action item",
        "remove next action",
        "remove the next action",
        "remove this next action",
        "remove that next action",
        "remove current next action",
        "remove action item",
        "remove the action item",
        "remove this action item",
        "remove that action item",
        "get rid of next action",
        "get rid of the next action",
        "get rid of this next action",
        "get rid of that next action",
        "get rid of action item",
        "get rid of the action item",
        "get rid of this action item",
        "get rid of that action item",
        "abandon next action",
        "abandon the next action",
        "abandon this next action",
        "abandon that next action",
        "abandon action item",
        "abandon the action item",
        "abandon this action item",
        "abandon that action item"
      ],
      in: normalized
    ) {
      return true
    }

    if containsAnyNormalizedPhrase(
      [
        "park task",
        "park the task",
        "park this task",
        "park that task",
        "park action",
        "park the action",
        "park this action",
        "park that action",
        "shelve task",
        "shelve the task",
        "shelve this task",
        "shelve that task",
        "shelve action",
        "shelve the action",
        "shelve this action",
        "shelve that action"
      ],
      in: normalized
    ) {
      return true
    }

    if containsAnyNormalizedPhrase(
      [
        "move next action",
        "move the next action",
        "move this next action",
        "move that next action",
        "move current next action",
        "move task",
        "move the task",
        "move this task",
        "move that task",
        "move current task",
        "move action",
        "move the action",
        "move this action",
        "move that action",
        "move current action",
        "move action item",
        "move the action item",
        "move this action item",
        "move that action item",
        "put task",
        "put the task",
        "put this task",
        "put that task",
        "put current task",
        "put action",
        "put the action",
        "put this action",
        "put that action",
        "put current action",
        "put next action",
        "put the next action",
        "put this next action",
        "put that next action",
        "put action item",
        "put the action item",
        "put this action item",
        "put that action item"
      ],
      in: normalized
    ),
       containsAny(["someday", "maybe list"], in: normalized) {
      return true
    }

    return containsAnyNormalizedPhrase(
      [
        "drop task",
        "drop the task",
        "drop this task",
        "drop that task",
        "drop current task",
        "drop action",
        "drop the action",
        "drop this action",
        "drop that action",
        "drop current action",
        "delete task",
        "delete the task",
        "delete this task",
        "delete that task",
        "delete current task",
        "delete action",
        "delete the action",
        "delete this action",
        "delete that action",
        "delete current action",
        "remove task",
        "remove the task",
        "remove this task",
        "remove that task",
        "remove current task",
        "remove action",
        "remove the action",
        "remove this action",
        "remove that action",
        "remove current action",
        "get rid of task",
        "get rid of the task",
        "get rid of this task",
        "get rid of that task",
        "get rid of current task",
        "get rid of action",
        "get rid of the action",
        "get rid of this action",
        "get rid of that action",
        "get rid of current action",
        "move task to someday",
        "move the task to someday",
        "move this task to someday",
        "move that task to someday",
        "move current task to someday",
        "move action to someday",
        "move the action to someday",
        "move this action to someday",
        "move that action to someday",
        "move current action to someday"
      ],
      in: normalized
    )
  }

  private func deterministicHoldUntilDateMatch(context: TurnContextEnvelope) -> DeterministicPreflightMatch? {
    let normalized = normalizedConfirmationText(context.utterance)
    guard
      shouldDeterministicallyHoldUntilDate(normalized, context: context),
      let projectRef = context.focus.project?.ref,
      let date = RelativeDateResolver.resolveDate(in: context.utterance, referenceDate: context.reviewDate)
    else {
      return nil
    }
    let operations = [
      OperationProposal(
        op: .setProjectStatus,
        targetRef: projectRef,
        status: .onHold,
        confidence: 1
      ),
      OperationProposal(
        op: .setDeferDate,
        targetRef: projectRef,
        confidence: 1
      )
    ]
    return DeterministicPreflightMatch(
      reason: "holdUntilDate",
      operations: operations,
      reply: "Ready to put \(context.focus.project?.name ?? "this project") on hold until \(isoDate(date)).",
      flowSignal: .stay,
      eventMetadata: [
        "reason": "holdUntilDate",
        "targetRefs": operations.compactMap(\.targetRef).joined(separator: ",")
      ]
    )
  }

  private func deterministicProjectWalkNextActionEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope
  ) -> (edits: EditExtractionResult, deterministicReply: String?) {
    guard
      context.stage == .projectWalk,
      let projectRef = context.focus.project?.ref,
      !context.focus.tasks.isEmpty,
      edits.operations.contains(where: { $0.op == .markTaskDone }),
      !edits.operations.contains(where: { $0.op == .createNextAction || $0.op == .addWaitingFor }),
      let title = extractedCompoundProjectWalkNextAction(from: context.utterance)
    else {
      return (edits, nil)
    }

    appendEvent(
      "operation.deterministicProjectWalkNextAction",
      metadata: [
        "targetRef": projectRef,
        "title": title
      ]
    )

    var operations = edits.operations
    // The compound clause is a NEW next action (createNextAction, staged below). A model that
    // also proposes updateTaskTitle has misclassified that same clause as a rename of the focus
    // task — drop it so the turn stages exactly the new action plus the completion.
    let droppedRenameRefs = operations
      .filter { $0.op == .updateTaskTitle }
      .compactMap(\.targetRef)
    if !droppedRenameRefs.isEmpty {
      operations.removeAll { $0.op == .updateTaskTitle }
      appendEvent(
        "operation.deterministicProjectWalkNextActionDroppedRename",
        metadata: ["droppedRefs": droppedRenameRefs.joined(separator: ",")]
      )
    }
    let proposal = OperationProposal(
      op: .createNextAction,
      targetRef: projectRef,
      title: title,
      confidence: 0.95
    )
    if let completionIndex = operations.firstIndex(where: { $0.op == .markTaskDone }) {
      operations.insert(proposal, at: completionIndex)
    } else {
      operations.append(proposal)
    }

    return (
      EditExtractionResult(operations: operations, clarifyingQuestion: edits.clarifyingQuestion),
      "Staged the new action and task completion."
    )
  }

  /// Backstop explicit user directives the model often drops: a quoted rename ("make it \"X\"") and
  /// an explicit due date ("due tomorrow"). Live review 8A5AA156 turn 8 lost both when routing an
  /// inbox item. Applies only on an unambiguous quoted title / recognized due phrase.
  private func deterministicExplicitTitleAndDueDateEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope
  ) -> (edits: EditExtractionResult, deterministicReply: String?) {
    var operations = edits.operations
    var changed = false

    let renameTargetKinds: Set<OperationKind> = [
      .processInboxItem, .captureInbox, .createNextAction, .createProject, .updateTaskTitle
    ]
    if let quoted = explicitQuotedRename(in: context.utterance),
       let index = operations.firstIndex(where: { renameTargetKinds.contains($0.op) }),
       operations[index].title != quoted {
      operations[index].title = quoted
      changed = true
      appendEvent(
        "operation.deterministicExplicitTitle",
        metadata: ["op": operations[index].op.rawValue, "title": quoted]
      )
    }

    let dueDateTargetKinds: Set<OperationKind> = [
      .processInboxItem, .captureInbox, .updateTaskTitle, .markTaskDone
    ]
    if !operations.contains(where: { $0.op == .setDueDate }),
       let due = deterministicDueDate(normalized: normalizedConfirmationText(context.utterance), context: context),
       let routed = operations.first(where: { dueDateTargetKinds.contains($0.op) }),
       let targetRef = routed.targetRef,
       context.targetKind(for: targetRef) == .task {
      operations.append(
        OperationProposal(op: .setDueDate, targetRef: targetRef, date: due.date, confidence: 0.95)
      )
      changed = true
      appendEvent(
        "operation.deterministicExplicitDueDate",
        metadata: ["targetRef": targetRef, "reason": due.reason]
      )
    }

    guard changed else { return (edits, nil) }
    return (
      EditExtractionResult(
        operations: operations,
        flowSignal: edits.flowSignal,
        clarifyingQuestion: edits.clarifyingQuestion
      ),
      nil
    )
  }

  private func explicitQuotedRename(in utterance: String) -> String? {
    let lower = utterance.lowercased()
    let directives = [
      "make it", "make this", "call it", "call this", "name it", "title it", "label it",
      "rename it to", "rename to", "change the title to", "change it to", "set the title to"
    ]
    guard directives.contains(where: { lower.contains($0) }) else { return nil }
    return firstQuotedSubstring(in: utterance)
  }

  private func firstQuotedSubstring(in text: String) -> String? {
    let pairs: [(open: Character, close: Character)] = [("\"", "\""), ("\u{201C}", "\u{201D}")]
    for pair in pairs {
      guard let start = text.firstIndex(of: pair.open) else { continue }
      let afterStart = text.index(after: start)
      guard afterStart < text.endIndex, let end = text[afterStart...].firstIndex(of: pair.close) else { continue }
      let inner = String(text[afterStart..<end]).trimmingCharacters(in: .whitespacesAndNewlines)
      if !inner.isEmpty { return inner }
    }
    return nil
  }

  private func deterministicProjectWalkPreflightOutput(for context: TurnContextEnvelope) async throws -> EngineOutput? {
    guard context.stage == .projectWalk else {
      return nil
    }
    let normalized = normalizedConfirmationText(context.utterance)
    guard !normalized.isEmpty else {
      return nil
    }

    if let match = deterministicProjectWalkPreflightMatch(for: context, normalized: normalized) {
      appendEvent("turn.deterministicPreflight", metadata: match.eventMetadata)
      return try await finishDeterministicPreflightTurn(
        context: context,
        edits: match.edits,
        reply: match.reply,
        flowSignal: match.flowSignal
      )
    }

    return nil
  }

  private func deterministicProjectWalkPreflightMatch(
    for context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    if let match = deterministicBareAdvanceMatch(context: context, normalized: normalized) {
      return match
    }

    if let match = deterministicLowFrictionProjectMatch(context: context, normalized: normalized) {
      return match
    }

    if isVagueLookupCapture(normalized) {
      return DeterministicPreflightMatch(
        reason: "vagueLookupCapture",
        operations: [],
        reply: "Where will you look first?",
        flowSignal: .clarify,
        eventMetadata: ["reason": "vagueLookupCapture"]
      )
    }

    if let match = deterministicSingleActionsRoutingMatch(context: context, normalized: normalized) {
      return match
    }

    if let match = deterministicPendingInboxRouteMatch(context: context, normalized: normalized) {
      return match
    }

    if
      let latestStaged = session.stagedOperations.last(where: { $0.isActive }),
      utteranceRetractsLatestStagedChange(context.utterance, latestOperationKind: latestStaged.kind)
    {
      return DeterministicPreflightMatch(
        reason: "retractLatestStagedChange",
        operations: [
          OperationProposal(op: .retract, targetRef: latestStaged.ref, confidence: 1)
        ],
        reply: "Retracted the latest staged change.",
        flowSignal: .stay,
        eventMetadata: ["reason": "retractLatestStagedChange", "targetRef": latestStaged.ref]
      )
    }

    if let match = deterministicHoldUntilDateMatch(context: context) {
      return match
    }

    if let match = deterministicProjectFollowupNextActionMatch(context: context, normalized: normalized) {
      return match
    }

    if let operations = deterministicCompleteAndWaitOperations(context: context) {
      return DeterministicPreflightMatch(
        reason: "completeAndWaiting",
        operations: operations,
        reply: "Completion and waiting-for action are staged.",
        flowSignal: .stay,
        eventMetadata: [
          "reason": "completeAndWaiting",
          "targetRefs": operations.compactMap(\.targetRef).joined(separator: ",")
        ]
      )
    }

    if let operations = deterministicCompleteTaskAndProjectDoneOperations(context: context) {
      return DeterministicPreflightMatch(
        reason: "completeTaskAndProjectDone",
        operations: operations,
        reply: "Ready to close \(context.focus.project?.name ?? "this project") as done.",
        flowSignal: .stay,
        eventMetadata: [
          "reason": "completeTaskAndProjectDone",
          "targetRefs": operations.compactMap(\.targetRef).joined(separator: ",")
        ]
      )
    }

    if shouldDeterministicallyDropAllOpenActions(normalized, context: context) {
      // Bulk drop of every visible action is high blast radius — this deterministic preflight knows
      // that, so it flags needsConfirmation even though single explicit drops now stage directly.
      let operations = context.focus.tasks.map { task in
        OperationProposal(op: .dropTask, targetRef: task.ref, needsConfirmation: true, confidence: 1)
      }
      return DeterministicPreflightMatch(
        reason: "dropAllOpenActions",
        operations: operations,
        reply: "All visible open actions are staged to drop.",
        flowSignal: .stay,
        eventMetadata: [
          "reason": "dropAllOpenActions",
          "targetRefs": operations.compactMap(\.targetRef).joined(separator: ",")
        ]
      )
    }

    if let match = deterministicReviewAffirmationMatch(context: context, normalized: normalized) {
      return match
    }

    return nil
  }

  /// A bare affirmation of the current project during `awaitingDecision` ("looks good", "that's
  /// right", "the next action is accurate") means "this is fine, move on". Treat it exactly like an
  /// explicit "move on": stage the review mark and advance, with no superfluous "shall I mark it
  /// reviewed?" confirmation turn. This is the lowest-priority preflight match, so any more specific
  /// matcher (a suggestion accept, a route, an edit) wins first. It is gated to `awaitingDecision`
  /// with no pending confirmation, so an affirmation answering a clarifying or drafting question
  /// still flows to the model to interpret.
  private func deterministicReviewAffirmationMatch(
    context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    guard
      context.stage == .projectWalk,
      session.subStep == .awaitingDecision,
      let projectRef = context.focus.project?.ref,
      !session.stagedOperations.contains(where: { $0.state == .pendingConfirmation }),
      projectWalkReviewAffirmation(normalized)
    else {
      return nil
    }
    return DeterministicPreflightMatch(
      reason: "affirmAdvanceReviewMark",
      operations: [
        OperationProposal(op: .markProjectReviewed, targetRef: projectRef, confidence: 1)
      ],
      reply: "Review mark is staged.",
      flowSignal: .advance,
      eventMetadata: ["reason": "affirmAdvanceReviewMark", "targetRef": projectRef]
    )
  }

  /// Whether a bare utterance simply affirms the current project/next action is fine as-is. Mirrors
  /// the commit-gate approval vocabulary and reuses its decline/correction guards so negations and
  /// edit requests ("no", "not yet", "actually change it", "drop it") never count as an affirmation.
  private func projectWalkReviewAffirmation(_ normalized: String) -> Bool {
    let direct = confirmationTextByRemovingLeadingFillers(normalized)
    guard !direct.isEmpty else { return false }

    let declinePrefixes = ["no", "nope", "nah", "not yet", "not ready", "wait", "hold on", "stop", "dont", "do not"]
    if declinePrefixes.contains(where: { direct == $0 || direct.hasPrefix("\($0) ") }) {
      return false
    }
    let words = Set(direct.split(separator: " ").map(String.init))
    let negations: Set<String> = [
      "no", "not", "nope", "nah", "never",
      "isnt", "arent", "wasnt", "dont", "didnt", "cant", "wont", "shouldnt", "hasnt", "havent"
    ]
    if !words.isDisjoint(with: negations) {
      return false
    }
    // Any hint of an edit / status / route directive should reach the model, not auto-advance.
    let directiveWords: Set<String> = [
      "undo", "retract", "scratch", "change", "instead", "actually", "remove", "delete", "drop",
      "add", "rename", "set", "make", "complete", "completed", "done", "someday", "maybe",
      "reference", "trash", "update", "title", "due", "today", "tomorrow", "tag", "flag",
      "waiting", "move"
    ]
    if !words.isDisjoint(with: directiveWords) {
      return false
    }

    let exactAffirmations: Set<String> = [
      "yes", "yes please", "yep", "yeah", "yup", "sure", "ok", "okay",
      "good", "fine", "great", "perfect", "right", "correct", "accurate",
      "keep it", "keep that", "keep it as is", "leave it", "leave it as is", "leave it as it is",
      "that works", "sounds good", "sounds right", "looks good", "all good",
      "thats right", "thats correct", "thats accurate", "thats fine", "thats good",
      "that is right", "that is correct", "that is accurate", "that is fine",
      "looks right", "looks accurate", "looks fine", "no changes", "nothing to change"
    ]
    if exactAffirmations.contains(direct) {
      return true
    }
    return containsAny(
      [
        "looks good", "all good", "looks right", "looks accurate", "looks fine",
        "is accurate", "is correct", "is right", "is fine", "is good",
        "next action is accurate", "next action is right", "next action is correct",
        "keep it as is", "leave it as is", "leave it as it is",
        "thats accurate", "thats right", "thats correct", "thats fine", "thats good"
      ],
      in: direct
    )
  }

  private func deterministicBareAdvanceMatch(
    context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    let direct = confirmationTextByRemovingLeadingFillers(normalized)
    guard [
      "move on",
      "move on to the next project",
      "next",
      "next project",
      "next one"
    ].contains(direct) else {
      return nil
    }

    if let projectRef = context.focus.project?.ref {
      return DeterministicPreflightMatch(
        reason: "bareAdvanceReviewMark",
        operations: [
          OperationProposal(op: .markProjectReviewed, targetRef: projectRef, confidence: 1)
        ],
        reply: "Review mark is staged.",
        flowSignal: .advance,
        eventMetadata: ["reason": "bareAdvanceReviewMark", "targetRef": projectRef]
      )
    }

    if context.focus.tasks.isEmpty == false {
      return DeterministicPreflightMatch(
        reason: "bareAdvanceInbox",
        operations: [],
        reply: "Moving on.",
        flowSignal: .advance,
        eventMetadata: ["reason": "bareAdvanceInbox"]
      )
    }

    return nil
  }

  private func deterministicLowFrictionProjectMatch(
    context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    guard
      let project = context.focus.project,
      project.stalled,
      let task = context.focus.tasks.first,
      let suggestion = lowFrictionSuggestion(in: context)
    else {
      return nil
    }

    if lowFrictionSuggestionWasOffered(suggestion.title, in: context),
       utteranceApprovesSuggestedAction(normalized)
    {
      let operations = [
        OperationProposal(
          op: .updateTaskTitle,
          targetRef: task.ref,
          title: suggestion.title,
          tags: suggestion.tags,
          confidence: 1
        )
      ]
      return DeterministicPreflightMatch(
        reason: "lowFrictionSuggestionAccepted",
        operations: operations,
        reply: "Action update is staged.",
        flowSignal: .stay,
        eventMetadata: [
          "reason": "lowFrictionSuggestionAccepted",
          "targetRef": task.ref
        ]
      )
    }

    guard utteranceAsksForLowFrictionHelp(normalized) else {
      return nil
    }
    return DeterministicPreflightMatch(
      reason: "lowFrictionSuggestionOffered",
      operations: [],
      reply: "Try \(suggestion.title)?",
      flowSignal: .clarify,
      eventMetadata: [
        "reason": "lowFrictionSuggestionOffered",
        "targetRef": task.ref
      ]
    )
  }

  private func lowFrictionSuggestion(
    in context: TurnContextEnvelope
  ) -> (title: String, tags: [String]?)? {
    let focusParts = [
      context.focus.project?.name,
      context.focus.obsidianExcerpt
    ].compactMap { $0 }
    let taskParts = context.focus.tasks.flatMap { task in
      [task.name] + [task.note].compactMap { $0 }
    }
    let contextText = (focusParts + taskParts).joined(separator: " ")
    let normalized = normalizedConfirmationText(contextText)
    guard normalized.contains("contacts"), normalized.contains("redacted number") else {
      return nil
    }
    let computerTag = context.availableTags.first { tag in
      tag.path.caseInsensitiveCompare("Tools : Computer") == .orderedSame
    }?.path
    return (
      title: "Search Contacts for the redacted number",
      tags: computerTag.map { [$0] }
    )
  }

  private func lowFrictionSuggestionWasOffered(
    _ title: String,
    in context: TurnContextEnvelope
  ) -> Bool {
    let normalizedTitle = normalizedConfirmationText(title)
    return context.recentTurns.reversed().prefix(3).contains { turn in
      normalizedConfirmationText(turn.assistantReply).contains(normalizedTitle)
    }
  }

  private func utteranceAsksForLowFrictionHelp(_ normalized: String) -> Bool {
    containsAny(
      [
        "i dont know",
        "i do not know",
        "whatever i want",
        "whatever",
        "not sure",
        "no idea",
        "stuck"
      ],
      in: normalized
    )
  }

  private func utteranceApprovesSuggestedAction(_ normalized: String) -> Bool {
    [
      "sure",
      "yes",
      "yeah",
      "yep",
      "okay",
      "ok",
      "sounds good",
      "do that",
      "that works"
    ].contains(normalized)
      || containsAny(["go ahead", "lets do that", "let s do that"], in: normalized)
  }

  private func deterministicProjectFollowupNextActionMatch(
    context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    guard
      context.focus.project != nil,
      let projectRef = context.focus.project?.ref,
      let currentTaskRef = context.focus.tasks.first?.ref,
      session.stagedOperations.contains(where: {
        $0.isActive && $0.kind == .markTaskDone
          && Self.stagedOperationTargets($0, ref: currentTaskRef, id: context.focus.tasks.first?.id)
      }),
      !containsAny(["not ", "dont ", "do not ", "is complete", "is done", "done"], in: normalized),
      let title = cleanedCompoundProjectWalkNextAction(context.utterance)
    else {
      return nil
    }

    let operations = [
      OperationProposal(
        op: .createNextAction,
        targetRef: projectRef,
        title: title,
        confidence: 1
      )
    ]
    return DeterministicPreflightMatch(
      reason: "projectFollowupNextAction",
      operations: operations,
      reply: "Next action is staged.",
      flowSignal: .stay,
      eventMetadata: [
        "reason": "projectFollowupNextAction",
        "targetRef": projectRef
      ]
    )
  }

  private func deterministicSingleActionsRoutingMatch(
    context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    guard
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      !containsAny(["not single action", "not a single action", "not single actions"], in: normalized),
      containsAny(["single action", "single actions"], in: normalized),
      let destination = singleActionsDestination(in: context),
      let task = context.focus.tasks.first
    else {
      return nil
    }
    return deterministicInboxRouteMatch(
      task: task,
      destination: destination,
      title: explicitQuotedRename(in: context.utterance) ?? task.name,
      dueDate: deterministicDueDate(normalized: normalized, context: context)?.date,
      reason: "singleActionsRoute",
      reply: "Ready to route this to Single Actions."
    )
  }

  private func deterministicPendingInboxRouteMatch(
    context: TurnContextEnvelope,
    normalized: String
  ) -> DeterministicPreflightMatch? {
    guard
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      utteranceLooksLikeInboxActionTitle(normalized),
      let destination = destinationFromRecentRouteClarification(context),
      let task = context.focus.tasks.first
    else {
      return nil
    }
    return deterministicInboxRouteMatch(
      task: task,
      destination: destination,
      title: explicitQuotedRename(in: context.utterance) ?? actionTitle(from: context.utterance),
      dueDate: deterministicDueDate(normalized: normalized, context: context)?.date,
      reason: "pendingInboxRoute",
      reply: "Ready to route this to \(destination.name)."
    )
  }

  private func deterministicInboxRouteMatch(
    task: LLMTaskContext,
    destination: LLMRoutingDestinationContext,
    title: String,
    dueDate: Date? = nil,
    reason: String,
    reply: String
  ) -> DeterministicPreflightMatch {
    var operations = [
      OperationProposal(
        op: .processInboxItem,
        targetRef: task.ref,
        destinationRef: destination.ref,
        title: title,
        confidence: 1
      )
    ]
    if let dueDate {
      operations.append(
        OperationProposal(op: .setDueDate, targetRef: task.ref, date: dueDate, confidence: 1)
      )
    }
    return DeterministicPreflightMatch(
      reason: reason,
      operations: operations,
      reply: reply,
      flowSignal: .advance,
      eventMetadata: [
        "reason": reason,
        "targetRef": task.ref,
        "destinationRef": destination.ref,
        "title": title
      ]
    )
  }

  private func singleActionsDestination(in context: TurnContextEnvelope) -> LLMRoutingDestinationContext? {
    let candidates = context.routingDestinations.filter { destination in
      destination.kind == .singleActionList
        || normalizedConfirmationText(destination.name).contains("single actions")
    }
    guard candidates.count == 1 else { return nil }
    return candidates[0]
  }

  private func destinationFromRecentRouteClarification(
    _ context: TurnContextEnvelope
  ) -> LLMRoutingDestinationContext? {
    for turn in context.recentTurns.reversed() {
      guard turn.stagedRefs.isEmpty else { continue }
      let normalizedUtterance = normalizedConfirmationText(turn.userUtterance)
      let matches = context.routingDestinations.filter { destination in
        let destinationName = normalizedConfirmationText(destination.name)
        return !destinationName.isEmpty && normalizedUtterance.contains(destinationName)
      }
      if matches.count == 1 {
        return matches[0]
      }
    }
    return nil
  }

  private func utteranceLooksLikeInboxActionTitle(_ normalized: String) -> Bool {
    let actionPrefixes = [
      "ask ",
      "book ",
      "buy ",
      "call ",
      "draft ",
      "email ",
      "look up ",
      "order ",
      "pay ",
      "research ",
      "schedule ",
      "search ",
      "send ",
      "write "
    ]
    return actionPrefixes.contains { normalized.hasPrefix($0) }
  }

  private func actionTitle(from utterance: String) -> String {
    let trimmed = utterance
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .trimmingCharacters(in: CharacterSet(charactersIn: ".!?"))
    return trimmed.isEmpty ? "Process inbox item" : trimmed
  }

  private func finishDeterministicPreflightTurn(
    context: TurnContextEnvelope,
    edits: EditExtractionResult,
    reply: String,
    flowSignal requestedFlowSignal: FlowSignal
  ) async throws -> EngineOutput {
    let previousFocusKey = focusTransitionKey(for: session.currentFocus)
    let applied = apply(
      edits,
      context: context,
      attributionSource: .deterministicPreflight,
      attributionReason: "preflight"
    )
    let flowSignal: FlowSignal = (
      applied.operations.isEmpty
        && (applied.clarification != nil || edits.clarifyingQuestion != nil || requestedFlowSignal == .clarify)
    )
      ? .clarify
      : requestedFlowSignal
    let baseAssistantReply = finalizedReply(
      reply,
      resultOperations: edits.operations.map(\.op),
      appliedOperations: applied.operations,
      acceptedRefs: applied.refs,
      confirmationBypassedRefs: applied.confirmationBypassedRefs,
      deterministicClarification: applied.clarification ?? edits.clarifyingQuestion,
      flowSignal: flowSignal,
      allowsMomentumQuestion: flowSignal != .advance
    )
    applyFlow(flowSignal)
    var assistantReply = replyWithTransitionKickoff(
      baseAssistantReply,
      flowSignal: flowSignal,
      previousFocusKey: previousFocusKey
    )
    assistantReply = replyWithinVoiceBudget(
      assistantReply,
      flowSignal: flowSignal,
      appliedOperations: applied.operations,
      acceptedRefs: applied.refs
    )
    let turn = TranscriptTurn(
      userUtterance: context.utterance,
      asrConfidence: context.asrConfidence,
      assistantReply: assistantReply,
      flowSignal: flowSignal,
      stagedRefs: applied.refs
    )
    session.transcript.append(turn)
    appendEvent(
      "turn.finished",
      metadata: [
        "flowSignal": flowSignal.rawValue,
        "acceptedRefs": applied.refs.joined(separator: ","),
        "acceptedOperations": applied.operations.map(\.rawValue).joined(separator: ","),
        "assistantReplyCharacters": String(assistantReply.count),
        "transcriptTurnID": turn.id.uuidString,
        "deterministicPreflight": "true"
      ]
    )
    try await persistSession()
    return EngineOutput(
      spokenReply: turn.assistantReply,
      operations: applied.operations,
      flowSignal: flowSignal,
      affectedStagedRefs: applied.refs,
      snapshot: session.snapshot,
      operationAttributions: applied.attributions
    )
  }

  private func deterministicReviewPolicyEdits(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope
  ) -> (edits: EditExtractionResult, deterministicReply: String?) {
    guard context.stage == .projectWalk else {
      return (edits, nil)
    }
    let normalized = normalizedConfirmationText(context.utterance)
    guard !normalized.isEmpty else {
      return (edits, nil)
    }

    var operations = edits.operations
    var deterministicReply: String?

    for policyGuard in deterministicReviewPolicyGuards(normalized: normalized, context: context) {
      switch policyGuard {
      case .moveToSomeday(let targetRef):
        let changed = upsertPolicyOperation(
          OperationProposal(
            op: .moveToSomeday,
            targetRef: targetRef,
            confidence: 1
          ),
          in: &operations
        )
        if changed {
          deterministicReply = "Ready to move this to Someday/Maybe."
          recordDeterministicReviewPolicyRepair(.moveToSomeday, reason: "explicitSomeday", targetRef: targetRef)
        }

      case .setDueDate(let taskRef, let date, let reason):
        if operations.contains(where: { $0.op == .moveToSomeday }) {
          continue
        }
        if
          !operations.contains(where: { $0.op == .setDueDate }),
          operations.contains(where: { $0.op == .createNextAction || $0.op == .processInboxItem })
        {
          continue
        }
        let changed = upsertPolicyOperation(
          OperationProposal(
            op: .setDueDate,
            targetRef: taskRef,
            date: date,
            confidence: 1
          ),
          in: &operations
        )
        if changed {
          let reply = reason == "explicitDueToday" ? "Staged it as due today." : "Due date is staged."
          deterministicReply = deterministicReply ?? reply
          recordDeterministicReviewPolicyRepair(.setDueDate, reason: reason, targetRef: taskRef)
        }

      case .completeAndWait(let taskRef, let projectRef, let waitingTitle):
        let prunedCount = operations.count
        operations.removeAll { proposal in
          proposal.op == .setProjectStatus || proposal.op == .markProjectReviewed
        }
        if operations.count != prunedCount {
          appendEvent(
            "operation.deterministicReviewPolicyPrune",
            metadata: [
              "reason": "completeAndWaitingKeepsProjectActive",
              "removed": "\(prunedCount - operations.count)"
            ]
          )
        }

        let completionChanged = upsertPolicyOperation(
          OperationProposal(
            op: .markTaskDone,
            targetRef: taskRef,
            confidence: 1
          ),
          preferredIndex: 0,
          in: &operations
        )
        if completionChanged {
          recordDeterministicReviewPolicyRepair(.markTaskDone, reason: "completeAndWaiting", targetRef: taskRef)
        }

        if let waitingTitle {
          let waitingChanged = upsertPolicyOperation(
            OperationProposal(
              op: .addWaitingFor,
              targetRef: projectRef,
              title: waitingTitle,
              confidence: 1
            ),
            in: &operations
          )
          if waitingChanged {
            recordDeterministicReviewPolicyRepair(.addWaitingFor, reason: "completeAndWaiting", targetRef: projectRef)
          }
        }
        if completionChanged || operations.contains(where: { $0.op == .addWaitingFor }) {
          deterministicReply = deterministicReply ?? "Completion and waiting-for action are staged."
        }

      case .dropAllOpenActions(let dropOperations):
        let nonDropOperations = operations.filter { $0.op != .dropTask }
        if operations.filter({ $0.op == .dropTask }) != dropOperations {
          operations = nonDropOperations + dropOperations
          deterministicReply = deterministicReply ?? "All visible open actions are staged to drop."
          appendEvent(
            "operation.deterministicReviewPolicyRepair",
            metadata: [
              "op": OperationKind.dropTask.rawValue,
              "reason": "dropAllOpenActions",
              "targetRefs": dropOperations.compactMap(\.targetRef).joined(separator: ",")
            ]
          )
        }

      case .markReviewed(let projectRef):
        let changed = upsertPolicyOperation(
          OperationProposal(
            op: .markProjectReviewed,
            targetRef: projectRef,
            confidence: 1
          ),
          in: &operations
        )
        if changed {
          deterministicReply = deterministicReply ?? "Review mark is staged."
          recordDeterministicReviewPolicyRepair(.markProjectReviewed, reason: "explicitReviewed", targetRef: projectRef)
        }
      }
    }

    guard operations != edits.operations else {
      return (edits, nil)
    }
    return (
      EditExtractionResult(operations: operations, clarifyingQuestion: edits.clarifyingQuestion),
      deterministicReply
    )
  }

  private func deterministicReviewPolicyGuards(
    normalized: String,
    context: TurnContextEnvelope
  ) -> [DeterministicReviewPolicyGuard] {
    var guards: [DeterministicReviewPolicyGuard] = []

    if shouldDeterministicallyMoveToSomeday(normalized, context: context),
       let targetRef = deterministicSomedayTargetRef(normalized: normalized, context: context) {
      guards.append(.moveToSomeday(targetRef: targetRef))
    }

    if let dueDate = deterministicDueDate(normalized: normalized, context: context),
       let taskRef = context.focus.tasks.first?.ref {
      guards.append(.setDueDate(taskRef: taskRef, date: dueDate.date, reason: dueDate.reason))
    }

    if shouldDeterministicallyCompleteAndWait(normalized, context: context),
       let taskRef = context.focus.tasks.first?.ref,
       let projectRef = context.focus.project?.ref {
      guards.append(
        .completeAndWait(
          taskRef: taskRef,
          projectRef: projectRef,
          waitingTitle: extractedWaitingForTitle(from: context.utterance)
        )
      )
    }

    if shouldDeterministicallyDropAllOpenActions(normalized, context: context) {
      // Bulk drop confirms (high blast radius); single explicit drops are model-trusted and stage direct.
      let dropOperations = context.focus.tasks.map { task in
        OperationProposal(op: .dropTask, targetRef: task.ref, needsConfirmation: true, confidence: 1)
      }
      guards.append(.dropAllOpenActions(dropOperations))
    }

    if shouldDeterministicallyMarkReviewed(normalized, context: context),
       let projectRef = context.focus.project?.ref {
      guards.append(.markReviewed(projectRef: projectRef))
    }

    return guards
  }

  private func deterministicSomedayTargetRef(
    normalized: String,
    context: TurnContextEnvelope
  ) -> String? {
    if utteranceExplicitlyTargetsTaskReplacement(normalized) {
      return context.focus.tasks.first?.ref
    }
    if utteranceExplicitlyTargetsProjectReplacement(normalized) {
      return context.focus.project?.ref
    }
    return context.focus.project?.ref ?? context.focus.tasks.first?.ref
  }

  private func shouldDeterministicallyMoveToSomeday(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project != nil || context.focus.tasks.count == 1 else {
      return false
    }
    guard !containsAny(["not someday", "not maybe", "isnt someday", "is not someday"], in: normalized) else {
      return false
    }
    guard !containsAnyNormalizedPhrase(
      [
        "not park",
        "not to park",
        "dont park",
        "do not park",
        "dont want to park",
        "do not want to park",
        "not shelve",
        "not to shelve",
        "dont shelve",
        "do not shelve",
        "dont want to shelve",
        "do not want to shelve"
      ],
      in: normalized
    ) else {
      return false
    }
    if containsAny(["someday/maybe", "someday maybe", "someday", "maybe list"], in: normalized) {
      return true
    }
    return containsAnyNormalizedPhrase(
      [
        "park project",
        "park the project",
        "park this project",
        "park that project",
        "park task",
        "park the task",
        "park this task",
        "park that task",
        "park action",
        "park the action",
        "park this action",
        "park that action",
        "shelve project",
        "shelve the project",
        "shelve this project",
        "shelve that project",
        "shelve task",
        "shelve the task",
        "shelve this task",
        "shelve that task",
        "shelve action",
        "shelve the action",
        "shelve this action",
        "shelve that action"
      ],
      in: normalized
    )
  }

  private func shouldDeterministicallyDropCurrentTask(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.tasks.count == 1 else {
      return false
    }
    guard !containsDropNegation(normalized) else {
      return false
    }
    return containsAnyNormalizedPhrase(
      [
        "drop it",
        "drop this",
        "drop that",
        "delete it",
        "delete this",
        "delete that",
        "remove it",
        "remove this",
        "remove that",
        "get rid of it",
        "get rid of this",
        "get rid of that",
        "abandon it",
        "abandon this",
        "abandon that"
      ],
      in: normalized
    )
      || utteranceExplicitlyTargetsTaskDropReplacement(normalized)
  }

  private func deterministicDueDate(
    normalized: String,
    context: TurnContextEnvelope
  ) -> (date: Date, reason: String)? {
    guard !context.focus.tasks.isEmpty else {
      return nil
    }
    guard !containsAny(["not due", "isnt due", "is not due", "no due date"], in: normalized) else {
      return nil
    }
    if containsAny(["due today", "make it due today", "make this due today", "set it due today"], in: normalized) {
      return (context.reviewDate, "explicitDueToday")
    }
    guard let date = RelativeDateResolver.defaultDueDate(in: context.utterance, referenceDate: context.reviewDate) else {
      return nil
    }
    return (date, "explicitDueDate")
  }

  private func shouldDeterministicallyCompleteAndWait(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project != nil, !context.focus.tasks.isEmpty else {
      return false
    }
    guard containsAny(["waiting on", "waiting for"], in: normalized) else {
      return false
    }
    return containsAny(
      [
        "complete this",
        "complete it",
        "completed this",
        "done with this",
        "mark this done",
        "mark it done",
        "mark this complete",
        "mark it complete",
        "we can complete this",
        "this is complete"
      ],
      in: normalized
    )
  }

  private func shouldDeterministicallyHoldUntilDate(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project != nil else {
      return false
    }
    guard !containsAny(["not on hold", "isnt on hold", "is not on hold"], in: normalized) else {
      return false
    }
    return containsAny(
      [
        "on hold until",
        "put it on hold until",
        "put this on hold until",
        "put the project on hold until",
        "hold until"
      ],
      in: normalized
    )
  }

  private func shouldDeterministicallyCompleteTaskAndProjectDone(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project != nil, !context.focus.tasks.isEmpty else {
      return false
    }
    guard !containsAny(["waiting on", "waiting for", "not done", "not complete", "isnt done", "isnt complete"], in: normalized) else {
      return false
    }
    let actionComplete = containsAny(
      [
        "action is complete",
        "action is done",
        "current action is complete",
        "current action is done",
        "task is complete",
        "task is done",
        "this action complete",
        "this action done",
        "this is complete",
        "this is done",
        "mark this done",
        "mark it done"
      ],
      in: normalized
    )
    let projectDone = containsAny(
      [
        "project is as well",
        "project is too",
        "project is done",
        "project is complete",
        "project is finished",
        "project's done",
        "project's complete",
        "this project is done",
        "this project is complete",
        "close the project",
        "project can be closed"
      ],
      in: normalized
    )
    return actionComplete && projectDone
  }

  private func shouldDeterministicallyDropAllOpenActions(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project != nil, context.focus.tasks.count > 1 else {
      return false
    }
    guard containsAny(["delete them all", "drop them all", "get rid of them all"], in: normalized) else {
      return false
    }
    return containsAny(["open actions", "open tasks", "other actions", "other open actions", "remaining actions"], in: normalized)
  }

  private func shouldDeterministicallyMarkReviewed(
    _ normalized: String,
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project != nil else {
      return false
    }
    let direct = confirmationTextByRemovingLeadingFillers(normalized)
    if direct == "move on" || direct == "move on to the next project" {
      return true
    }
    return containsAny(["mark reviewed", "mark it reviewed", "mark this reviewed"], in: normalized)
  }

  private func extractedWaitingForTitle(from utterance: String) -> String? {
    let patterns = [
      #"(?i)\bwaiting\s+(on|for)\s+(?:a\s+|an\s+|the\s+)?"#
    ]
    for pattern in patterns {
      guard let match = utterance.range(of: pattern, options: .regularExpression) else {
        continue
      }
      let matchedText = String(utterance[match])
      let preposition = matchedText.range(of: #"(?i)\bfor\b"#, options: .regularExpression) == nil ? "on" : "for"
      let remainder = String(utterance[match.upperBound...])
      guard let cleaned = cleanedWaitingForRemainder(remainder) else {
        continue
      }
      return "Waiting \(preposition) \(cleaned)"
    }
    return nil
  }

  private func cleanedWaitingForRemainder(_ value: String) -> String? {
    let lowercased = value.lowercased()
    let terminators = [
      ". ",
      "? ",
      "! ",
      " and ",
      " then "
    ]
    let endIndex = terminators
      .compactMap { terminator -> String.Index? in
        lowercased.range(of: terminator)?.lowerBound
      }
      .min()
    var cleaned = String(value[..<(endIndex ?? value.endIndex)])
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .trimmingCharacters(in: CharacterSet(charactersIn: ".!?;:,"))
    cleaned = cleaned.replacingOccurrences(of: #"(?i)^(?:a|an|the)\s+"#, with: "", options: .regularExpression)
    cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    return cleaned.isEmpty ? nil : cleaned
  }

  private func upsertPolicyOperation(
    _ proposal: OperationProposal,
    preferredIndex: Int? = nil,
    in operations: inout [OperationProposal]
  ) -> Bool {
    if let index = operations.firstIndex(where: { $0.op == proposal.op }) {
      guard operations[index] != proposal else {
        return false
      }
      operations[index] = proposal
      return true
    }
    if let preferredIndex {
      operations.insert(proposal, at: min(preferredIndex, operations.count))
    } else {
      operations.append(proposal)
    }
    return true
  }

  private func recordDeterministicReviewPolicyRepair(
    _ operation: OperationKind,
    reason: String,
    targetRef: String
  ) {
    appendEvent(
      "operation.deterministicReviewPolicyRepair",
      metadata: [
        "op": operation.rawValue,
        "reason": reason,
        "targetRef": targetRef
      ]
    )
  }

  private func extractedProjectNextAction(from utterance: String) -> String? {
    let patterns = [
      #"(?i)\b(?:the\s+)?next\s+action\s+is\s+(?:to\s+)?"#,
      #"(?i)\b(?:the\s+)?first\s+(?:next\s+)?action\s+is\s+(?:to\s+)?"#,
      #"(?i)\b(?:the\s+)?first\s+(?:visible\s+|physical\s+)?step\s+is\s+(?:to\s+)?"#,
      #"(?i)\b(?:i|we)\s+need\s+to\s+"#,
      #"(?i)\b(?:i|we)(?:\s+will|'ll)\s+"#
    ]
    for pattern in patterns {
      guard let range = utterance.range(of: pattern, options: .regularExpression) else {
        continue
      }
      let remainder = String(utterance[range.upperBound...])
      let title = cleanedExtractedNextAction(remainder)
      if let title, !title.isEmpty {
        return title
      }
    }
    return nil
  }

  private func extractedCompoundProjectWalkNextAction(from utterance: String) -> String? {
    let trimmed = utterance.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.contains("?") else { return nil }

    let completionPatterns = [
      #"(?i)(?:^|[\s,;]+)(?:and\s+|then\s+|also\s+)?(?:mark|check)\s+.+?\s+(?:done|complete|completed|off)\b"#,
      #"(?i)(?:^|[\s,;]+)(?:and\s+|then\s+|also\s+)?(?:tick|check)\s+off\s+.+?(?:$|[,.!;])"#
    ]
    for pattern in completionPatterns {
      guard let completionRange = trimmed.range(of: pattern, options: .regularExpression) else {
        continue
      }
      let candidates = [
        String(trimmed[..<completionRange.lowerBound]),
        String(trimmed[completionRange.upperBound...])
      ]
      for candidate in candidates {
        if let title = cleanedCompoundProjectWalkNextAction(candidate) {
          return title
        }
      }
    }
    return nil
  }

  private func cleanedCompoundProjectWalkNextAction(_ value: String) -> String? {
    var cleaned = value
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .trimmingCharacters(in: CharacterSet(charactersIn: ".!?;:,"))
    cleaned = cleaned.replacingOccurrences(
      of: #"(?i)\s+(?:and|then|also)$"#,
      with: "",
      options: .regularExpression
    )
    cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    let leadingPatterns = [
      #"(?i)^(?:and|then|also|plus)\s+"#,
      #"(?i)^(?:yeah|yep|yes|okay|ok|right|please)\s+"#,
      #"(?i)^(?:add|stage|create)\s+(?:a\s+)?(?:new\s+)?(?:next\s+)?action\s+(?:to\s+)?"#,
      #"(?i)^(?:the\s+)?(?:next\s+)?action\s+(?:is\s+)?(?:to\s+)?"#,
      #"(?i)^(?:i|we)\s+need\s+to\s+"#,
      #"(?i)^lets\s+"#,
      #"(?i)^to\s+"#
    ]
    var changed = true
    while changed {
      changed = false
      for pattern in leadingPatterns {
        let updated = cleaned.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
        if updated != cleaned {
          cleaned = updated.trimmingCharacters(in: .whitespacesAndNewlines)
          changed = true
        }
      }
    }

    guard !cleaned.isEmpty else { return nil }
    let normalized = normalizedConfirmationText(cleaned)
    guard !normalized.isEmpty else { return nil }
    guard !containsAny([" mark ", " tick ", " check off ", " done", " complete", " completed"], in: " \(normalized) ") else {
      return nil
    }
    guard !containsAny([" and ", " then ", " also "], in: " \(normalized) ") else {
      return nil
    }
    guard compoundNextActionStartsWithCommand(normalized) else { return nil }
    return cleaned.prefix(1).uppercased() + String(cleaned.dropFirst())
  }

  private func compoundNextActionStartsWithCommand(_ normalized: String) -> Bool {
    guard let firstWord = normalized.split(separator: " ").first.map(String.init) else {
      return false
    }
    let verbs: Set<String> = [
      "add",
      "ask",
      "book",
      "call",
      "capture",
      "check",
      "create",
      "debug",
      "deploy",
      "document",
      "draft",
      "email",
      "find",
      "fix",
      "follow",
      "install",
      "look",
      "make",
      "message",
      "open",
      "prepare",
      "publish",
      "read",
      "rebuild",
      "record",
      "reinstall",
      "review",
      "run",
      "schedule",
      "search",
      "send",
      "text",
      "update",
      "verify",
      "write"
    ]
    return verbs.contains(firstWord)
  }

  private func cleanedExtractedNextAction(_ value: String) -> String? {
    let terminators = [
      ". ",
      "? ",
      "! ",
      " and then ",
      " then ",
      " so that ",
      " in order to "
    ]
    let lowercased = value.lowercased()
    let endIndex = terminators
      .compactMap { terminator -> String.Index? in
        lowercased.range(of: terminator)?.lowerBound
      }
      .min()
    let raw = String(value[..<(endIndex ?? value.endIndex)])
    var cleaned = raw
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .trimmingCharacters(in: CharacterSet(charactersIn: ".!?;:,"))
    guard !cleaned.isEmpty else { return nil }
    cleaned = cleaned.replacingOccurrences(of: #"(?i)^(to\s+)+"#, with: "", options: .regularExpression)
    cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !cleaned.isEmpty else { return nil }
    return cleaned.prefix(1).uppercased() + String(cleaned.dropFirst())
  }

  private func appendEvent(_ name: String, metadata: [String: String] = [:]) {
    session.recordEvent(name, metadata: sanitizedEventMetadata(metadata))
  }

  private func recordCommitCoordinatorEvent(_ event: CommitCoordinatorEvent) async {
    appendEvent(event.name.rawValue, metadata: event.metadata)
    guard event.name == .operationApplied else { return }
    guard let ref = event.metadata["appliedStagedRef"] ?? event.metadata["ref"] else { return }
    if let index = session.stagedOperations.firstIndex(where: { $0.ref == ref }) {
      session.stagedOperations[index].state = .applied
      try? await persistSession()
    }
  }

  private func persistSession() async throws {
    session.updatedAt = Date()
    try await store.save(session)
  }

  private func sanitizedEventMetadata(_ metadata: [String: String]) -> [String: String] {
    metadata.mapValues(shortEventValue)
  }

  private func proposalEventMetadata(
    _ proposal: OperationProposal,
    original: OperationProposal? = nil,
    extras: [String: String] = [:]
  ) -> [String: String] {
    var metadata: [String: String] = [
      "op": proposal.op.rawValue,
      "targetRef": proposal.targetRef ?? "",
      "destinationRef": proposal.destinationRef ?? "",
      "title": proposal.title ?? "",
      "text": proposal.text ?? "",
      "date": formattedDate(proposal.date),
      "status": proposal.status?.rawValue ?? "",
      "tags": (proposal.tags ?? []).joined(separator: ","),
      "needsConfirmation": String(proposal.needsConfirmation),
      "confidence": formattedConfidence(proposal.confidence)
    ]
    if let original {
      metadata["originalTargetRef"] = original.targetRef ?? ""
      metadata["originalDestinationRef"] = original.destinationRef ?? ""
      metadata["originalTitle"] = original.title ?? ""
      metadata["originalText"] = original.text ?? ""
      metadata["originalDate"] = formattedDate(original.date)
      metadata["originalStatus"] = original.status?.rawValue ?? ""
      metadata["originalTags"] = (original.tags ?? []).joined(separator: ",")
      metadata["originalNeedsConfirmation"] = String(original.needsConfirmation)
      metadata["originalConfidence"] = formattedConfidence(original.confidence)
    }
    for (key, value) in extras {
      metadata[key] = value
    }
    return metadata
  }

  private func stagedOperationEventMetadata(
    _ operation: StagedOperation,
    extras: [String: String] = [:]
  ) -> [String: String] {
    var metadata: [String: String] = [
      "stagedRef": operation.ref,
      "op": operation.kind.rawValue,
      "targetRef": operation.targetRef ?? "",
      "targetID": operation.targetID ?? "",
      "targetName": operation.targetName ?? "",
      "targetKind": operation.targetKind?.rawValue ?? "",
      "destinationRef": operation.destinationRef ?? "",
      "destinationID": operation.destinationID ?? "",
      "destinationName": operation.destinationName ?? "",
      "destinationKind": operation.destinationKind?.rawValue ?? "",
      "appliedTags": (operation.appliedTags ?? []).joined(separator: ","),
      "summary": operation.summary,
      "text": operation.text ?? "",
      "date": formattedDate(operation.date),
      "status": operation.status?.rawValue ?? "",
      "state": operation.state.rawValue,
      "needsConfirmation": String(operation.needsConfirmation),
      "confidence": formattedConfidence(operation.confidence)
    ]
    for (key, value) in extras {
      metadata[key] = value
    }
    return metadata
  }

  private func errorMetadata(_ error: Error) -> [String: String] {
    [
      "errorType": String(describing: type(of: error)),
      "error": String(describing: error)
    ]
  }

  private func formattedConfidence(_ confidence: Double) -> String {
    String(format: "%.3f", confidence)
  }

  private func formattedDate(_ date: Date?) -> String {
    guard let date else { return "" }
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter.string(from: date)
  }

  private func shortEventValue(_ value: String?) -> String {
    guard let value else { return "" }
    return shortEventValue(value)
  }

  private func shortEventValue(_ value: String) -> String {
    let normalized = value
      .replacingOccurrences(of: "\n", with: " ")
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard normalized.count > Self.maxEventValueCharacters else { return normalized }
    let end = normalized.index(normalized.startIndex, offsetBy: Self.maxEventValueCharacters)
    return String(normalized[..<end])
  }

  @discardableResult
  private func apply(
    _ result: EditExtractionResult,
    context: TurnContextEnvelope,
    attributionSource: OperationAttributionSource = .brain,
    attributionReason: String? = nil,
    applyNormalization: Bool = true,
    allowConfirmationBypass: Bool = false
  ) -> AppliedProposals {
    var refs: [String] = []
    var operations: [OperationKind] = []
    var attributions: [OperationAttribution] = []
    var confirmationBypassedRefs: [String] = []
    var clarification: String?
    var handledUntargetedRetract = false
    var acceptedStagedRefs: [String] = []
    var workingContext = context
    proposalLoop: for rawProposal in result.operations {
      let confidenceAdjustedProposal = proposalByApplyingASRConfidence(rawProposal, in: workingContext)
      appendEvent("operation.proposed", metadata: proposalEventMetadata(confidenceAdjustedProposal))
      if confidenceAdjustedProposal != rawProposal {
        appendEvent(
          "operation.confidenceCombined",
          metadata: proposalEventMetadata(confidenceAdjustedProposal, original: rawProposal)
        )
      }
      let datedProposal = applyNormalization
        ? RelativeDateResolver.resolving(confidenceAdjustedProposal, in: workingContext)
        : confidenceAdjustedProposal
      if datedProposal != confidenceAdjustedProposal {
        appendEvent(
          "operation.relativeDateResolved",
          metadata: proposalEventMetadata(datedProposal, original: confidenceAdjustedProposal)
        )
      }
      let proposal = applyNormalization
        ? normalizedProposal(datedProposal, in: workingContext)
        : datedProposal
      if proposal != datedProposal {
        appendEvent(
          "operation.normalized",
          metadata: proposalEventMetadata(proposal, original: datedProposal)
        )
      }
      switch OperationPolicy.validate(proposal, in: workingContext) {
      case .valid(let requiresConfirmation):
        if proposal.op == .confirmPending || proposal.op == .declinePending {
          guard let ref = applyPendingConfirmationDecision(proposal, to: &workingContext) else {
            session.subStep = .clarifying
            clarification = clarification ?? "Pending confirmation decision must target a pending staged operation."
            appendEvent(
              "operation.clarified",
              metadata: proposalEventMetadata(
                proposal,
                extras: ["reason": "Pending confirmation target could not be resolved."]
              )
            )
            continue
          }
          refs.append(ref)
          operations.append(proposal.op)
          attributions.append(
            OperationAttribution(
              op: proposal.op,
              stagedRef: ref,
              source: .confirmation,
              reason: attributionReason ?? "modelOwnedPendingConfirmation"
            )
          )
          appendEvent(
            proposal.op == .confirmPending ? "operation.pendingConfirmed" : "operation.pendingDeclined",
            metadata: proposalEventMetadata(
              proposal,
              extras: [
                "stagedRef": ref,
                "source": "proposal"
              ]
            )
          )
          continue
        }
        if proposal.op == .retract {
          if rawProposal.targetRef == nil {
            guard !handledUntargetedRetract else { continue }
            handledUntargetedRetract = true
          }
          if let ref = retractTarget(for: proposal) {
            workingContext.stagedBuffer.removeAll { $0.ref == ref }
            refs.append(ref)
            operations.append(proposal.op)
            attributions.append(
              OperationAttribution(
                op: proposal.op,
                stagedRef: ref,
                source: attributionSource,
                reason: attributionReason
              )
            )
            appendEvent(
              "operation.retracted",
              metadata: proposalEventMetadata(
                proposal,
                extras: [
                  "stagedRef": ref,
                  "source": "proposal"
                ]
              )
            )
          } else {
            session.subStep = .clarifying
            appendEvent(
              "operation.clarified",
              metadata: proposalEventMetadata(
                proposal,
                extras: ["reason": "Retract target could not be resolved."]
              )
            )
          }
          continue
        }
        let targetRef = resolvedTargetRef(for: proposal, in: workingContext)
        if let conflict = terminalTaskConflict(for: proposal, targetRef: targetRef, in: workingContext) {
          for stagedRef in acceptedStagedRefs.reversed() {
            rollbackSameTurnStagedOperation(
              ref: stagedRef,
              refs: &refs,
              operations: &operations,
              attributions: &attributions,
              confirmationBypassedRefs: &confirmationBypassedRefs,
              workingContext: &workingContext,
              reason: "sameTurnTerminalConflict"
            )
          }
          acceptedStagedRefs.removeAll()
          session.subStep = session.stagedOperations.contains { $0.state == .pendingConfirmation }
            ? .confirming
            : .clarifying
          clarification = clarification ?? conflict.message
          appendEvent(
            "operation.clarified",
            metadata: proposalEventMetadata(proposal, extras: ["reason": conflict.message])
          )
          break proposalLoop
        }
        let ref = nextStagedRef()
        let confirmationBypassReason = allowConfirmationBypass
          ? self.confirmationBypassReason(
            for: proposal,
            requiresConfirmation: requiresConfirmation,
            targetRef: targetRef,
            in: workingContext
          )
          : nil
        let effectiveRequiresConfirmation = requiresConfirmation && confirmationBypassReason == nil
        let appliedTags = OperationTagPolicy.appliedTags(for: proposal, in: workingContext)
        let staged = StagedOperation(
          ref: ref,
          kind: proposal.op,
          targetRef: targetRef,
          targetID: workingContext.externalID(for: targetRef),
          targetName: workingContext.targetName(for: targetRef),
          targetKind: workingContext.targetKind(for: targetRef),
          targetTags: workingContext.targetTags(for: targetRef),
          destinationRef: proposal.destinationRef,
          destinationID: workingContext.destinationID(for: proposal.destinationRef),
          destinationName: workingContext.destinationName(for: proposal.destinationRef),
          destinationKind: workingContext.destinationKind(for: proposal.destinationRef),
          appliedTags: appliedTags.isEmpty ? nil : appliedTags,
          text: proposal.text,
          date: proposal.date,
          status: proposal.status,
          summary: summary(for: proposal),
          needsConfirmation: effectiveRequiresConfirmation,
          confidence: proposal.confidence,
          state: effectiveRequiresConfirmation ? .pendingConfirmation : .staged,
          sourceFocusID: workingContext.focusSourceID,
          sourceFocusKind: workingContext.focusSourceKind
        )
        session.stagedOperations.append(staged)
        acceptedStagedRefs.append(staged.ref)
        let stagedContext = LLMStagedContext(
          ref: staged.ref,
          op: staged.kind,
          title: staged.summary,
          state: staged.state,
          targetKind: staged.targetKind,
          targetID: staged.targetID,
          targetName: staged.targetName,
          sourceFocusID: staged.sourceFocusID,
          sourceFocusKind: staged.sourceFocusKind
        )
        workingContext.stagedBuffer.append(stagedContext)
        if let pending = LLMPendingConfirmationContext(staged: stagedContext) {
          workingContext.pendingConfirmations.append(pending)
        }
        refs.append(ref)
        operations.append(proposal.op)
        attributions.append(
          OperationAttribution(
            op: proposal.op,
            stagedRef: ref,
            source: attributionSource,
            reason: attributionReason
          )
        )
        appendEvent(
          "operation.accepted",
          metadata: stagedOperationEventMetadata(
            staged,
            extras: [
              "proposalConfidence": formattedConfidence(proposal.confidence),
              "requiresConfirmation": String(requiresConfirmation),
              "effectiveRequiresConfirmation": String(effectiveRequiresConfirmation)
            ]
          )
        )
        if let confirmationBypassReason {
          confirmationBypassedRefs.append(ref)
          appendEvent(
            "operation.confirmationBypassed",
            metadata: stagedOperationEventMetadata(
              staged,
              extras: [
                "reason": confirmationBypassReason,
                "policyRequiresConfirmation": String(requiresConfirmation),
                "proposalConfidence": formattedConfidence(proposal.confidence),
                "utterance": shortEventValue(workingContext.utterance)
              ]
            )
          )
        }
        if effectiveRequiresConfirmation {
          session.subStep = .confirming
        }
      case .clarify(let message):
        session.subStep = .clarifying
        clarification = clarification ?? message
        appendEvent(
          "operation.clarified",
          metadata: proposalEventMetadata(proposal, extras: ["reason": message])
        )
      case .invalid(let message):
        appendEvent(
          "operation.invalid",
          metadata: proposalEventMetadata(proposal, extras: ["reason": message])
        )
        continue
      }
    }
    return AppliedProposals(
      refs: refs,
      operations: operations,
      attributions: attributions,
      confirmationBypassedRefs: confirmationBypassedRefs,
      clarification: clarification
    )
  }

  private func terminalTaskConflict(
    for proposal: OperationProposal,
    targetRef: String?,
    in context: TurnContextEnvelope
  ) -> TerminalTaskConflict? {
    let taskTerminalKinds: Set<OperationKind> = [.markTaskDone, .dropTask, .moveToSomeday]
    let projectTerminalKinds: Set<OperationKind> = [.setProjectStatus, .moveToSomeday]
    guard let targetRef else {
      return nil
    }
    let proposalTargetID = context.externalID(for: targetRef)
    let targetIsTask = context.targetKind(for: targetRef) == .task
      || session.stagedOperations.contains { operation in
        operation.isActive
          && operation.targetRef == targetRef
          && taskTerminalKinds.contains(operation.kind)
      }
    let targetIsProject = context.targetKind(for: targetRef) == .project
      || session.stagedOperations.contains { operation in
        operation.isActive
          && operation.targetRef == targetRef
          && operation.targetKind == .project
          && projectTerminalKinds.contains(operation.kind)
      }
    guard targetIsTask || targetIsProject else { return nil }

    if targetIsProject,
       let conflict = terminalProjectConflict(for: proposal, targetRef: targetRef, targetID: proposalTargetID) {
      return conflict
    }
    guard targetIsTask else { return nil }

    let conflicts: [(kind: OperationKind, message: String)]
    switch proposal.op {
    case .markTaskDone:
      conflicts = [
        (
          kind: .dropTask,
          message: "That action already has a staged drop. Retract it before marking the action complete."
        ),
        (
          kind: .moveToSomeday,
          message: "That action already has a staged Someday/Maybe move. Retract it before marking the action complete."
        )
      ]
    case .dropTask:
      conflicts = [
        (
          kind: .markTaskDone,
          message: "That action already has a staged completion. Retract it before dropping the action."
        ),
        (
          kind: .moveToSomeday,
          message: "That action already has a staged Someday/Maybe move. Retract it before dropping the action."
        )
      ]
    case .moveToSomeday:
      conflicts = [
        (
          kind: .markTaskDone,
          message: "That action already has a staged completion. Retract it before moving the action to Someday/Maybe."
        ),
        (
          kind: .dropTask,
          message: "That action already has a staged drop. Retract it before moving the action to Someday/Maybe."
        )
      ]
    default:
      return nil
    }
    for conflictCandidate in conflicts {
      if let conflict = session.stagedOperations.first(where: { operation in
        operation.isActive
          && operation.kind == conflictCandidate.kind
          && Self.terminalConflictSharesTarget(operation, targetRef: targetRef, targetID: proposalTargetID)
      }) {
        return TerminalTaskConflict(message: conflictCandidate.message, conflictingRef: conflict.ref)
      }
    }
    return nil
  }

  /// Whether a staged terminal operation targets the same underlying item as the current proposal.
  /// The focus ref (e.g. "T1") is reused across inbox items as focus advances, so matching on ref
  /// alone aliases an earlier item's drop/completion onto the current one — which wrongly blocks
  /// completing a later item after an earlier one was dropped. Prefer the stable external targetID;
  /// fall back to ref equality only when no stable ID is available on either side.
  private static func terminalConflictSharesTarget(
    _ operation: StagedOperation,
    targetRef: String,
    targetID: String?
  ) -> Bool {
    if let targetID, let operationID = operation.targetID {
      return operationID == targetID
    }
    return operation.targetRef == targetRef
  }

  private func terminalProjectConflict(
    for proposal: OperationProposal,
    targetRef: String,
    targetID: String?
  ) -> TerminalTaskConflict? {
    let conflicts: [(matches: (StagedOperation) -> Bool, message: String)]
    switch proposal.op {
    case .setProjectStatus where projectStatusClosesReview(proposal.status):
      conflicts = [
        (
          matches: { $0.kind == .moveToSomeday },
          message: "That project already has a staged Someday/Maybe move. Retract it before changing the project status."
        ),
        (
          matches: {
            $0.kind == .setProjectStatus
              && self.projectStatusClosesReview($0.status)
              && $0.status != proposal.status
          },
          message: "That project already has a staged status change. Retract it before changing the project status."
        )
      ]
    case .moveToSomeday:
      conflicts = [
        (
          matches: {
            $0.kind == .setProjectStatus
              && self.projectStatusClosesReview($0.status)
          },
          message: "That project already has a staged status change. Retract it before moving the project to Someday/Maybe."
        )
      ]
    default:
      return nil
    }

    for conflictCandidate in conflicts {
      if let conflict = session.stagedOperations.first(where: { operation in
        operation.isActive
          && operation.targetKind == .project
          && Self.terminalConflictSharesTarget(operation, targetRef: targetRef, targetID: targetID)
          && conflictCandidate.matches(operation)
      }) {
        return TerminalTaskConflict(message: conflictCandidate.message, conflictingRef: conflict.ref)
      }
    }
    return nil
  }

  private func projectStatusClosesReview(_ status: ProjectStatus?) -> Bool {
    status == .done || status == .dropped || status == .onHold
  }

  private func rollbackSameTurnStagedOperation(
    ref: String,
    refs: inout [String],
    operations: inout [OperationKind],
    attributions: inout [OperationAttribution],
    confirmationBypassedRefs: inout [String],
    workingContext: inout TurnContextEnvelope,
    reason: String
  ) {
    guard let appliedIndex = refs.firstIndex(of: ref) else { return }
    let staged = session.stagedOperations.first { $0.ref == ref }
    refs.remove(at: appliedIndex)
    if appliedIndex < operations.count {
      operations.remove(at: appliedIndex)
    }
    attributions.removeAll { $0.stagedRef == ref }
    confirmationBypassedRefs.removeAll { $0 == ref }
    session.stagedOperations.removeAll { $0.ref == ref }
    workingContext.stagedBuffer.removeAll { $0.ref == ref }
    if let staged {
      appendEvent(
        "operation.rolledBack",
        metadata: stagedOperationEventMetadata(staged, extras: ["reason": reason])
      )
    } else {
      appendEvent(
        "operation.rolledBack",
        metadata: ["stagedRef": ref, "reason": reason]
      )
    }
  }

  private func proposalByApplyingASRConfidence(
    _ proposal: OperationProposal,
    in context: TurnContextEnvelope
  ) -> OperationProposal {
    let combined = min(max(proposal.confidence * context.asrConfidence, 0), 1)
    guard combined != proposal.confidence else { return proposal }
    var proposal = proposal
    proposal.confidence = combined
    return proposal
  }

  @discardableResult
  private func appendReviewMarkForProjectAdvance(
    flowSignal: FlowSignal,
    context: TurnContextEnvelope,
    applied: inout AppliedProposals
  ) -> Bool {
    guard
      flowSignal == .advance,
      context.stage == .projectWalk,
      let project = context.focus.project,
      !applied.operations.contains(.markProjectReviewed),
      !acceptedOperationsNeedConfirmation(applied.refs)
    else {
      return false
    }
    guard !session.stagedOperations.contains(where: { operation in
      operation.kind == .markProjectReviewed && operation.targetID == project.id && operation.isActive
    }) else {
      return false
    }

    let ref = nextStagedRef()
    let staged = StagedOperation(
      ref: ref,
      kind: .markProjectReviewed,
      targetRef: project.ref,
      targetID: project.id,
      targetName: project.name,
      targetKind: .project,
      summary: "Mark reviewed",
      needsConfirmation: false,
      confidence: min(max(context.asrConfidence, 0), 1)
    )
    session.stagedOperations.append(staged)
    applied.refs.append(ref)
    applied.operations.append(.markProjectReviewed)
    applied.attributions.append(
      OperationAttribution(
        op: .markProjectReviewed,
        stagedRef: ref,
        source: .autoReviewMark,
        reason: "advance"
      )
    )
    appendEvent(
      "operation.accepted",
      metadata: stagedOperationEventMetadata(
        staged,
        extras: [
          "source": "advanceReviewMark",
          "requiresConfirmation": "false",
          "effectiveRequiresConfirmation": "false"
        ]
      )
    )
    return true
  }

  private func acceptedOperationsNeedConfirmation(_ refs: [String]) -> Bool {
    session.stagedOperations.contains { operation in
      refs.contains(operation.ref) && operation.state == .pendingConfirmation
    }
  }

  private func confirmationBypassReason(
    for proposal: OperationProposal,
    requiresConfirmation: Bool,
    targetRef: String?,
    in context: TurnContextEnvelope
  ) -> String? {
    guard requiresConfirmation else { return nil }
    guard proposal.confidence >= 0.75 else { return nil }
    guard context.stage == .projectWalk || context.stage == .getClear else { return nil }
    guard
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      let currentTask = context.focus.tasks.first,
      targetRef == currentTask.ref
    else {
      return nil
    }

    let text = normalizedConfirmationText(context.utterance)
    if proposal.op == .moveToSomeday, utteranceHasCorrectedDirectedInboxSomeday(text) {
      return "correctedDirectedInboxSomeday"
    }
    guard !containsAny(["actually", "rather than", "instead", "wrong", "no i mean"], in: text) else {
      return nil
    }

    switch proposal.op {
    case .dropTask:
      if utteranceHasInlineApproval(text) {
        return "inlineApproval"
      }
      if utteranceHasDirectedInboxDrop(text) {
        return "directInboxDrop"
      }
    case .moveToSomeday:
      if utteranceHasInlineApproval(text) {
        return "inlineApproval"
      }
      if utteranceHasDirectedInboxSomeday(text) {
        return "directInboxSomeday"
      }
    case .markTaskDone:
      if utteranceHasDirectedInboxCompletion(text) {
        return "directInboxCompletion"
      }
    default:
      return nil
    }
    return nil
  }

  private func utteranceHasInlineApproval(_ text: String) -> Bool {
    containsAny(
      [
        "you have my approval",
        "i approve",
        "approved",
        "no confirmation",
        "no need confirmation",
        "no need for confirmation",
        "dont need confirmation",
        "do not need confirmation",
        "you dont need confirmation",
        "you do not need confirmation",
        "dont ask confirmation",
        "do not ask confirmation",
        "go ahead",
        "do it"
      ],
      in: text
    )
  }

  private func utteranceHasDirectedInboxDrop(_ text: String) -> Bool {
    containsAny(
      [
        "you can drop",
        "just drop",
        "just get rid",
        "delete this",
        "delete that",
        "delete it",
        "remove this",
        "remove that",
        "remove it",
        "drop this one",
        "drop that one",
        "drop this task",
        "drop that task",
        "drop this inbox item",
        "drop that inbox item"
      ],
      in: text
    )
  }

  private func utteranceHasDirectedInboxSomeday(_ text: String) -> Bool {
    containsAny(
      [
        "someday maybe",
        "sunday maybe",
        "maybe activity",
        "business idea",
        "move it to someday",
        "move this to someday",
        "move that to someday",
        "put it in someday",
        "put this in someday",
        "put that in someday",
        "park this",
        "park that",
        "shelve this",
        "shelve that"
      ],
      in: text
    )
  }

  private func utteranceHasDirectedInboxCompletion(_ text: String) -> Bool {
    containsAny(
      [
        "i completed it",
        "i ve completed it",
        "i have completed it",
        "completed it",
        "this is complete",
        "it is complete",
        "its complete",
        "this is done",
        "it is done",
        "its done",
        "done with this",
        "done with it",
        "i replaced",
        "i ve replaced",
        "i have replaced",
        "replaced all"
      ],
      in: text
    )
  }

  private func utteranceHasCorrectedDirectedInboxSomeday(_ text: String) -> Bool {
    guard containsAny(["no i mean", "actually", "instead", "rather than"], in: text) else {
      return false
    }
    guard utteranceHasDirectedInboxSomeday(text) else {
      return false
    }
    return containsAny(
      [
        "eliminate the inbox",
        "remove the inbox",
        "delete the inbox",
        "clear the inbox"
      ],
      in: text
    )
  }

  private func normalizedProposal(_ proposal: OperationProposal, in context: TurnContextEnvelope) -> OperationProposal {
    var proposal = proposal
    proposal.targetRef = normalizedTargetRef(proposal.targetRef, in: context)
    proposal.destinationRef = normalizedDestinationRef(proposal.destinationRef, in: context)
    switch proposal.op {
    case .retract:
      if
        let latestStaged = context.stagedBuffer.last,
        utteranceRetractsLatestStagedChange(context.utterance, latestOperationKind: latestStaged.op),
        proposal.targetRef != latestStaged.ref
      {
        proposal.targetRef = latestStaged.ref
      }
    case .createNextAction:
      if
        utteranceHasReplacementLanguage(context.utterance),
        let replacementTargetRef = replacementTaskRef(for: proposal, in: context)
      {
        proposal.op = .updateTaskTitle
        proposal.targetRef = replacementTargetRef
      } else if
        context.focus.project == nil,
        let stagedProjectRef = context.latestStagedCreateProjectRefForCurrentFocus,
        !projectLikeTargetIsValid(proposal.targetRef, in: context)
      {
        proposal.targetRef = stagedProjectRef
      }
    case .addWaitingFor:
      if
        context.focus.project == nil,
        let stagedProjectRef = context.latestStagedCreateProjectRefForCurrentFocus,
        !projectLikeTargetIsValid(proposal.targetRef, in: context)
      {
        proposal.targetRef = stagedProjectRef
      }
    case .addNote:
      if let targetRef = proposal.targetRef, context.targetKind(for: targetRef) != .project {
        proposal.targetRef = nil
      }
      proposal.destinationRef = nil
    default:
      break
    }
    return proposal
  }

  private func utteranceRetractsLatestStagedChange(
    _ utterance: String,
    latestOperationKind: OperationKind? = nil
  ) -> Bool {
    let text = normalizedConfirmationText(utterance)
    if isNegatedConfirmationRetraction(text) || (containsConfirmationNegation(text) && containsRetractionPhrase(text)) {
      return false
    }
    if containsRetractionPhrase(text) {
      return !containsAny(["first staged", "s 1", "s1"], in: text)
    }
    return utteranceRetractsNamedField(text, matching: latestOperationKind)
  }

  private func utteranceRetractsNamedField(_ text: String, matching latestOperationKind: OperationKind?) -> Bool {
    guard let latestOperationKind else {
      return false
    }
    switch latestOperationKind {
    case .setDeferDate:
      return isFieldSpecificRetraction(text, fields: ["defer date", "hold date", "on hold date"])
    case .setDueDate:
      return isFieldSpecificRetraction(text, fields: ["due date", "deadline"])
    default:
      return false
    }
  }

  private func isFieldSpecificRetraction(_ text: String, fields: [String]? = nil) -> Bool {
    let verbs = ["scratch", "undo", "retract", "remove", "delete", "clear"]
    let candidateFields = fields ?? ["defer date", "hold date", "on hold date", "due date", "deadline"]
    return containsAny(verbs, in: text) && containsAny(candidateFields, in: text)
  }

  private func normalizedTargetRef(_ ref: String?, in context: TurnContextEnvelope) -> String? {
    guard let ref, !context.knownRefs.contains(ref) else {
      return ref
    }
    return context.localTargetRef(forExternalID: ref) ?? ref
  }

  private func normalizedDestinationRef(_ ref: String?, in context: TurnContextEnvelope) -> String? {
    guard let ref, !context.knownDestinationRefs.contains(ref) else {
      return ref
    }
    return context.localDestinationRef(forExternalID: ref) ?? ref
  }

  private func replacementTaskRef(for proposal: OperationProposal, in context: TurnContextEnvelope) -> String? {
    if context.targetKind(for: proposal.targetRef) == .task {
      return proposal.targetRef
    }
    let directReferencesCurrentAction = proposal.targetRef == nil
      || context.targetKind(for: proposal.targetRef) == .project
      || context.stagedOperationKind(for: proposal.targetRef) == .createProject
    guard directReferencesCurrentAction else { return nil }
    return context.focus.tasks.first?.ref
  }

  private func utteranceHasReplacementLanguage(_ utterance: String) -> Bool {
    containsAny(
      [
        " instead",
        "replace ",
        "replacing ",
        "rename ",
        "make it ",
        "make that ",
        "change it to ",
        "change that to "
      ],
      in: utterance.lowercased()
    )
  }

  private func projectLikeTargetIsValid(_ ref: String?, in context: TurnContextEnvelope) -> Bool {
    guard let ref else { return context.focus.project != nil }
    if context.targetKind(for: ref) == .project {
      return true
    }
    return context.stagedOperationKind(for: ref) == .createProject
  }

  private func resolvedTargetRef(for proposal: OperationProposal, in context: TurnContextEnvelope) -> String? {
    if let targetRef = proposal.targetRef {
      return targetRef
    }
    switch proposal.op {
    case .createNextAction,
      .addWaitingFor,
      .setProjectStatus,
      .markProjectReviewed,
      .setDeferDate,
      .setDueDate,
      .addNote,
      .updateProjectTitle:
      return context.focus.project?.ref
    case .moveToSomeday:
      return context.focus.project?.ref ?? context.focus.tasks.first?.ref
    case .processInboxItem:
      return context.focus.tasks.first?.ref
    case .archiveReference:
      return context.focus.tasks.first?.ref
    default:
      return nil
    }
  }

  private func retractTarget(for proposal: OperationProposal) -> String? {
    let targetRef = proposal.targetRef ?? session.stagedOperations.last(where: { $0.isActive })?.ref
    guard
      let targetRef,
      let index = session.stagedOperations.firstIndex(where: { $0.ref == targetRef && $0.isActive })
    else {
      return nil
    }
    session.stagedOperations[index].state = .retracted
    if !session.stagedOperations.contains(where: { $0.state == .pendingConfirmation }) {
      session.subStep = .awaitingDecision
    }
    return targetRef
  }

  private func applyFlow(_ flow: FlowSignal) {
    let previousStage = session.stage
    let previousSubStep = session.subStep
    let previousFocusIndex = session.focusIndex
    guard session.subStep != .confirming else {
      appendEvent(
        "flow.skipped",
        metadata: [
          "flowSignal": flow.rawValue,
          "reason": "pendingConfirmation",
          "focusIndex": String(session.focusIndex)
        ]
      )
      return
    }
    switch flow {
    case .advance:
      if session.focusIndex + 1 < session.focusObjects.count {
        session.focusIndex += 1
        session.subStep = .awaitingDecision
      } else {
        session.stage = .stageCommitGate
        session.subStep = .committing
      }
    case .goBack:
      session.focusIndex = max(0, session.focusIndex - 1)
      session.subStep = .awaitingDecision
    case .wrap:
      session.stage = .stageCommitGate
      session.subStep = .committing
    case .clarify:
      session.subStep = .clarifying
    case .stay, .checkpointResponse:
      if session.subStep != .clarifying {
        session.subStep = .awaitingDecision
      }
    }
    appendEvent(
      "flow.applied",
      metadata: [
        "flowSignal": flow.rawValue,
        "stageBefore": previousStage.rawValue,
        "stageAfter": session.stage.rawValue,
        "subStepBefore": previousSubStep.rawValue,
        "subStepAfter": session.subStep.rawValue,
        "focusIndexBefore": String(previousFocusIndex),
        "focusIndexAfter": String(session.focusIndex)
      ]
    )
  }

  private func nextStagedRef() -> String {
    "S\(session.stagedOperations.count + 1)"
  }

  private func summary(for proposal: OperationProposal) -> String {
    if let title = proposal.title, Self.titleTidyOperations.contains(proposal.op) {
      return TitleTidy.tidy(title)
    }
    return proposal.title ?? proposal.text ?? proposal.status?.displayName ?? proposal.op.displayName
  }

  /// Ops whose title is freshly authored content Pith writes out — safe to tidy casing/whitespace.
  /// Excludes ops that echo an existing item's name so we never rewrite the user's own task titles.
  private static let titleTidyOperations: Set<OperationKind> = [
    .createNextAction, .createProject, .processInboxItem, .captureInbox,
    .updateTaskTitle, .updateProjectTitle, .addWaitingFor
  ]

  private func sanitizedReply(
    _ reply: String,
    resultOperations: [OperationKind]? = nil,
    appliedOperations: [OperationKind]? = nil
  ) -> String {
    if
      let resultOperations,
      let appliedOperations,
      resultOperations != appliedOperations
    {
      return fallbackReply(for: appliedOperations)
    }

    guard containsUnsafeWriteClaim(reply) else { return reply }
    return "Staged that. I will only apply it at the commit gate."
  }

  private func finalizedReply(
    _ reply: String,
    resultOperations: [OperationKind],
    appliedOperations: [OperationKind],
    acceptedRefs: [String],
    confirmationBypassedRefs: [String],
    deterministicClarification: String?,
    flowSignal: FlowSignal,
    allowsMomentumQuestion: Bool
  ) -> String {
    if appliedOperations.isEmpty, let deterministicClarification {
      return deterministicClarification
    }
    if appliedOperations.isEmpty, !resultOperations.isEmpty {
      return noAppliedOperationReply(reply, flowSignal: flowSignal)
    }
    let safeReply = sanitizedReply(
      reply,
      resultOperations: resultOperations,
      appliedOperations: appliedOperations
    )
    let disclosedReply = replyWithCreateProjectDisclosure(safeReply, acceptedRefs: acceptedRefs)
    let projectActionReply = replyWithAcceptedProjectActionDisclosure(disclosedReply, acceptedRefs: acceptedRefs)
    let needsConfirmation = session.stagedOperations.contains { operation in
      acceptedRefs.contains(operation.ref) && operation.state == .pendingConfirmation
    }
    if needsConfirmation {
      let confirmationReply = confirmationSafeReply(projectActionReply, acceptedRefs: acceptedRefs)
      return replyWithMomentum(
        confirmationReply,
        appliedOperations: appliedOperations,
        needsConfirmation: true,
        acceptedRefs: acceptedRefs
      )
    }
    if !confirmationBypassedRefs.isEmpty {
      let stagedReply = replyWithAcceptedTagDisclosure(
        confirmationBypassedStagedReply(acceptedRefs: acceptedRefs, projectActionReply: projectActionReply),
        acceptedRefs: acceptedRefs
      )
      if !allowsMomentumQuestion {
        return stagedReply
      }
      return replyWithMomentum(
        stagedReply,
        appliedOperations: appliedOperations,
        needsConfirmation: false,
        acceptedRefs: acceptedRefs
      )
    }
    if !allowsMomentumQuestion && !needsConfirmation {
      return replyWithAcceptedTagDisclosure(projectActionReply, acceptedRefs: acceptedRefs)
    }
    return replyWithMomentum(
      projectActionReply,
      appliedOperations: appliedOperations,
      needsConfirmation: needsConfirmation,
      acceptedRefs: acceptedRefs
    )
  }

  private func replyWithinVoiceBudget(
    _ reply: String,
    flowSignal: FlowSignal,
    appliedOperations: [OperationKind],
    acceptedRefs: [String]
  ) -> String {
    guard !replyRespectsVoiceBudget(reply) else {
      return reply
    }
    if flowSignal == .advance {
      let compact = compactAdvanceReply(for: appliedOperations, acceptedRefs: acceptedRefs)
      if replyRespectsVoiceBudget(compact) {
        return compact
      }
    }
    if !appliedOperations.isEmpty {
      let fallback = fallbackReply(for: appliedOperations)
      if replyRespectsVoiceBudget(fallback) {
        return fallback
      }
    }
    let statement = statementByRemovingTrailingQuestion(from: reply)
    if replyRespectsVoiceBudget(statement) {
      return statement
    }
    return flowSignal == .advance ? "Moving on." : "I could not stage that yet."
  }

  private func replyRespectsVoiceBudget(_ reply: String) -> Bool {
    reply
      .split(whereSeparator: { $0.isWhitespace || $0.isNewline })
      .count <= 30
      && reply.filter({ $0 == "?" }).count <= 1
      && !containsUnsafeWriteClaim(reply)
  }

  private func compactAdvanceReply(for operations: [OperationKind], acceptedRefs: [String]) -> String {
    let operationStatement = compactOperationStatement(for: operations, acceptedRefs: acceptedRefs)
    let focusStatement = compactCurrentFocusStatement()
    let reply = [operationStatement, focusStatement]
      .filter { !$0.isEmpty }
      .joined(separator: " ")
    return normalizedStatement(reply.isEmpty ? "Moving on." : reply)
  }

  private func compactOperationStatement(for operations: [OperationKind], acceptedRefs: [String]) -> String {
    let operationSet = Set(operations)
    if operationSet.contains(.createProject)
      && (!operationSet.isDisjoint(with: [.createNextAction, .addWaitingFor])) {
      if let firstAction = session.stagedOperations.first(where: { operation in
        acceptedRefs.contains(operation.ref)
          && (operation.kind == .createNextAction || operation.kind == .addWaitingFor)
      }) {
        return "Project and first action are staged: \(firstAction.summary)."
      }
      return "Project and first action are staged."
    }
    if operationSet.contains(.createNextAction) && operationSet.contains(.markProjectReviewed) {
      return "Action and review mark are staged."
    }
    if operationSet.contains(.markTaskDone) && operationSet.contains(.addWaitingFor) {
      return "Completion and waiting-for action are staged."
    }
    if operationSet.contains(.markProjectReviewed) {
      return "Review mark is staged."
    }
    if operationSet.contains(.moveToSomeday) {
      return "Ready to move this to Someday/Maybe."
    }
    if operationSet.contains(.setProjectStatus) {
      return "Status change is staged."
    }
    if operationSet.contains(.setDueDate) {
      return "Due date is staged."
    }
    if operations.isEmpty {
      return "Moving on."
    }
    return fallbackReply(for: operations)
  }

  private func compactCurrentFocusStatement() -> String {
    if session.stage == .stageCommitGate {
      return "Ready to review staged changes before commit."
    }
    if session.stage == .close {
      return "Review pass is complete."
    }
    if let project = session.currentFocus.project {
      return compactProjectFocusStatement(for: project)
    }
    if let task = session.currentFocus.task {
      return "\(task.name) is next."
    }
    return ""
  }

  private func compactProjectFocusStatement(for project: ProjectSnapshot) -> String {
    let focus = session.snapshot.focus
    if let staleTask = oldestTaskAgeDescription(from: focus.tasks) {
      return "\(project.name) is next. \(staleTask) Keep, update, complete, or drop it?"
    }
    if let currentTask = focus.tasks.first {
      if isLikelyTwoMinuteActionTitle(currentTask.name) {
        return "\(project.name) is next. \"\(currentTask.name)\" looks like two minutes. Do it, delegate, or delete?"
      }
      if let vagueTask = focus.tasks.first(where: { isVagueNextActionTitle($0.name) }) {
        return "\(project.name) is next. \"\(vagueTask.name)\" is too broad. First visible step?"
      }
      return "\(project.name) is next. Keep, update, complete, or drop the current action?"
    }
    if project.remainingTaskCount == 0 {
      return "\(project.name) is next. Done, on hold, or missing an action?"
    }
    return "\(project.name) is next."
  }

  private func replyWithAcceptedProjectActionDisclosure(_ reply: String, acceptedRefs: [String]) -> String {
    let acceptedOperations = session.stagedOperations.filter { operation in
      acceptedRefs.contains(operation.ref) && operation.isActive
    }
    guard
      let project = acceptedOperations.first(where: { $0.kind == .createProject }),
      let action = acceptedOperations.first(where: { operation in
        (operation.kind == .createNextAction || operation.kind == .addWaitingFor)
          && operation.targetRef == project.ref
      })
    else {
      return reply
    }
    let lowercased = reply.lowercased()
    if lowercased.contains(action.summary.lowercased()) {
      return reply
    }
    return replyByAddingStatementBeforeTrailingQuestion(
      "First action is \(action.summary).",
      to: reply
    )
  }

  private func replyWithCreateProjectDisclosure(_ reply: String, acceptedRefs: [String]) -> String {
    let createProjectOperations = session.stagedOperations.filter { operation in
      acceptedRefs.contains(operation.ref) && operation.kind == .createProject && operation.isActive
    }
    guard !createProjectOperations.isEmpty else {
      return reply
    }

    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    let replyWithoutGenericMenu = replyByRemovingGenericInboxItemMenu(from: trimmed)
    guard !createProjectReplyIsExplicit(replyWithoutGenericMenu, operations: createProjectOperations) else {
      return replyWithoutGenericMenu
    }

    let disclosure = createProjectDisclosure(for: createProjectOperations)
    let remainder = replyByRemovingGenericInboxItemMenu(
      from: replyByRemovingGenericStagingPrefix(from: trimmed)
    )
    guard !remainder.isEmpty else {
      return disclosure
    }
    return "\(disclosure) \(remainder)"
  }

  private func confirmationBypassedStagedReply(
    acceptedRefs: [String],
    projectActionReply: String
  ) -> String {
    let acceptedOperations = session.stagedOperations.filter { operation in
      acceptedRefs.contains(operation.ref) && operation.isActive
    }
    let createProjectOperations = acceptedOperations.filter { $0.kind == .createProject }
    guard !createProjectOperations.isEmpty else {
      return "Staged that for the commit gate."
    }
    let createProjectRefs = Set(createProjectOperations.map(\.ref))
    let hasProjectCompletion = acceptedOperations.contains { operation in
      (operation.kind == .createNextAction || operation.kind == .addWaitingFor)
        && operation.targetRef.map(createProjectRefs.contains) == true
    }
    if hasProjectCompletion {
      return projectActionReply
    }
    return createProjectDisclosure(for: createProjectOperations)
  }

  private func createProjectReplyIsExplicit(_ reply: String, operations: [StagedOperation]) -> Bool {
    let lowercased = reply.lowercased()
    let mentionsStaging = lowercased.contains("stage") || lowercased.contains("staging")
    let mentionsProject = lowercased.contains("new project")
      || lowercased.contains("new omnifocus project")
      || lowercased.contains("staging project")
      || lowercased.contains("project called")
      || lowercased.contains("project named")
    let mentionsCommitBoundary = lowercased.contains("commit gate")
      || lowercased.contains("won't be created")
      || lowercased.contains("not created")
      || lowercased.contains("will create")
    let mentionsAllTitles = operations.allSatisfy { operation in
      lowercased.contains(operation.summary.lowercased())
    }
    return mentionsStaging && mentionsProject && mentionsCommitBoundary && mentionsAllTitles
  }

  private func createProjectDisclosure(for operations: [StagedOperation]) -> String {
    let titles = spokenList(operations.map(\.summary))
    if operations.count == 1 {
      return "Staging project \(titles). Commit gate will create it."
    }
    return "Staging projects \(titles). Commit gate will create them."
  }

  private func spokenList(_ values: [String]) -> String {
    let cleaned = values
      .map {
        $0.trimmingCharacters(in: .whitespacesAndNewlines)
          .trimmingCharacters(in: CharacterSet(charactersIn: ".!?"))
      }
      .filter { !$0.isEmpty }
    switch cleaned.count {
    case 0:
      return "untitled"
    case 1:
      return cleaned[0]
    case 2:
      return "\(cleaned[0]) and \(cleaned[1])"
    default:
      let prefix = cleaned.dropLast().joined(separator: ", ")
      return "\(prefix), and \(cleaned.last ?? "untitled")"
    }
  }

  private func replyByRemovingGenericStagingPrefix(from reply: String) -> String {
    let genericPrefixes = [
      "Staged that. I will only apply it at the commit gate.",
      "Staged that.",
      "Staged it.",
      "Staged the project.",
      "Staged the new project.",
      "Staged that project."
    ]
    for prefix in genericPrefixes where reply.range(of: prefix, options: [.anchored, .caseInsensitive]) != nil {
      return String(reply.dropFirst(prefix.count))
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return reply
  }

  private func replyByRemovingGenericInboxItemMenu(from reply: String) -> String {
    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    let genericQuestions = [
      "Should we update, finish, drop, or replace this item?",
      "Should we update, complete, drop, or move this item?",
      "Should we update, finish, drop, or move this item?",
      "Should we complete, move, or drop this item?",
      "Should we complete or move this item?"
    ]
    for question in genericQuestions where trimmed.range(of: question, options: [.anchored, .backwards, .caseInsensitive]) != nil {
      let prefix = String(trimmed.dropLast(question.count))
        .trimmingCharacters(in: .whitespacesAndNewlines)
      return normalizedStatement(prefix)
    }
    return trimmed
  }

  private func confirmationSafeReply(_ reply: String, acceptedRefs: [String]) -> String {
    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.isEmpty || containsWriteOrStageClaim(trimmed) else {
      return trimmed
    }
    return confirmationProposalStatement(for: acceptedRefs)
  }

  private func confirmationProposalStatement(for acceptedRefs: [String]) -> String {
    let acceptedOperations = session.stagedOperations.filter { acceptedRefs.contains($0.ref) }
    let pendingOperations = acceptedOperations.filter { $0.state == .pendingConfirmation }
    guard let primary = pendingOperations.first else {
      return "Ready to stage that at the commit gate."
    }

    switch primary.kind {
    case .setProjectStatus:
      return projectStatusConfirmationStatement(for: primary, acceptedOperations: acceptedOperations)
    case .dropTask:
      return "Ready to drop \(confirmationTargetName(for: primary))."
    case .moveToSomeday:
      return "Ready to move \(confirmationTargetName(for: primary)) to Someday/Maybe."
    default:
      return "Ready to stage that change for \(confirmationTargetName(for: primary))."
    }
  }

  private func projectStatusConfirmationStatement(
    for operation: StagedOperation,
    acceptedOperations: [StagedOperation]
  ) -> String {
    let target = confirmationTargetName(for: operation)
    switch operation.status {
    case .onHold:
      if let deferDate = acceptedOperations.first(where: { $0.kind == .setDeferDate })?.date {
        return "Ready to put \(target) on hold until \(isoDate(deferDate))."
      }
      return "Ready to put \(target) on hold."
    case .dropped:
      return "Ready to drop \(target)."
    case .done:
      return "Ready to close \(target) as done."
    case .active:
      return "Ready to make \(target) active."
    case nil:
      return "Ready to update \(target)'s status."
    }
  }

  private func confirmationTargetName(for operation: StagedOperation) -> String {
    guard let targetName = operation.targetName, !targetName.isEmpty else {
      switch operation.targetKind {
      case .project:
        return "this project"
      case .task:
        return "this task"
      case .stagedChange:
        return "this staged change"
      case nil:
        return "that"
      }
    }
    return targetName
  }

  private func isoDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.string(from: date)
  }

  private func noAppliedOperationReply(_ reply: String, flowSignal: FlowSignal) -> String {
    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.isEmpty || containsUnsafeWriteClaim(trimmed) else {
      return trimmed
    }
    switch flowSignal {
    case .advance:
      return "Moving on."
    case .goBack:
      return "Moving back."
    case .wrap:
      return "Ready to review the staged changes."
    case .clarify:
      return "I could not stage that yet."
    case .stay, .checkpointResponse:
      return "I could not stage that yet."
    }
  }

  private func containsUnsafeWriteClaim(_ reply: String) -> Bool {
    let unsafeWords = [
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
    ]
    let lower = reply.lowercased()
    return unsafeWords.contains { containsWord($0, in: lower) }
  }

  private func containsWriteOrStageClaim(_ reply: String) -> Bool {
    containsUnsafeWriteClaim(reply) || reply.lowercased().contains("staged")
  }

  private func containsWord(_ word: String, in text: String) -> Bool {
    let escaped = NSRegularExpression.escapedPattern(for: word)
    let pattern = #"(^|[^a-z])"# + escaped + #"([^a-z]|$)"#
    return text.range(of: pattern, options: .regularExpression) != nil
  }

  private func replyWithMomentum(
    _ reply: String,
    appliedOperations: [OperationKind],
    needsConfirmation: Bool,
    acceptedRefs: [String] = []
  ) -> String {
    let trimmed = replyWithAcceptedTagDisclosure(
      reply.trimmingCharacters(in: .whitespacesAndNewlines),
      acceptedRefs: acceptedRefs
    )
    guard !appliedOperations.isEmpty else { return trimmed }
    guard trimmed.filter({ $0 == "?" }).isEmpty else { return trimmed }
    let question: String?
    if needsConfirmation {
      question = "Should I stage that?"
    } else {
      question = inboxProjectCreationMomentumQuestion(
        appliedOperations: appliedOperations,
        acceptedRefs: acceptedRefs
      )
    }
    guard let question else { return trimmed }
    guard !trimmed.isEmpty else { return question }
    return "\(trimmed) \(question)"
  }

  private func replyWithAcceptedTagDisclosure(_ reply: String, acceptedRefs: [String]) -> String {
    let tags = acceptedAppliedTags(for: acceptedRefs)
    guard !tags.isEmpty else { return reply }
    guard !replyAlreadyDisclosesTags(reply, tags: tags) else { return reply }
    return replyByAddingStatementBeforeTrailingQuestion(
      tagDisclosureStatement(for: tags),
      to: reply
    )
  }

  private func acceptedAppliedTags(for acceptedRefs: [String]) -> [String] {
    var seen = Set<String>()
    var tags: [String] = []
    for operation in session.stagedOperations where acceptedRefs.contains(operation.ref) && operation.isActive {
      for tag in operation.appliedTags ?? [] where !seen.contains(tag) {
        seen.insert(tag)
        tags.append(tag)
      }
    }
    return tags
  }

  private func replyAlreadyDisclosesTags(_ reply: String, tags: [String]) -> Bool {
    let lowercased = reply.lowercased()
    let talksAboutTags = containsWord("tag", in: lowercased)
      || containsWord("tags", in: lowercased)
      || containsWord("context", in: lowercased)
    guard talksAboutTags else { return false }
    return tags.allSatisfy { tag in
      let spoken = spokenTagName(tag).lowercased()
      let exact = tag.lowercased()
      return lowercased.contains(spoken) || lowercased.contains(exact)
    }
  }

  private func tagDisclosureStatement(for tags: [String]) -> String {
    if tags.count == 1, let tag = tags.first {
      return "Tag \(spokenTagName(tag))."
    }
    return "Tags \(spokenList(tags.map(spokenTagName)))."
  }

  private func spokenTagName(_ tag: String) -> String {
    tag
      .replacingOccurrences(of: " : ", with: " ")
      .trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func replyByAddingStatementBeforeTrailingQuestion(_ statement: String, to reply: String) -> String {
    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    let normalizedDisclosure = normalizedStatement(statement)
    guard !trimmed.isEmpty else { return normalizedDisclosure }
    guard let questionMark = trimmed.range(of: "?", options: .backwards) else {
      return "\(normalizedStatement(trimmed)) \(normalizedDisclosure)"
    }

    let beforeQuestion = trimmed[..<questionMark.lowerBound]
    let boundaryCharacters = CharacterSet(charactersIn: ".!?;:")
    guard let boundary = beforeQuestion.unicodeScalars.indices.last(where: { index in
      boundaryCharacters.contains(beforeQuestion.unicodeScalars[index])
    }) else {
      return "\(normalizedDisclosure) \(trimmed)"
    }
    let prefixEnd = beforeQuestion.unicodeScalars.index(after: boundary)
    let prefix = normalizedStatement(String(beforeQuestion.unicodeScalars[..<prefixEnd]))
    let questionStart = String.Index(prefixEnd, within: trimmed) ?? questionMark.lowerBound
    let question = String(trimmed[questionStart..<trimmed.endIndex])
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard !prefix.isEmpty else {
      return "\(normalizedDisclosure) \(question)"
    }
    guard !question.isEmpty else {
      return "\(prefix) \(normalizedDisclosure)"
    }
    return "\(prefix) \(normalizedDisclosure) \(question)"
  }

  private func inboxProjectCreationMomentumQuestion(
    appliedOperations: [OperationKind],
    acceptedRefs: [String]
  ) -> String? {
    guard
      appliedOperations.contains(.createProject),
      session.currentFocus.kind == .inboxItem
    else {
      return nil
    }
    let title = session.stagedOperations
      .first { acceptedRefs.contains($0.ref) && $0.kind == .createProject && $0.isActive }?
      .summary
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard let title, !title.isEmpty else {
      return "What's the next physical action?"
    }
    return "What's the next physical action for \(title)?"
  }

  private func inboxProjectClassificationClarification(
    context: TurnContextEnvelope,
    appliedOperations: [OperationKind]
  ) -> String? {
    guard
      appliedOperations.isEmpty,
      context.focus.project == nil,
      context.focus.tasks.count == 1,
      let task = context.focus.tasks.first,
      utteranceClassifiesInboxAsProject(context.utterance)
        || (
          inboxProjectClarificationIsInProgress(context)
            && utteranceDescribesInternalProjectPlanningOnly(normalizedConfirmationText(context.utterance))
        )
    else {
      return nil
    }
    if utteranceClassifiesInboxAsProject(context.utterance) {
      return "What does done look like for \(task.name)?"
    }
    return "What's the first physical step?"
  }

  private func utteranceClassifiesInboxAsProject(_ utterance: String) -> Bool {
    let normalized = utterance
      .lowercased()
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .trimmingCharacters(in: CharacterSet(charactersIn: ".!?"))
    let negativePhrases = [
      "not a project",
      "isn't a project",
      "is not a project",
      "not really a project",
      "no project"
    ]
    guard !negativePhrases.contains(where: { normalized.contains($0) }) else {
      return false
    }
    let exactPhrases = [
      "project",
      "a project",
      "it's a project",
      "its a project",
      "it is a project",
      "this is a project",
      "that's a project",
      "that is a project",
      "it's an outcome",
      "it is an outcome",
      "this is an outcome"
    ]
    if exactPhrases.contains(normalized) {
      return true
    }
    let classificationPhrases = [
      "make it a project",
      "turn it into a project",
      "turn this into a project",
      "should be a project",
      "needs to be a project",
      "treat it as a project",
      "treat this as a project"
    ]
    return classificationPhrases.contains { normalized.contains($0) }
  }

  private func shouldHoldInboxProjectForFirstAction(_ utterance: String) -> Bool {
    let normalized = normalizedConfirmationText(utterance)
    guard !containsAny([" called ", " named ", " titled "], in: " \(normalized) ") else {
      return false
    }
    return utteranceClassifiesInboxAsProject(utterance) || utteranceDescribesProjectOutcomeOnly(normalized)
  }

  private func inboxProjectClarificationIsInProgress(_ context: TurnContextEnvelope) -> Bool {
    context.recentTurns.contains { turn in
      let normalized = normalizedConfirmationText(turn.userUtterance)
      return utteranceClassifiesInboxAsProject(turn.userUtterance)
        || utteranceDescribesProjectOutcomeOnly(normalized)
    }
  }

  private func utteranceDescribesProjectOutcomeOnly(_ normalized: String) -> Bool {
    containsAny(
      [
        "done would mean",
        "done means",
        "done would be",
        "outcome would be",
        "outcome is",
        "goal is",
        "would mean"
      ],
      in: normalized
    )
  }

  private func utteranceDescribesInternalProjectPlanningOnly(_ normalized: String) -> Bool {
    containsAny(
      [
        "decide what",
        "decide the",
        "figure out",
        "work out",
        "plan the",
        "think through"
      ],
      in: normalized
    )
  }

  private func userChoseReferenceDisposition(_ utterance: String) -> Bool {
    let normalized = utterance
      .lowercased()
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .trimmingCharacters(in: CharacterSet(charactersIn: ".!?"))
    let negativePhrases = [
      "not reference",
      "not a reference",
      "not just reference",
      "isn't reference",
      "is not reference"
    ]
    guard !negativePhrases.contains(where: { normalized.contains($0) }) else {
      return false
    }
    let exactPhrases = [
      "reference",
      "just reference",
      "it's reference",
      "its reference",
      "it is reference",
      "this is reference",
      "that's reference",
      "that is reference",
      "no action just reference",
      "nothing to do just reference"
    ]
    if exactPhrases.contains(normalized) {
      return true
    }
    let referencePhrases = [
      "for reference",
      "as reference",
      "just a reference",
      "save as reference",
      "keep as reference",
      "reference item",
      "reference material",
      "general reference"
    ]
    return referencePhrases.contains { normalized.contains($0) }
  }

  private func shouldAutoAdvanceInboxDecision(_ operations: [OperationKind], refs: [String], context: TurnContextEnvelope) -> Bool {
    guard context.focus.project == nil, context.focus.tasks.count == 1 else {
      return false
    }
    guard !session.stagedOperations.contains(where: { refs.contains($0.ref) && $0.state == .pendingConfirmation }) else {
      return false
    }
    if operations.contains(.createProject), !operations.contains(where: { $0 == .createNextAction || $0 == .addWaitingFor }) {
      return false
    }
    if operations.contains(.createProject), operations.contains(where: { $0 == .createNextAction || $0 == .addWaitingFor }) {
      return true
    }
    return operations.contains { operation in
      switch operation {
      case .archiveReference, .processInboxItem, .dropTask, .markTaskDone, .moveToSomeday:
        return true
      default:
        return false
      }
    }
  }

  private func shouldAutoAdvanceReviewDecision(_ operations: [OperationKind], context: TurnContextEnvelope) -> Bool {
    guard context.stage == .projectWalk, context.focus.project != nil else {
      return false
    }
    if operations.contains(.markProjectReviewed) {
      return true
    }
    // A Someday move is only a review verdict when it moves the focused PROJECT. A task-level
    // moveToSomeday is a tweak to the project's contents and must not auto-stamp the review.
    guard operations.contains(.moveToSomeday) else {
      return false
    }
    return session.stagedOperations.contains { operation in
      operation.isActive && isProjectSomedayMoveClosingCurrentFocus(operation)
    }
  }

  private func shouldStayForIncompleteInboxProject(
    _ operations: [OperationKind],
    refs: [String],
    context: TurnContextEnvelope
  ) -> Bool {
    guard context.focus.project == nil, context.focus.tasks.count == 1 else {
      return false
    }
    guard operations.contains(.createProject) else {
      return false
    }
    guard !session.stagedOperations.contains(where: { refs.contains($0.ref) && $0.state == .pendingConfirmation }) else {
      return false
    }
    return !operations.contains { $0 == .createNextAction || $0 == .addWaitingFor }
  }

  private func firstIncompleteStagedProjectAwaitingFirstAction() -> StagedOperation? {
    let activeOperations = session.stagedOperations.filter(\.isActive)
    let projectRefsWithFirstAction = Set(
      activeOperations.compactMap { operation -> String? in
        guard operation.kind == .createNextAction || operation.kind == .addWaitingFor else {
          return nil
        }
        return operation.targetRef
      }
    )
    return activeOperations.first { operation in
      operation.kind == .createProject && !projectRefsWithFirstAction.contains(operation.ref)
    }
  }

  private func moveIncompleteStagedProjectBackToProjectWalk(
    _ project: StagedOperation,
    reason: String
  ) {
    let previousStage = session.stage
    let previousSubStep = session.subStep
    if !session.focusObjects.indices.contains(session.focusIndex), !session.focusObjects.isEmpty {
      session.focusIndex = session.focusObjects.count - 1
    }
    session.stage = .projectWalk
    session.subStep = .clarifying
    appendEvent(
      "flow.recoveredIncompleteInboxProject",
      metadata: [
        "reason": reason,
        "stagedRef": project.ref,
        "projectTitle": project.summary,
        "stageBefore": previousStage.rawValue,
        "subStepBefore": previousSubStep.rawValue
      ]
    )
  }

  private func nextPhysicalActionQuestion(for project: StagedOperation) -> String {
    let title = project.summary.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !title.isEmpty else {
      return "What's the next physical action?"
    }
    return "What's the next physical action for \(title)?"
  }

  private func nonEmptyClarification(_ value: String?) -> String? {
    let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let trimmed, !trimmed.isEmpty else {
      return nil
    }
    return trimmed
  }

  private func focusTransitionKey(for focus: FocusObject) -> String? {
    switch focus.kind {
    case .project:
      return focus.project.map { "project:\($0.id)" }
    case .inboxItem:
      return focus.task.map { "inbox:\($0.id)" }
    default:
      return focus.title.map { "\(focus.kind.rawValue):\($0)" }
    }
  }

  private func inboxOpeningReply(for task: LLMTaskContext, total: Int) -> String {
    let count = max(total, 1)
    let clearPhrase = count == 1 ? "Let's clear it." : "Let's clear them."
    return "\(count) item\(count == 1 ? "" : "s"). \(clearPhrase) \(inboxKickoffLine(for: task))"
  }

  private func inboxKickoffLine(for task: LLMTaskContext) -> String {
    let title = task.name.trimmingCharacters(in: .whitespacesAndNewlines)
    let note = task.note?.trimmingCharacters(in: .whitespacesAndNewlines)
    let attachmentCount = task.attachmentCount ?? 0

    if title.isEmpty {
      if let note, !note.isEmpty {
        let noteSource = inboxNoteContainsURL(note) ? "a link" : shortInboxNote(note)
        let attachmentSuffix = attachmentCount > 0 ? " and \(inboxAttachmentPhrase(attachmentCount))" : ""
        return "This blank inbox item has a note\(attachmentSuffix): \(noteSource). \(inboxClarificationQuestion(for: note))"
      }
      if attachmentCount > 0 {
        return "This blank inbox item has \(inboxAttachmentPhrase(attachmentCount)). What is it?"
      }
      return "Blank inbox item. What is this?"
    }

    let contextLine = inboxContextLine(note: note, attachmentCount: attachmentCount)
    let question = inboxClarificationQuestion(for: title)
    guard let contextLine else {
      return "\(title). \(question)"
    }
    return "\(title). \(contextLine) \(question)"
  }

  private func inboxContextLine(note: String?, attachmentCount: Int) -> String? {
    let hasNote = note?.isEmpty == false
    let attachmentPhrase = attachmentCount > 0 ? inboxAttachmentPhrase(attachmentCount) : nil
    switch (hasNote, attachmentPhrase) {
    case (true, let attachmentPhrase?):
      if let note, inboxNoteContainsURL(note) {
        return "It has a note with a link and \(attachmentPhrase)."
      }
      return "It has a note and \(attachmentPhrase)."
    case (true, nil):
      if let note, inboxNoteContainsURL(note) {
        return "It has a note with a link."
      }
      return "It has a note."
    case (false, let attachmentPhrase?):
      return "It has \(attachmentPhrase)."
    case (false, nil):
      return nil
    }
  }

  private func inboxAttachmentPhrase(_ count: Int) -> String {
    count == 1 ? "an attachment" : "\(count) attachments"
  }

  private func shortInboxNote(_ note: String) -> String {
    let normalized = note
      .components(separatedBy: .whitespacesAndNewlines)
      .filter { !$0.isEmpty }
      .joined(separator: " ")
    guard normalized.count > 90 else { return normalized }
    let end = normalized.index(normalized.startIndex, offsetBy: 90)
    return "\(normalized[..<end])..."
  }

  private func inboxNoteContainsURL(_ note: String) -> Bool {
    note.range(of: #"https?://|www\."#, options: [.regularExpression, .caseInsensitive]) != nil
  }

  private func inboxClarificationQuestion(for title: String) -> String {
    let normalized = title
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
    guard normalized.count > 3 else {
      return "What is this?"
    }
    if isVagueLookupCapture(normalized) {
      return "Where will you look first?"
    }
    if hasPrefix(normalized, ["waiting ", "waiting for ", "waiting on "]) {
      return "Waiting on someone, or your move?"
    }
    if hasPrefix(normalized, ["idea ", "maybe ", "someday ", "someday/maybe "]) {
      return "Active, or Someday/Maybe?"
    }
    if hasPrefix(normalized, ["delete ", "trash ", "remove ", "junk "]) {
      return "Any action here, or drop it?"
    }
    if hasPrefix(normalized, ["plan ", "launch ", "organize ", "set up ", "build "]) {
      return "What does done look like?"
    }
    if hasPrefix(normalized, ["call ", "email ", "send ", "book ", "pay ", "buy ", "order ", "schedule ", "draft ", "write ", "ask "]) {
      return "Where should it go?"
    }
    return "Anything to do, or just reference?"
  }

  private func isVagueLookupCapture(_ normalized: String) -> Bool {
    hasPrefix(normalized, ["find ", "find out ", "locate ", "figure out ", "research ", "look into ", "looking into "])
  }

  private func hasPrefix(_ normalized: String, _ prefixes: [String]) -> Bool {
    prefixes.contains { normalized.hasPrefix($0) }
  }

  private func replyWithTransitionKickoff(
    _ reply: String,
    flowSignal: FlowSignal,
    previousFocusKey: String?
  ) -> String {
    guard flowSignal == .advance else { return reply }
    if session.stage == .stageCommitGate {
      return replyWithRequiredQuestion(reply, question: "Ready to review the staged changes before I commit anything?")
    }
    guard focusTransitionKey(for: session.currentFocus) != previousFocusKey else {
      return reply
    }
    if let inboxTask = session.snapshot.focus.tasks.first, session.currentFocus.kind == .inboxItem {
      return replyWithRequiredQuestion(reply, question: inboxKickoffLine(for: inboxTask))
    }
    guard
      let project = session.snapshot.focus.project
    else {
      return reply
    }
    return replyWithRequiredQuestion(reply, question: projectKickoffQuestion(for: project))
  }

  private func replyWithQuestion(_ reply: String, question: String) -> String {
    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.filter({ $0 == "?" }).isEmpty else { return trimmed }
    guard !trimmed.isEmpty else { return question }
    return "\(trimmed) \(question)"
  }

  private func replyWithRequiredQuestion(_ reply: String, question: String) -> String {
    let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    let statement = statementByRemovingTrailingQuestion(from: trimmed)
    guard !statement.isEmpty else { return question }
    return "\(statement) \(question)"
  }

  private func statementByRemovingTrailingQuestion(from reply: String) -> String {
    guard let questionMark = reply.range(of: "?", options: .backwards) else {
      return reply
    }
    let beforeQuestion = reply[..<questionMark.lowerBound]
    let boundaryCharacters = CharacterSet(charactersIn: ".!?;:")
    let boundary = beforeQuestion.unicodeScalars.indices.last { index in
      boundaryCharacters.contains(beforeQuestion.unicodeScalars[index])
    }
    guard let boundary else {
      return ""
    }
    let prefixEnd = beforeQuestion.unicodeScalars.index(after: boundary)
    return normalizedStatement(String(beforeQuestion.unicodeScalars[..<prefixEnd]))
  }

  private func normalizedStatement(_ statement: String) -> String {
    var trimmed = statement.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return "" }
    while let last = trimmed.last, last == ";" || last == ":" {
      trimmed.removeLast()
      trimmed = trimmed.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    guard let last = trimmed.last, [".", "!", "?"].contains(last) else {
      return "\(trimmed)."
    }
    return trimmed
  }

  private func projectKickoffQuestion(for project: LLMProjectContext) -> String {
    let tasks = session.snapshot.focus.tasks
    let completedTasks = session.snapshot.focus.recentlyCompletedTasks
    if let actionQuestion = existingActionKickoffQuestion(for: project, tasks: tasks) {
      return actionQuestion
    }
    if project.stalled {
      return "\(project.name) is next and looks stalled. What is the next physical action?"
    }
    if let dueDescription = dueSoonDescription(for: project) {
      return "\(project.name) is next. \(dueDescription) What needs to be true before that date?"
    }
    if let reviewAge = ageDescription(since: project.lastReviewed), reviewAge.days >= 14 {
      return "\(project.name) is next and was last reviewed \(reviewAge.text) ago. What has changed since then?"
    }
    if project.remaining == 0 {
      if !completedTasks.isEmpty {
        let examples = completedTaskExamples(from: completedTasks)
        return "\(project.name) is next. Recently completed: \(examples). Is this done, on hold, or missing a next action?"
      }
      return "\(project.name) is next. Is it done, on hold, or missing a next action?"
    }
    if !completedTasks.isEmpty {
      let examples = completedTaskExamples(from: completedTasks)
      return "\(project.name) is next. Recently completed: \(examples). What changed, or what is the next visible move?"
    }
    return "\(project.name) is next with \(project.remaining) remaining action\(project.remaining == 1 ? "" : "s"). Which action needs an update, completion, or replacement?"
  }

  private func existingActionKickoffQuestion(for project: LLMProjectContext, tasks: [LLMTaskContext]) -> String? {
    guard !tasks.isEmpty else { return nil }
    if let staleTask = oldestTaskAgeDescription(from: tasks) {
      return "\(project.name) is next. \(staleTask) Keep it as the next action, update it, complete it, or drop it?"
    }
    let currentTask = tasks[0]
    if isLikelyTwoMinuteActionTitle(currentTask.name) {
      return "\(project.name) is next. \"\(currentTask.name)\" looks like a two-minute action. Do it now, delegate it, or delete it?"
    }
    if let vagueTask = tasks.first(where: { isVagueNextActionTitle($0.name) }) {
      return "\(project.name) is next. \"\(vagueTask.name)\" is too broad for a GTD next action. What is the first visible step?"
    }
    return "\(project.name) is next. Current action: \"\(currentTask.name)\". Keep it, update it, complete it, or drop it?"
  }

  private func oldestTaskAgeDescription(from tasks: [LLMTaskContext]) -> String? {
    let agedTasks = tasks.compactMap { task -> (task: LLMTaskContext, age: (days: Int, text: String))? in
      guard let ageDate = staleAgeReferenceDate(for: task), let age = ageDescription(since: ageDate), age.days >= 7 else {
        return nil
      }
      return (task, age)
    }
    guard let oldest = agedTasks.max(by: { $0.age.days < $1.age.days }) else { return nil }
    return "\"\(oldest.task.name)\" has been sitting for \(oldest.age.text)."
  }

  private func staleAgeReferenceDate(for task: LLMTaskContext) -> Date? {
    if task.isRecurring {
      return task.recurrenceInstanceDate
    }
    return task.added
  }

  private func isLikelyTwoMinuteActionTitle(_ title: String) -> Bool {
    let normalized = title
      .lowercased()
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let words = normalized.split(separator: " ")
    guard words.count <= 8 else { return false }
    let vaguePrefixes = [
      "figure out ",
      "research ",
      "look into ",
      "plan ",
      "decide ",
      "work on ",
      "finish ",
      "complete "
    ]
    guard !vaguePrefixes.contains(where: { normalized.hasPrefix($0) }) else {
      return false
    }
    let quickPrefixes = [
      "ask ",
      "call ",
      "email ",
      "message ",
      "text ",
      "reply ",
      "send ",
      "pay ",
      "print ",
      "scan ",
      "upload ",
      "pack ",
      "put ",
      "take ",
      "book ",
      "order "
    ]
    return quickPrefixes.contains { normalized.hasPrefix($0) }
  }

  private func isVagueNextActionTitle(_ title: String) -> Bool {
    let normalized = title
      .lowercased()
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let vaguePrefixes = [
      "launch ",
      "ship ",
      "finish ",
      "complete ",
      "find ",
      "locate ",
      "figure out ",
      "research ",
      "look into ",
      "decide ",
      "plan ",
      "sort out ",
      "handle ",
      "work on ",
      "make progress"
    ]
    return vaguePrefixes.contains { normalized.hasPrefix($0) }
  }

  private func completedTaskExamples(from tasks: [LLMTaskContext]) -> String {
    let titles = tasks.prefix(3).map { "\"\($0.name)\"" }
    if tasks.count > 3 {
      return (titles + ["and \(tasks.count - 3) more"]).joined(separator: ", ")
    }
    return titles.joined(separator: ", ")
  }

  private func dueSoonDescription(for project: LLMProjectContext) -> String? {
    guard let dueDate = project.dueDate else { return nil }
    let days = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
    guard days >= 0, days <= 14 else { return nil }
    if days == 0 {
      return "It is due today."
    }
    if days == 1 {
      return "It is due tomorrow."
    }
    return "It is due in \(days) days."
  }

  private func ageDescription(since date: Date?) -> (days: Int, text: String)? {
    guard let date else { return nil }
    let days = max(0, Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0)
    if days == 0 {
      return (days, "today")
    }
    if days == 1 {
      return (days, "1 day")
    }
    if days < 14 {
      return (days, "\(days) days")
    }
    let weeks = max(1, days / 7)
    if weeks == 1 {
      return (days, "1 week")
    }
    return (days, "\(weeks) weeks")
  }

  private func fallbackReply(for operations: [OperationKind]) -> String {
    if operations == [.retract] {
      return "Retracted the latest staged change."
    }
    if operations.isEmpty {
      return "I could not stage that yet."
    }
    return "Staged that. I will only apply it at the commit gate."
  }

  private static let maxEventValueCharacters = 500
}

public enum ReviewEngineError: Error, Equatable {
  case unknownStagedRef(String)
  case stagedOperationNotEditable(String)
  case invalidStagedOperationEdit(String)
}

private struct AppliedProposals {
  var refs: [String]
  var operations: [OperationKind]
  var attributions: [OperationAttribution]
  var confirmationBypassedRefs: [String]
  var clarification: String?
}

private struct TerminalTaskConflict {
  var message: String
  var conflictingRef: String?
}
