import Foundation

public struct ValidationIssue: Codable, Equatable, Sendable {
  public var operationIndex: Int?
  public var operation: OperationKind?
  public var message: String

  public init(
    operationIndex: Int? = nil,
    operation: OperationKind? = nil,
    message: String
  ) {
    self.operationIndex = operationIndex
    self.operation = operation
    self.message = message
  }
}

public struct TurnContextEnvelope: Codable, Equatable, Sendable {
  public var stage: ReviewStage
  public var subStep: ReviewSubStep
  public var progress: ReviewProgress
  public var focus: LLMFocusContext
  public var focusSourceID: String?
  public var focusSourceKind: FocusKind?
  public var availableTags: [OmniFocusTagSnapshot]
  public var routingDestinations: [LLMRoutingDestinationContext]
  public var githubRepositories: [GitHubRepositorySnapshot]
  public var stagedBuffer: [LLMStagedContext]
  public var pendingConfirmations: [LLMPendingConfirmationContext]
  public var recentTurns: [TranscriptTurn]
  public var utterance: String
  public var asrConfidence: Double
  public var reviewDate: Date
  public var reviewDay: String
  public var signals: [ReviewSignal]
  public var validationFeedback: [ValidationIssue]

  public init(
    stage: ReviewStage,
    subStep: ReviewSubStep,
    progress: ReviewProgress,
    focus: LLMFocusContext,
    focusSourceID: String? = nil,
    focusSourceKind: FocusKind? = nil,
    availableTags: [OmniFocusTagSnapshot] = [],
    routingDestinations: [LLMRoutingDestinationContext] = [],
    githubRepositories: [GitHubRepositorySnapshot] = [],
    stagedBuffer: [LLMStagedContext],
    pendingConfirmations: [LLMPendingConfirmationContext]? = nil,
    recentTurns: [TranscriptTurn],
    utterance: String,
    asrConfidence: Double,
    reviewDate: Date = Date(),
    reviewDay: String? = nil,
    signals: [ReviewSignal] = [],
    validationFeedback: [ValidationIssue] = []
  ) {
    self.stage = stage
    self.subStep = subStep
    self.progress = progress
    self.focus = focus
    self.focusSourceID = focusSourceID ?? Self.inferredFocusSourceID(from: focus)
    self.focusSourceKind = focusSourceKind ?? Self.inferredFocusSourceKind(from: focus)
    self.availableTags = availableTags
    self.routingDestinations = routingDestinations
    self.githubRepositories = githubRepositories
    self.stagedBuffer = stagedBuffer
    self.pendingConfirmations = pendingConfirmations ?? stagedBuffer.compactMap(LLMPendingConfirmationContext.init(staged:))
    self.recentTurns = recentTurns
    self.utterance = utterance
    self.asrConfidence = asrConfidence
    self.reviewDate = reviewDate
    self.reviewDay = reviewDay ?? Self.dayName(for: reviewDate)
    self.signals = signals
    self.validationFeedback = validationFeedback
  }

