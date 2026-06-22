import Foundation

public struct OperationNormalizationResult: Equatable, Sendable {
  public var edits: EditExtractionResult
  public var changed: Bool

  public init(edits: EditExtractionResult, changed: Bool) {
    self.edits = edits
    self.changed = changed
  }
}

/// Safe, deterministic tidy for titles Pith creates — fixes casing and whitespace without a
/// dictionary, so proper nouns and acronyms (Manon, Newmarket, TWSBI) are never mangled. Spelling
/// correction is intentionally out of scope here (it needs a spell-checker and risks proper nouns).
public enum TitleTidy {
  public static func tidy(_ raw: String) -> String {
    var value = raw
      .replacingOccurrences(of: "[ \\t\\n\\r]+", with: " ", options: .regularExpression)
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else { return raw }
    if let firstLetter = value.firstIndex(where: { $0.isLetter }) {
      value.replaceSubrange(firstLetter...firstLetter, with: value[firstLetter].uppercased())
    }
    value = value.replacingOccurrences(of: "\\bi\\b", with: "I", options: .regularExpression)
    return value
  }
}

public enum OperationNormalizer {
  public static func normalize(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope,
    stagedRefBase: Int? = nil
  ) -> EditExtractionResult {
    normalizeWithSummary(edits, context: context, stagedRefBase: stagedRefBase).edits
  }

  public static func normalizeWithSummary(
    _ edits: EditExtractionResult,
    context: TurnContextEnvelope,
    stagedRefBase: Int? = nil
  ) -> OperationNormalizationResult {
    let base = stagedRefBase ?? context.stagedBuffer.count
    var operations = edits.operations.map { proposal in
      normalizedMechanicalFields(
        RelativeDateResolver.resolving(proposal, in: context),
        context: context
      )
    }
    operations = deduplicated(operations)
    operations = operations.stableSorted { lhs, rhs in
      operationOrder(lhs.element.op) < operationOrder(rhs.element.op)
    }
    let projectedRefs = projectedStagedRefs(for: operations, stagedRefBase: base)
    operations = wireSameTurnStagedProjectRefs(
      operations,
      projectedRefs: projectedRefs,
      context: context
    )
    operations = wireExistingStagedProjectRefs(
      operations,
      projectedRefs: projectedRefs,
      context: context
    )

    let normalized = EditExtractionResult(
      operations: operations,
      flowSignal: edits.flowSignal,
      clarifyingQuestion: edits.clarifyingQuestion,
      providerCallTraces: edits.providerCallTraces
    )
    return OperationNormalizationResult(edits: normalized, changed: normalized != edits)
  }

  private static func normalizedMechanicalFields(
    _ proposal: OperationProposal,
    context: TurnContextEnvelope
  ) -> OperationProposal {
    var proposal = proposal
    proposal.targetRef = normalizedTargetRef(proposal.targetRef, in: context)
    guard proposal.op != .confirmPending && proposal.op != .declinePending else {
      return proposal
    }
    proposal.destinationRef = normalizedDestinationRef(proposal.destinationRef, in: context)
    proposal.tags = OperationTagPolicy.normalizedTags(for: proposal, in: context)

    switch proposal.op {
    case .archiveReference, .processInboxItem:
      proposal.targetRef = proposal.targetRef ?? context.focus.tasks.first?.ref
    case .createProject:
      if context.focus.project == nil {
        proposal.targetRef = proposal.targetRef ?? context.focus.tasks.first?.ref
      }
    case .createNextAction, .addWaitingFor:
      proposal.targetRef = proposal.targetRef ?? context.focus.project?.ref
    case .setProjectStatus,
      .markProjectReviewed,
      .setDeferDate,
      .setDueDate,
      .addNote,
      .updateProjectTitle:
      proposal.targetRef = proposal.targetRef ?? context.focus.project?.ref
    case .moveToSomeday:
      if proposal.targetRef == nil,
         context.focus.project != nil,
         !context.focus.tasks.isEmpty {
        break
      }
      proposal.targetRef = proposal.targetRef ?? context.focus.project?.ref ?? context.focus.tasks.first?.ref
    default:
      break
    }

    if proposal.op == .addNote {
      proposal.destinationRef = nil
    }
    return proposal
  }

