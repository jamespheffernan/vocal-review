import Foundation

public enum OperationPolicy {
  public static func allowedOperations(for stage: ReviewStage) -> Set<OperationKind> {
    switch stage {
    case .kickoff:
      return []
    case .projectWalk:
      return [
        .captureInbox,
        .archiveReference,
        .createNextAction,
        .processInboxItem,
        .markTaskDone,
        .dropTask,
        .updateTaskTitle,
        .updateProjectTitle,
        .applyTags,
        .setProjectStatus,
        .markProjectReviewed,
        .setDeferDate,
        .setDueDate,
        .addWaitingFor,
        .addNote,
        .moveToSomeday,
        .confirmPending,
        .declinePending,
        .retract
      ]
    case .getClear:
      return [.captureInbox, .archiveReference, .createProject, .createNextAction, .processInboxItem, .markTaskDone, .dropTask, .updateTaskTitle, .updateProjectTitle, .applyTags, .addWaitingFor, .confirmPending, .declinePending, .retract]
    case .stageCommitGate, .close:
      return [.retract]
    }
  }

  public static func requiresConfirmation(_ proposal: OperationProposal) -> Bool {
    switch proposal.op {
    case .setProjectStatus:
      // Closing/dropping a whole project stays deterministically guarded: destructive statuses
      // always confirm regardless of the model's read. Highest blast radius, lowest frequency.
      return proposal.status?.isDestructiveForReview ?? true
    case .dropTask:
      // Model-trusted: a clear "drop this one" stages directly. The model sets needsConfirmation=true
      // only when it judges the directive ambiguous or the user tentative. The commit gate remains
      // the final, independent safety net.
      return proposal.needsConfirmation
    case .moveToSomeday, .activateSomeday:
      // Shelving to / activating from Someday still confirms for now (broader blast radius than a
      // single task drop; can be made model-trusted later alongside its golden-fixture updates).
      return true
    case .createProject,
      .confirmPending,
      .declinePending,
      .createNextAction,
      .processInboxItem,
      .archiveReference,
      .updateTaskTitle,
      .updateProjectTitle,
      .applyTags,
      .markProjectReviewed,
      .setDeferDate,
      .setDueDate,
      .addWaitingFor,
      .addNote:
      return false
    default:
      return proposal.needsConfirmation
    }
  }