  private enum CodingKeys: String, CodingKey {
    case stage
    case subStep
    case progress
    case focus
    case focusSourceID
    case focusSourceKind
    case availableTags
    case routingDestinations
    case githubRepositories
    case stagedBuffer
    case pendingConfirmations
    case recentTurns
    case utterance
    case asrConfidence
    case reviewDate
    case reviewDay
    case signals
    case validationFeedback
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    stage = try container.decode(ReviewStage.self, forKey: .stage)
    subStep = try container.decode(ReviewSubStep.self, forKey: .subStep)
    progress = try container.decode(ReviewProgress.self, forKey: .progress)
    focus = try container.decode(LLMFocusContext.self, forKey: .focus)
    focusSourceID = try container.decodeIfPresent(String.self, forKey: .focusSourceID)
      ?? Self.inferredFocusSourceID(from: focus)
    focusSourceKind = try container.decodeIfPresent(FocusKind.self, forKey: .focusSourceKind)
      ?? Self.inferredFocusSourceKind(from: focus)
    availableTags = try container.decodeIfPresent([OmniFocusTagSnapshot].self, forKey: .availableTags) ?? []
    routingDestinations = try container.decodeIfPresent([LLMRoutingDestinationContext].self, forKey: .routingDestinations) ?? []
    githubRepositories = try container.decodeIfPresent([GitHubRepositorySnapshot].self, forKey: .githubRepositories) ?? []
    stagedBuffer = try container.decodeIfPresent([LLMStagedContext].self, forKey: .stagedBuffer) ?? []
    pendingConfirmations = try container.decodeIfPresent([LLMPendingConfirmationContext].self, forKey: .pendingConfirmations)
      ?? stagedBuffer.compactMap(LLMPendingConfirmationContext.init(staged:))
    recentTurns = try container.decodeIfPresent([TranscriptTurn].self, forKey: .recentTurns) ?? []
    utterance = try container.decode(String.self, forKey: .utterance)
    asrConfidence = try container.decodeIfPresent(Double.self, forKey: .asrConfidence) ?? 1
    reviewDate = try container.decodeIfPresent(Date.self, forKey: .reviewDate) ?? Date()
    reviewDay = try container.decodeIfPresent(String.self, forKey: .reviewDay) ?? Self.dayName(for: reviewDate)
    signals = try container.decodeIfPresent([ReviewSignal].self, forKey: .signals) ?? []
    validationFeedback = try container.decodeIfPresent([ValidationIssue].self, forKey: .validationFeedback) ?? []
  }

  public var signalLines: [String] {
    signals.map(\.signalLine)
  }

  public func withValidationFeedback(_ issues: [ValidationIssue]) -> TurnContextEnvelope {
    var context = self
    context.validationFeedback = issues
    return context
  }

  public func withLedgerDerivedPendingConfirmations() -> TurnContextEnvelope {
    var context = self
    context.pendingConfirmations = ledgerPendingConfirmations
    return context
  }

  public func pendingConfirmation(ref: String?) -> LLMPendingConfirmationContext? {
    ledgerPendingConfirmation(ref: ref)
  }

  public var ledgerPendingConfirmations: [LLMPendingConfirmationContext] {
    stagedBuffer.compactMap(LLMPendingConfirmationContext.init(staged:))
  }

  public func ledgerPendingConfirmation(ref: String?) -> LLMPendingConfirmationContext? {
    guard let ref else { return nil }
    return ledgerPendingConfirmations.first(where: { $0.ref == ref })
  }

  public var latestStagedCreateProjectRefForCurrentFocus: String? {
    guard let focusSourceID, let focusSourceKind else { return nil }
    return stagedBuffer.last(where: {
      $0.op == .createProject
        && $0.sourceFocusID == focusSourceID
        && $0.sourceFocusKind == focusSourceKind
    })?.ref
  }

  private static func inferredFocusSourceID(from focus: LLMFocusContext) -> String? {
    focus.project?.id ?? focus.tasks.first?.id
  }

  private static func inferredFocusSourceKind(from focus: LLMFocusContext) -> FocusKind? {
    if focus.project != nil {
      return .project
    }
    if !focus.tasks.isEmpty {
      return .inboxItem
    }
    return nil
  }

  private static func dayName(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = .current
    formatter.dateFormat = "EEEE"
    return formatter.string(from: date)
  }

  public var knownRefs: Set<String> {
    var refs = Set<String>()
    if let ref = focus.project?.ref { refs.insert(ref) }
    focus.tasks.forEach { refs.insert($0.ref) }
    stagedBuffer.forEach { refs.insert($0.ref) }
    return refs
  }

  public var knownDestinationRefs: Set<String> {
    Set(routingDestinations.map(\.ref))
  }

  public func localTargetRef(forExternalID externalID: String?) -> String? {
    guard let externalID else { return nil }
    let matches = targetExternalIDPairs.filter { $0.id == externalID }.map(\.ref)
    return matches.count == 1 ? matches[0] : nil
  }

  public func localDestinationRef(forExternalID externalID: String?) -> String? {
    guard let externalID else { return nil }
    let matches = routingDestinations.filter { $0.id == externalID }.map(\.ref)
    return matches.count == 1 ? matches[0] : nil
  }

  public func externalID(for ref: String?) -> String? {
    guard let ref else { return nil }
    if focus.project?.ref == ref {
      return focus.project?.id
    }
    if let task = focus.tasks.first(where: { $0.ref == ref }) {
      return task.id
    }
    return nil
  }