  private static func wireSameTurnStagedProjectRefs(
    _ operations: [OperationProposal],
    projectedRefs: [Int: String],
    context: TurnContextEnvelope
  ) -> [OperationProposal] {
    let sameTurnProjectRefs = operations.indices
      .filter { operations[$0].op == .createProject }
      .compactMap { projectedRefs[$0] }
    guard let latestCreateProjectRef = sameTurnProjectRefs.last else {
      return operations
    }

    return operations.indices.map { index in
      var proposal = operations[index]
      switch proposal.op {
      case .createNextAction, .addWaitingFor:
        if !projectLikeTargetIsValid(proposal.targetRef, in: context) {
          proposal.targetRef = latestCreateProjectRef
        }
      default:
        break
      }
      return proposal
    }
  }

  private static func wireExistingStagedProjectRefs(
    _ operations: [OperationProposal],
    projectedRefs: [Int: String],
    context: TurnContextEnvelope
  ) -> [OperationProposal] {
    guard let stagedProjectRef = context.latestStagedCreateProjectRefForCurrentFocus else {
      return operations
    }
    let sameTurnProjectRefs = Set(
      operations.indices
        .filter { operations[$0].op == .createProject }
        .compactMap { projectedRefs[$0] }
    )

    return operations.map { operation in
      var proposal = operation
      switch proposal.op {
      case .createNextAction, .addWaitingFor:
        if let targetRef = proposal.targetRef,
           sameTurnProjectRefs.contains(targetRef) {
          return proposal
        }
        if !projectLikeTargetIsValid(proposal.targetRef, in: context) {
          proposal.targetRef = stagedProjectRef
        }
      default:
        break
      }
      return proposal
    }
  }

  private static func projectedStagedRefs(
    for operations: [OperationProposal],
    stagedRefBase: Int
  ) -> [Int: String] {
    var refs: [Int: String] = [:]
    var next = stagedRefBase + 1
    for index in operations.indices where operationCreatesStagedRow(operations[index].op) {
      refs[index] = "S\(next)"
      next += 1
    }
    return refs
  }

  private static func normalizedTargetRef(_ ref: String?, in context: TurnContextEnvelope) -> String? {
    guard let ref, !context.knownRefs.contains(ref) else {
      return ref
    }
    return context.localTargetRef(forExternalID: ref) ?? ref
  }

  private static func normalizedDestinationRef(_ ref: String?, in context: TurnContextEnvelope) -> String? {
    guard let ref, !context.knownDestinationRefs.contains(ref) else {
      return ref
    }
    return context.localDestinationRef(forExternalID: ref) ?? ref
  }

  private static func projectLikeTargetIsValid(_ ref: String?, in context: TurnContextEnvelope) -> Bool {
    guard let ref else { return context.focus.project != nil }
    if context.targetKind(for: ref) == .project {
      return true
    }
    return context.stagedOperationKind(for: ref) == .createProject
  }

  private static func deduplicated(_ operations: [OperationProposal]) -> [OperationProposal] {
    var seen = Set<OperationProposalKey>()
    var result: [OperationProposal] = []
    for operation in operations {
      let key = OperationProposalKey(operation)
      guard !seen.contains(key) else { continue }
      seen.insert(key)
      result.append(operation)
    }
    return result
  }

  private static func operationOrder(_ operation: OperationKind) -> Int {
    switch operation {
    case .retract, .confirmPending, .declinePending:
      return 0
    case .createProject:
      return 1
    default:
      return 2
    }
  }

  private static func operationCreatesStagedRow(_ operation: OperationKind) -> Bool {
    operation != .retract && operation != .confirmPending && operation != .declinePending
  }
}

private struct OperationProposalKey: Hashable {
  var op: OperationKind
  var targetRef: String?
  var destinationRef: String?
  var title: String?
  var text: String?
  var date: Date?
  var status: ProjectStatus?
  var tags: [String]

  init(_ proposal: OperationProposal) {
    op = proposal.op
    targetRef = proposal.targetRef
    destinationRef = proposal.destinationRef
    title = proposal.title
    text = proposal.text
    date = proposal.date
    status = proposal.status
    tags = proposal.tags ?? []
  }
}

private extension Array {
  func stableSorted(_ areInIncreasingOrder: ((offset: Int, element: Element), (offset: Int, element: Element)) -> Bool) -> [Element] {
    enumerated()
      .sorted { lhs, rhs in
        if areInIncreasingOrder(lhs, rhs) {
          return true
        }
        if areInIncreasingOrder(rhs, lhs) {
          return false
        }
        return lhs.offset < rhs.offset
      }
      .map(\.element)
  }
}