  public static func validate(_ proposal: OperationProposal, in context: TurnContextEnvelope) -> OperationValidation {
    guard operationIsAllowed(proposal.op, in: context) else {
      return .invalid("Operation is not legal in \(context.stage.displayName).")
    }
    if let ref = proposal.targetRef, !context.knownRefs.contains(ref) {
      return .clarify("Unknown reference \(ref).")
    }
    if let ref = proposal.destinationRef, !context.knownDestinationRefs.contains(ref) {
      return .clarify("Unknown destination \(ref).")
    }
    if let tagClarification = OperationTagPolicy.validationClarification(for: proposal, in: context) {
      return .clarify(tagClarification)
    }
    switch proposal.op {
    case .confirmPending, .declinePending:
      guard let ref = proposal.targetRef else {
        return .clarify("Pending confirmation decision needs a pending staged ref.")
      }
      guard context.ledgerPendingConfirmation(ref: ref) != nil else {
        return .clarify("Pending confirmation decision must target a pending staged operation.")
      }
    case .retract:
      guard !context.stagedBuffer.isEmpty else {
        return .clarify("Nothing staged to retract.")
      }
      let ref = proposal.targetRef ?? context.stagedBuffer.last?.ref
      if context.ledgerPendingConfirmation(ref: ref) != nil {
        return .clarify("Use declinePending to decline a pending staged operation.")
      }
      if let ref = proposal.targetRef, !context.stagedBuffer.contains(where: { $0.ref == ref }) {
        return .clarify("Retract target must be a staged operation.")
      }
    case .createNextAction:
      guard projectOrStagedProjectTargetIsValid(for: proposal, in: context) else {
        return .clarify("Next action needs a project target.")
      }
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("Next action needs a title.")
      }
    case .createProject:
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("Project needs a name.")
      }
    case .processInboxItem:
      let targetRef = proposal.targetRef ?? context.focus.tasks.first?.ref
      guard context.focus.project == nil, context.focus.tasks.count == 1, context.targetKind(for: targetRef) == .task else {
        return .clarify("Inbox processing needs the inbox item target.")
      }
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("Processed inbox item needs an action title.")
      }
      guard let destinationRef = proposal.destinationRef else {
        return .clarify("Where should this inbox item go?")
      }
      guard let destinationKind = context.destinationKind(for: destinationRef) else {
        return .clarify("Unknown destination \(destinationRef).")
      }
      guard destinationKind == .project || destinationKind == .singleActionList else {
        return .clarify("Inbox task routing needs a project or single-action-list destination.")
      }
    case .archiveReference:
      let targetRef = proposal.targetRef ?? context.focus.tasks.first?.ref
      guard context.focus.project == nil, context.focus.tasks.count == 1, context.targetKind(for: targetRef) == .task else {
        return .clarify("Reference archiving needs the inbox item target.")
      }
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("Reference archiving needs content.")
      }
    case .markTaskDone:
      guard context.targetKind(for: proposal.targetRef) == .task else {
        return .clarify("Task completion needs a task target.")
      }
    case .dropTask:
      guard context.targetKind(for: proposal.targetRef) == .task else {
        return .clarify("Dropping a task needs a task target.")
      }
    case .updateTaskTitle:
      guard context.targetKind(for: proposal.targetRef) == .task else {
        return .clarify("Updating an action needs a task target.")
      }
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("What should the action say now?")
      }
    case .updateProjectTitle:
      guard projectTargetIsValid(for: proposal, in: context) else {
        return .clarify("Updating a project title needs a project target.")
      }
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("What should the project be called?")
      }
    case .applyTags:
      guard context.targetKind(for: proposal.targetRef) == .task || context.targetKind(for: proposal.targetRef) == .project else {
        return .clarify("Tagging needs a task or project target.")
      }
      guard !(proposal.tags ?? []).isEmpty else {
        return .clarify("Which OmniFocus tag should I apply?")
      }
    case .setProjectStatus:
      guard projectTargetIsValid(for: proposal, in: context) else {
        return .clarify("Project status needs a project target.")
      }
      guard proposal.status != nil else {
        return .clarify("Project status operation needs a status.")
      }
    case .markProjectReviewed:
      guard projectTargetIsValid(for: proposal, in: context) else {
        return .clarify("Project review mark needs a project target.")
      }
    case .setDeferDate:
      guard proposal.date != nil else {
        return .clarify("Which defer date should I use?")
      }
    case .setDueDate:
      guard proposal.date != nil else {
        return .clarify("Which due date should I use?")
      }
    case .addWaitingFor:
      guard projectOrStagedProjectTargetIsValid(for: proposal, in: context) else {
        return .clarify("Waiting-for needs a project target.")
      }
      guard (proposal.titleIfPresent ?? proposal.textIfPresent) != nil else {
        return .clarify("Waiting-for needs an action title.")
      }
    case .addNote:
      if let targetRef = proposal.targetRef, context.targetKind(for: targetRef) != .project {
        return .clarify("Project notes need a project target.")
      }
      guard context.focus.project != nil || context.targetKind(for: proposal.targetRef) == .project else {
        return .clarify("Reference notes need a project page.")
      }
      guard (proposal.textIfPresent ?? proposal.titleIfPresent) != nil else {
        return .clarify("What should I add to the reference page?")
      }
    case .moveToSomeday:
      guard projectOrTaskTargetIsValid(for: proposal, in: context) else {
        return .clarify("Someday/Maybe needs a task or project target.")
      }
      break
    default:
      break
    }
    return .valid(requiresConfirmation: requiresConfirmation(proposal))
  }

  private static func operationIsAllowed(_ operation: OperationKind, in context: TurnContextEnvelope) -> Bool {
    if allowedOperations(for: context.stage).contains(operation) {
      return true
    }
    return operation == .createProject
      && context.stage == .projectWalk
      && context.focus.project == nil
      && !context.focus.tasks.isEmpty
  }

  private static func projectTargetIsValid(for proposal: OperationProposal, in context: TurnContextEnvelope) -> Bool {
    if proposal.targetRef == nil {
      return context.focus.project != nil
    }
    return context.targetKind(for: proposal.targetRef) == .project
  }

  private static func projectOrStagedProjectTargetIsValid(for proposal: OperationProposal, in context: TurnContextEnvelope) -> Bool {
    if proposal.targetRef == nil {
      return context.focus.project != nil
    }
    if context.targetKind(for: proposal.targetRef) == .project {
      return true
    }
    return context.stagedOperationKind(for: proposal.targetRef) == .createProject
  }

  private static func projectOrTaskTargetIsValid(for proposal: OperationProposal, in context: TurnContextEnvelope) -> Bool {
    if proposal.targetRef == nil {
      if context.focus.project != nil && !context.focus.tasks.isEmpty {
        return false
      }
      return context.focus.project != nil || context.focus.tasks.count == 1
    }
    let targetKind = context.targetKind(for: proposal.targetRef)
    return targetKind == .project || targetKind == .task
  }

}