  public func targetName(for ref: String?) -> String? {
    guard let ref else { return nil }
    if focus.project?.ref == ref {
      return focus.project?.name
    }
    if let task = focus.tasks.first(where: { $0.ref == ref }) {
      return task.name
    }
    if let staged = stagedBuffer.first(where: { $0.ref == ref }) {
      return staged.title
    }
    return nil
  }

  public func targetKind(for ref: String?) -> StagedOperationTargetKind? {
    guard let ref else { return nil }
    if focus.project?.ref == ref {
      return .project
    }
    if focus.tasks.contains(where: { $0.ref == ref }) {
      return .task
    }
    if stagedBuffer.contains(where: { $0.ref == ref }) {
      return .stagedChange
    }
    return nil
  }

  public func stagedOperationKind(for ref: String?) -> OperationKind? {
    guard let ref else { return nil }
    return stagedBuffer.first(where: { $0.ref == ref })?.op
  }

  public var latestStagedCreateProjectRef: String? {
    stagedBuffer.last(where: { $0.op == .createProject })?.ref
  }

  public func targetTags(for ref: String?) -> [String]? {
    guard let ref else { return nil }
    if focus.project?.ref == ref {
      let tags = Set(focus.tasks.flatMap(\.tags))
      return tags.isEmpty ? nil : Array(tags).sorted()
    }
    return focus.tasks.first(where: { $0.ref == ref })?.tags
  }

  public func destinationID(for ref: String?) -> String? {
    guard let ref else { return nil }
    return routingDestinations.first(where: { $0.ref == ref })?.id
  }

  public func destinationName(for ref: String?) -> String? {
    guard let ref else { return nil }
    return routingDestinations.first(where: { $0.ref == ref })?.name
  }

  public func destinationKind(for ref: String?) -> RoutingDestinationKind? {
    guard let ref else { return nil }
    return routingDestinations.first(where: { $0.ref == ref })?.kind
  }

  private var targetExternalIDPairs: [(ref: String, id: String)] {
    var pairs: [(ref: String, id: String)] = []
    if let project = focus.project {
      pairs.append((ref: project.ref, id: project.id))
    }
    pairs.append(contentsOf: focus.tasks.map { (ref: $0.ref, id: $0.id) })
    pairs.append(contentsOf: focus.recentlyCompletedTasks.map { (ref: $0.ref, id: $0.id) })
    return pairs
  }
}

public struct ReviewProgress: Codable, Equatable, Sendable {
  public var index: Int
  public var total: Int
  public var reviewed: Int

  public init(index: Int, total: Int, reviewed: Int) {
    self.index = index
    self.total = total
    self.reviewed = reviewed
  }
}

public struct LLMFocusContext: Codable, Equatable, Sendable {
  public var project: LLMProjectContext?
  public var tasks: [LLMTaskContext]
  public var recentlyCompletedTasks: [LLMTaskContext]
  public var obsidianExcerpt: String?

  public init(
    project: LLMProjectContext?,
    tasks: [LLMTaskContext],
    recentlyCompletedTasks: [LLMTaskContext] = [],
    obsidianExcerpt: String?
  ) {
    self.project = project
    self.tasks = tasks
    self.recentlyCompletedTasks = recentlyCompletedTasks
    self.obsidianExcerpt = obsidianExcerpt
  }

  private enum CodingKeys: String, CodingKey {
    case project
    case tasks
    case recentlyCompletedTasks
    case obsidianExcerpt
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    project = try container.decodeIfPresent(LLMProjectContext.self, forKey: .project)
    tasks = try container.decodeIfPresent([LLMTaskContext].self, forKey: .tasks) ?? []
    recentlyCompletedTasks = try container.decodeIfPresent([LLMTaskContext].self, forKey: .recentlyCompletedTasks) ?? []
    obsidianExcerpt = try container.decodeIfPresent(String.self, forKey: .obsidianExcerpt)
  }
}

public struct LLMProjectContext: Codable, Equatable, Sendable {
  public var ref: String
  public var id: String
  public var name: String
  public var folder: String?
  public var status: ProjectStatus
  public var remaining: Int
  public var stalled: Bool
  public var lastReviewed: Date?
  public var nextReview: Date?
  public var added: Date?
  public var modified: Date?
  public var deferDate: Date?
  public var dueDate: Date?
  public var recentlyCompletedTaskCount: Int
}

