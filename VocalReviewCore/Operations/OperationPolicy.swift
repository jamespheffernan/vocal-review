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
        .retract
      ]
    case .getClear:
      return [.captureInbox, .archiveReference, .createProject, .createNextAction, .processInboxItem, .markTaskDone, .dropTask, .updateTaskTitle, .updateProjectTitle, .applyTags, .addWaitingFor, .retract]
    case .stageCommitGate, .close:
      return [.retract]
    }
  }

  public static func requiresConfirmation(_ proposal: OperationProposal) -> Bool {
    switch proposal.op {
    case .setProjectStatus:
      return proposal.status?.isDestructiveForReview ?? true
    case .dropTask:
      return true
    case .moveToSomeday, .activateSomeday:
      return true
    case .createProject,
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
    guard proposal.confidence >= 0.6 else {
      return .clarify("Low confidence operation.")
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
    case .retract:
      guard !context.stagedBuffer.isEmpty else {
        return .clarify("Nothing staged to retract.")
      }
      if let ref = proposal.targetRef, !context.stagedBuffer.contains(where: { $0.ref == ref }) {
        return .clarify("Retract target must be a staged operation.")
      }
    case .createNextAction:
      guard projectOrStagedProjectTargetIsValid(for: proposal, in: context) else {
        return .clarify("Next action needs a project target.")
      }
      guard let nextActionText = proposal.titleIfPresent ?? proposal.textIfPresent else {
        return .clarify("Next action needs a title.")
      }
      if replacementLanguage(in: context.utterance) {
        return .clarify("Which existing action should I replace?")
      }
      if proposal.date != nil {
        return .clarify("Should that be a due date or a defer date?")
      }
      if let clarification = vagueLookupClarification(for: nextActionText) {
        return .clarify(clarification)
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
      guard let nextActionText = proposal.titleIfPresent ?? proposal.textIfPresent else {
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
      if proposal.date != nil {
        return .clarify("Should that be a due date or a defer date?")
      }
      if let clarification = vagueLookupClarification(for: nextActionText) {
        return .clarify(clarification)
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
      guard proposal.status != nil else {
        return .clarify("Project status operation needs a status.")
      }
      guard explicitStatusInstruction(for: proposal.status, utterance: context.utterance) else {
        return .clarify("Status changes need an explicit drop, park, hold, done, or activate instruction.")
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
      guard explicitMoveToSomedayInstruction(in: context.utterance) else {
        return .clarify("Moving to Someday/Maybe needs an explicit park, shelve, or someday instruction.")
      }
    default:
      break
    }
    return .valid(requiresConfirmation: requiresConfirmation(proposal))
  }

  private static func explicitStatusInstruction(for status: ProjectStatus?, utterance: String) -> Bool {
    guard let status else { return false }
    let lowercased = utterance.lowercased()
    switch status {
    case .active:
      return containsAny(["active", "activate", "reactivate", "restart", "resume"], in: lowercased)
    case .onHold:
      return containsAny(["on hold", "hold", "pause", "paused", "park", "not now", "until "], in: lowercased)
    case .dropped:
      return containsAny(["drop", "dropped", "delete", "remove", "get rid", "abandon", "not important", "no longer"], in: lowercased)
    case .done:
      return containsAny(["done", "complete", "completed", "finished", "ship", "shipped"], in: lowercased)
    }
  }

  private static func explicitMoveToSomedayInstruction(in utterance: String) -> Bool {
    containsAny(["someday", "maybe", "park", "shelve", "not now"], in: utterance.lowercased())
  }

  private static func containsAny(_ needles: [String], in haystack: String) -> Bool {
    needles.contains { haystack.contains($0) }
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

  private static func vagueLookupClarification(for text: String) -> String? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let lowercased = trimmed.lowercased()
    let concreteLookupMarkers = [
      " in contacts",
      " in address book",
      " in email",
      " in gmail",
      " in messages",
      " on google",
      " from ",
      " ask ",
      " search ",
      " google "
    ]
    if concreteLookupMarkers.contains(where: { lowercased.contains($0) }) {
      return nil
    }
    if containsAny([" on ", " at "], in: lowercased)
      && containsAny([" website", " site"], in: lowercased) {
      return nil
    }

    let vaguePrefixes = ["find ", "finding ", "locate ", "locating "]
    if let prefix = vaguePrefixes.first(where: { lowercased.hasPrefix($0) }) {
      let subject = String(trimmed.dropFirst(prefix.count))
        .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
      guard !subject.isEmpty else {
        return "Where will you look first?"
      }
      return "Where will you look first for \(subject)?"
    }

    let weakInvestigationPrefixes = [
      "look into ",
      "looking into ",
      "investigate ",
      "investigating ",
      "research ",
      "researching ",
      "explore ",
      "exploring "
    ]
    guard let prefix = weakInvestigationPrefixes.first(where: { lowercased.hasPrefix($0) }) else {
      return nil
    }
    let subject = String(trimmed.dropFirst(prefix.count))
      .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    guard !subject.isEmpty else {
      return "What is the next concrete action?"
    }
    return "What is the next concrete action for \(subject)?"
  }

  private static func replacementLanguage(in utterance: String) -> Bool {
    let lowercased = utterance.lowercased()
    return [
      " instead",
      "replace ",
      "replacing ",
      "rename ",
      "make it ",
      "make that "
    ].contains { lowercased.contains($0) }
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

  public static func appliedTags(for proposal: OperationProposal, in context: TurnContextEnvelope) -> [String] {
    let explicitTags = explicitTagCandidates(from: proposal)
    if proposal.op == .addWaitingFor {
      return waitingTags(from: explicitTags, in: context)
    }
    if !explicitTags.isEmpty {
      return deduplicated(explicitTags.compactMap { matchingTagPath(for: $0, in: context) })
    }
    guard proposal.op == .createNextAction || proposal.op == .processInboxItem else { return [] }
    return inferredTags(for: proposal, in: context)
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

  private static func inferredTags(for proposal: OperationProposal, in context: TurnContextEnvelope) -> [String] {
    let text = (proposal.title ?? proposal.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else { return [] }
    let lowercased = text.lowercased()
    let agendaPrefixes = ["ask ", "talk to ", "tell ", "discuss with ", "review with ", "meet with "]
    if agendaPrefixes.contains(where: { lowercased.hasPrefix($0) }), let agendaTag = agendaTagPath(in: context, matching: text) {
      return [agendaTag]
    }
    if lowercased.hasPrefix("call "), let phone = exactTagPath("Phone", in: context) {
      return [phone]
    }
    if lowercased.hasPrefix("email ") || lowercased.hasPrefix("send "), let email = exactTagPath("Email", in: context) {
      return [email]
    }
    if lowercased.hasPrefix("search ") || lowercased.hasPrefix("look up "), let computer = exactTagPath("Computer", in: context) {
      return [computer]
    }
    return []
  }

  private static func agendaTagPath(in context: TurnContextEnvelope, matching text: String) -> String? {
    let lowercased = text.lowercased()
    return context.availableTags
      .filter { $0.path.hasPrefix("Agendas : ") }
      .first { tag in lowercased.contains(tag.name.lowercased()) }?
      .path
  }

  private static func exactTagPath(_ path: String, in context: TurnContextEnvelope) -> String? {
    context.availableTags.first { $0.path == path }?.path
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