public enum OperationTagPolicy {
  public static func validationClarification(for proposal: OperationProposal, in context: TurnContextEnvelope) -> String? {
    let explicitTags = explicitTagCandidates(from: proposal)
    if proposal.op == .addWaitingFor {
      if waitingTagPath(in: context) == nil {
        return "Waiting tag is not in the OmniFocus tag list."
      }
      return nil
    }
    guard !explicitTags.isEmpty else { return nil }
    guard taggableOperations.contains(proposal.op) else {
      return "Tags can only be applied to newly created OmniFocus items."
    }
    for tag in explicitTags where matchingTagPath(for: tag, in: context) == nil {
      return "Tag \(tag) is not in the OmniFocus tag list."
    }
    return nil
  }

  public static func normalizedTags(for proposal: OperationProposal, in context: TurnContextEnvelope) -> [String]? {
    let explicitTags = explicitTagCandidates(from: proposal)
    if proposal.op == .addWaitingFor {
      let tags = waitingTags(from: explicitTags, in: context)
      return tags.isEmpty ? proposal.tags : tags
    }
    if !explicitTags.isEmpty {
      return deduplicated(explicitTags.map { matchingTagPath(for: $0, in: context) ?? $0 })
    }
    let inferred = inferredContextTags(for: proposal, in: context)
    return inferred.isEmpty ? proposal.tags : inferred
  }

  /// Operations whose new title can carry an inferred context tag when the model proposed none.
  private static let contextInferableOperations: Set<OperationKind> = [
    .createNextAction,
    .processInboxItem,
    .captureInbox,
    .updateTaskTitle
  ]

  /// Ordered keyword → tag-name rules. Most specific first so "call" wins over the broad computer
  /// bucket. A rule only fires if the named tag actually exists in the user's OmniFocus tag list.
  private static let contextTagRules: [(keywords: [String], tagName: String)] = [
    (["call ", "phone ", "give them a ring", "ring up"], "Calls"),
    (["text ", "imessage", "send a message", "message her", "message him", "message them"], "Messages"),
    (["buy ", "purchase", "pick up", "pickup", "errand", "go to the store", "drop off"], "Errands"),
    (["read ", "review the", "skim ", "watch "], "Read/Review"),
    ([
      "look online", "online", "research", "google", "search ", "website", "web ",
      "look up", "draft ", "write ", "email", "reply", "spreadsheet", "document",
      "transcribe", "look for", "find a", "find an", "find the", "computer"
    ], "Computer")
  ]

  private static func inferredContextTags(for proposal: OperationProposal, in context: TurnContextEnvelope) -> [String] {
    guard contextInferableOperations.contains(proposal.op) else { return [] }
    let text = [proposal.title, proposal.text]
      .compactMap { $0?.lowercased() }
      .joined(separator: " ")
    guard !text.isEmpty else { return [] }
    for rule in contextTagRules {
      guard rule.keywords.contains(where: { text.contains($0) }) else { continue }
      if let path = matchingTagPath(for: rule.tagName, in: context) {
        return [path]
      }
    }
    return []
  }