public struct LLMTaskContext: Codable, Equatable, Sendable {
  public var ref: String
  public var id: String
  public var name: String
  public var flagged: Bool
  public var completed: Bool
  public var tags: [String]
  public var note: String?
  public var attachmentCount: Int?
  public var added: Date?
  public var modified: Date?
  public var deferDate: Date?
  public var dueDate: Date?
  public var completionDate: Date?
  public var recurrenceRule: String?
  public var recurrenceTemplateDate: Date?
  public var recurrenceInstanceDate: Date?

  public init(
    ref: String,
    id: String,
    name: String,
    flagged: Bool,
    completed: Bool = false,
    tags: [String],
    note: String? = nil,
    attachmentCount: Int? = nil,
    added: Date? = nil,
    modified: Date? = nil,
    deferDate: Date? = nil,
    dueDate: Date? = nil,
    completionDate: Date? = nil,
    recurrenceRule: String? = nil,
    recurrenceTemplateDate: Date? = nil,
    recurrenceInstanceDate: Date? = nil
  ) {
    self.ref = ref
    self.id = id
    self.name = name
    self.flagged = flagged
    self.completed = completed
    self.tags = tags
    self.note = note
    self.attachmentCount = attachmentCount
    self.added = added
    self.modified = modified
    self.deferDate = deferDate
    self.dueDate = dueDate
    self.completionDate = completionDate
    self.recurrenceRule = recurrenceRule
    self.recurrenceTemplateDate = recurrenceTemplateDate
    self.recurrenceInstanceDate = recurrenceInstanceDate
  }

  private enum CodingKeys: String, CodingKey {
    case ref
    case id
    case name
    case flagged
    case completed
    case tags
    case note
    case attachmentCount
    case added
    case modified
    case deferDate
    case dueDate
    case completionDate
    case recurrenceRule
    case recurrenceTemplateDate
    case recurrenceInstanceDate
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    ref = try container.decode(String.self, forKey: .ref)
    id = try container.decode(String.self, forKey: .id)
    name = try container.decode(String.self, forKey: .name)
    flagged = try container.decodeIfPresent(Bool.self, forKey: .flagged) ?? false
    completed = try container.decodeIfPresent(Bool.self, forKey: .completed) ?? false
    tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
    note = try container.decodeIfPresent(String.self, forKey: .note)
    attachmentCount = try container.decodeIfPresent(Int.self, forKey: .attachmentCount)
    added = try container.decodeIfPresent(Date.self, forKey: .added)
    modified = try container.decodeIfPresent(Date.self, forKey: .modified)
    deferDate = try container.decodeIfPresent(Date.self, forKey: .deferDate)
    dueDate = try container.decodeIfPresent(Date.self, forKey: .dueDate)
    completionDate = try container.decodeIfPresent(Date.self, forKey: .completionDate)
    recurrenceRule = try container.decodeIfPresent(String.self, forKey: .recurrenceRule)
    recurrenceTemplateDate = try container.decodeIfPresent(Date.self, forKey: .recurrenceTemplateDate)
    recurrenceInstanceDate = try container.decodeIfPresent(Date.self, forKey: .recurrenceInstanceDate)
  }

  public var isRecurring: Bool {
    guard let recurrenceRule else { return false }
    return !recurrenceRule.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
}

public struct LLMRoutingDestinationContext: Codable, Equatable, Sendable {
  public var ref: String
  public var id: String
  public var name: String
  public var kind: RoutingDestinationKind
  public var folder: String?
  public var tags: [String]

  public init(
    ref: String,
    id: String,
    name: String,
    kind: RoutingDestinationKind,
    folder: String? = nil,
    tags: [String] = []
  ) {
    self.ref = ref
    self.id = id
    self.name = name
    self.kind = kind
    self.folder = folder
    self.tags = tags
  }
}

public struct LLMStagedContext: Codable, Equatable, Sendable {
  public var ref: String
  public var op: OperationKind
  public var title: String
  public var state: StagedOperationState
  public var targetKind: StagedOperationTargetKind?
  public var targetID: String?
  public var targetName: String?
  public var sourceFocusID: String?
  public var sourceFocusKind: FocusKind?