  public static func appliedTags(for proposal: OperationProposal, in context: TurnContextEnvelope) -> [String] {
    normalizedTags(for: proposal, in: context) ?? []
  }

  private static let taggableOperations: Set<OperationKind> = [
    .applyTags,
    .captureInbox,
    .createNextAction,
    .createProject,
    .processInboxItem,
    .addWaitingFor,
    .updateTaskTitle
  ]

  private static func explicitTagCandidates(from proposal: OperationProposal) -> [String] {
    deduplicated(
      (proposal.tags ?? [])
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
    )
  }

  private static func matchingTagPath(for candidate: String, in context: TurnContextEnvelope) -> String? {
    if let exact = context.availableTags.first(where: { $0.path == candidate }) {
      return exact.path
    }
    if isWaitingAlias(candidate) {
      return nil
    }
    let nameMatches = context.availableTags.filter { $0.name.caseInsensitiveCompare(candidate) == .orderedSame }
    guard nameMatches.count == 1 else { return nil }
    return nameMatches[0].path
  }

  private static func waitingTagPath(in context: TurnContextEnvelope) -> String? {
    let aliases = waitingAliases
    for alias in aliases {
      if let tag = context.availableTags.first(where: { $0.path.caseInsensitiveCompare(alias) == .orderedSame && isTopLevelTag($0) }) {
        return tag.path
      }
    }

    let rootWaitingTags = context.availableTags.filter { tag in
      isTopLevelTag(tag) && normalizedTagName(tag.name).hasPrefix("waiting")
    }
    guard rootWaitingTags.count == 1 else { return nil }
    return rootWaitingTags[0].path
  }

  private static let waitingAliases = ["Waiting", "Waiting on", "Waiting for", "Waiting-for"]
  private static let waitingSubtypeNames = ["Reply", "Contingency", "Delivery"]

  private static func waitingTags(from candidates: [String], in context: TurnContextEnvelope) -> [String] {
    guard let rootPath = waitingTagPath(in: context) else { return [] }
    let allowedPaths = allowedWaitingTagPaths(rootPath: rootPath, in: context)
    let resolved = candidates
      .compactMap { matchingTagPath(for: $0, in: context) }
      .filter { allowedPaths.contains($0) }
    let subtypes = resolved.filter { $0 != rootPath }
    if !subtypes.isEmpty {
      return deduplicated(subtypes)
    }
    return [rootPath]
  }

  private static func allowedWaitingTagPaths(rootPath: String, in context: TurnContextEnvelope) -> Set<String> {
    let subtypeNames = Set(waitingSubtypeNames.map(normalizedTagName))
    let subtypePaths = context.availableTags
      .filter { tag in
        tag.path.hasPrefix("\(rootPath) : ")
          && subtypeNames.contains(normalizedTagName(tag.name))
      }
      .map(\.path)
    return Set([rootPath] + subtypePaths)
  }

  private static func isWaitingAlias(_ value: String) -> Bool {
    let normalized = normalizedTagName(value)
    return waitingAliases.contains { normalizedTagName($0) == normalized }
  }

  private static func isTopLevelTag(_ tag: OmniFocusTagSnapshot) -> Bool {
    !tag.path.contains(" : ")
  }

  private static func normalizedTagName(_ value: String) -> String {
    value
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .replacingOccurrences(of: "-", with: " ")
      .replacingOccurrences(of: "_", with: " ")
      .lowercased()
  }

  private static func deduplicated(_ values: [String]) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for value in values where !seen.contains(value) {
      seen.insert(value)
      result.append(value)
    }
    return result
  }
}

private extension OperationProposal {
  var titleIfPresent: String? {
    title?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
  }

  var textIfPresent: String? {
    text?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
  }
}

private extension String {
  var nilIfEmpty: String? {
    isEmpty ? nil : self
  }
}

public enum OperationValidation: Equatable, Sendable {
  case valid(requiresConfirmation: Bool)
  case clarify(String)
  case invalid(String)
}