  public init(
    ref: String,
    op: OperationKind,
    title: String,
    state: StagedOperationState = .staged,
    targetKind: StagedOperationTargetKind? = nil,
    targetID: String? = nil,
    targetName: String? = nil,
    sourceFocusID: String? = nil,
    sourceFocusKind: FocusKind? = nil
  ) {
    self.ref = ref
    self.op = op
    self.title = title
    self.state = state
    self.targetKind = targetKind
    self.targetID = targetID
    self.targetName = targetName
    self.sourceFocusID = sourceFocusID
    self.sourceFocusKind = sourceFocusKind
  }

  private enum CodingKeys: String, CodingKey {
    case ref
    case op
    case title
    case state
    case targetKind
    case targetID
    case targetName
    case sourceFocusID
    case sourceFocusKind
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    ref = try container.decode(String.self, forKey: .ref)
    op = try container.decode(OperationKind.self, forKey: .op)
    title = try container.decode(String.self, forKey: .title)
    state = try container.decodeIfPresent(StagedOperationState.self, forKey: .state) ?? .staged
    targetKind = try container.decodeIfPresent(StagedOperationTargetKind.self, forKey: .targetKind)
    targetID = try container.decodeIfPresent(String.self, forKey: .targetID)
    targetName = try container.decodeIfPresent(String.self, forKey: .targetName)
    sourceFocusID = try container.decodeIfPresent(String.self, forKey: .sourceFocusID)
    sourceFocusKind = try container.decodeIfPresent(FocusKind.self, forKey: .sourceFocusKind)
  }
}

public struct LLMPendingConfirmationContext: Codable, Equatable, Sendable {
  public var ref: String
  public var op: OperationKind
  public var title: String
  public var summary: String
  public var state: StagedOperationState
  public var targetKind: StagedOperationTargetKind?
  public var targetID: String?
  public var targetName: String?
  public var sourceFocusID: String?
  public var sourceFocusKind: FocusKind?

  public init(
    ref: String,
    op: OperationKind,
    title: String,
    summary: String? = nil,
    state: StagedOperationState = .pendingConfirmation,
    targetKind: StagedOperationTargetKind? = nil,
    targetID: String? = nil,
    targetName: String? = nil,
    sourceFocusID: String? = nil,
    sourceFocusKind: FocusKind? = nil
  ) {
    self.ref = ref
    self.op = op
    self.title = title
    self.summary = summary ?? title
    self.state = state
    self.targetKind = targetKind
    self.targetID = targetID
    self.targetName = targetName
    self.sourceFocusID = sourceFocusID
    self.sourceFocusKind = sourceFocusKind
  }

  private enum CodingKeys: String, CodingKey {
    case ref
    case op
    case title
    case summary
    case state
    case targetKind
    case targetID
    case targetName
    case sourceFocusID
    case sourceFocusKind
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    ref = try container.decode(String.self, forKey: .ref)
    op = try container.decode(OperationKind.self, forKey: .op)
    title = try container.decode(String.self, forKey: .title)
    summary = try container.decodeIfPresent(String.self, forKey: .summary) ?? title
    state = try container.decodeIfPresent(StagedOperationState.self, forKey: .state) ?? .pendingConfirmation
    targetKind = try container.decodeIfPresent(StagedOperationTargetKind.self, forKey: .targetKind)
    targetID = try container.decodeIfPresent(String.self, forKey: .targetID)
    targetName = try container.decodeIfPresent(String.self, forKey: .targetName)
    sourceFocusID = try container.decodeIfPresent(String.self, forKey: .sourceFocusID)
    sourceFocusKind = try container.decodeIfPresent(FocusKind.self, forKey: .sourceFocusKind)
  }

  public init?(staged: LLMStagedContext) {
    guard staged.state == .pendingConfirmation else {
      return nil
    }
    self.init(
      ref: staged.ref,
      op: staged.op,
      title: staged.title,
      summary: staged.title,
      state: staged.state,
      targetKind: staged.targetKind,
      targetID: staged.targetID,
      targetName: staged.targetName,
      sourceFocusID: staged.sourceFocusID,
      sourceFocusKind: staged.sourceFocusKind
    )
  }
}
