import Foundation

public struct ReviewSession: Codable, Equatable, Identifiable, Sendable {
  public var id: UUID
  public var stage: ReviewStage
  public var subStep: ReviewSubStep
  public var focusIndex: Int
  public var focusObjects: [FocusObject]
  public var availableTags: [OmniFocusTagSnapshot]
  public var routingDestinations: [RoutingDestinationSnapshot]
  public var githubRepositories: [GitHubRepositorySnapshot]
  public var stagedOperations: [StagedOperation]
  public var transcript: [TranscriptTurn]
  public var events: [ReviewEvent]
  public var createdAt: Date
  public var updatedAt: Date

  public init(
    id: UUID = UUID(),
    stage: ReviewStage,
    subStep: ReviewSubStep = .awaitingDecision,
    focusIndex: Int = 0,
    focusObjects: [FocusObject],
    availableTags: [OmniFocusTagSnapshot] = [],
    routingDestinations: [RoutingDestinationSnapshot] = [],
    githubRepositories: [GitHubRepositorySnapshot] = [],
    stagedOperations: [StagedOperation] = [],
    transcript: [TranscriptTurn] = [],
    events: [ReviewEvent] = [],
    createdAt: Date = Date(),
    updatedAt: Date = Date()
  ) {
    self.id = id
    self.stage = stage
    self.subStep = subStep
    self.focusIndex = focusIndex
    self.focusObjects = focusObjects
    self.availableTags = availableTags
    self.routingDestinations = routingDestinations
    self.githubRepositories = githubRepositories
    self.stagedOperations = stagedOperations
    self.transcript = transcript
    self.events = events
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }

  private enum CodingKeys: String, CodingKey {
    case id
    case stage
    case subStep
    case focusIndex
    case focusObjects
    case availableTags
    case routingDestinations
    case githubRepositories
    case stagedOperations
    case transcript
    case events
    case createdAt
    case updatedAt
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decode(UUID.self, forKey: .id)
    stage = try container.decode(ReviewStage.self, forKey: .stage)
    subStep = try container.decode(ReviewSubStep.self, forKey: .subStep)
    focusIndex = try container.decode(Int.self, forKey: .focusIndex)
    focusObjects = try container.decode([FocusObject].self, forKey: .focusObjects)
    availableTags = try container.decodeIfPresent([OmniFocusTagSnapshot].self, forKey: .availableTags) ?? []
    routingDestinations = try container.decodeIfPresent([RoutingDestinationSnapshot].self, forKey: .routingDestinations) ?? []
    githubRepositories = try container.decodeIfPresent([GitHubRepositorySnapshot].self, forKey: .githubRepositories) ?? []
    stagedOperations = try container.decode([StagedOperation].self, forKey: .stagedOperations)
    transcript = try container.decode([TranscriptTurn].self, forKey: .transcript)
    events = try container.decodeIfPresent([ReviewEvent].self, forKey: .events) ?? []
    createdAt = try container.decode(Date.self, forKey: .createdAt)
    updatedAt = try container.decode(Date.self, forKey: .updatedAt)
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(id, forKey: .id)
    try container.encode(stage, forKey: .stage)
    try container.encode(subStep, forKey: .subStep)
    try container.encode(focusIndex, forKey: .focusIndex)
    try container.encode(focusObjects, forKey: .focusObjects)
    try container.encode(availableTags, forKey: .availableTags)
    try container.encode(routingDestinations, forKey: .routingDestinations)
    try container.encode(githubRepositories, forKey: .githubRepositories)
    try container.encode(stagedOperations, forKey: .stagedOperations)
    try container.encode(transcript, forKey: .transcript)
    try container.encode(events, forKey: .events)
    try container.encode(createdAt, forKey: .createdAt)
    try container.encode(updatedAt, forKey: .updatedAt)
  }

  public var currentFocus: FocusObject {
    guard focusObjects.indices.contains(focusIndex) else {
      return FocusObject(kind: .none)
    }
    return focusObjects[focusIndex]
  }

  public mutating func recordEvent(
    _ name: String,
    metadata: [String: String] = [:],
    date: Date = Date()
  ) {
    let focus = currentFocus
    events.append(
      ReviewEvent(
        date: date,
        name: name,
        stage: stage,
        subStep: subStep,
        focusIndex: focusIndex,
        focusKind: focus.kind,
        focusID: focus.project?.id ?? focus.task?.id,
        focusTitle: focus.title,
        metadata: metadata
      )
    )
  }

  public var snapshot: ReviewSnapshot {
    let progress = snapshotProgress
    return ReviewSnapshot(
      stage: stage,
      subStep: subStep,
      progress: progress,
      focus: ReferenceResolver.makeFocusContext(for: currentFocus),
      availableTags: availableTags,
      routingDestinations: ReferenceResolver.routingContext(from: routingDestinations),
      githubRepositories: githubRepositories,
      stagedOperations: stagedOperations.filter { $0.state == .staged || $0.state == .pendingConfirmation },
      transcript: transcript,
      recentTurns: Array(transcript.suffix(5))
    )
  }

  private var snapshotProgress: ReviewProgress {
    let total = focusObjects.count
    guard total > 0 else {
      return ReviewProgress(index: 0, total: 0, reviewed: 0)
    }
    let reviewed = min(max(focusIndex, 0), total)
    let index = min(max(focusIndex + 1, 1), total)
    return ReviewProgress(index: index, total: total, reviewed: reviewed)
  }

  public static func previewStageA() -> ReviewSession {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
    func fixtureDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
      DateComponents(calendar: calendar, year: year, month: month, day: day).date ?? Date(timeIntervalSince1970: 0)
    }
    let today = fixtureDate(2026, 6, 14)
    let yesterday = fixtureDate(2026, 6, 13)
    let twoDaysAgo = fixtureDate(2026, 6, 12)
    let lastWeek = fixtureDate(2026, 6, 7)
    let vocalReview = ProjectSnapshot(
      id: "p_91",
      name: "Vocal Review installed-app trust repair",
      folder: "Vocal Review",
      remainingTaskCount: 4,
      stalled: true,
      tasks: [
        TaskSnapshot(
          id: "t_1",
          name: "Verify installed app gets the first coach reply",
          flagged: true,
          tags: ["Tools", "Computer"]
        ),
        TaskSnapshot(id: "t_2", name: "Run focused ReviewEngineTests for commit-gate recovery", tags: ["Tools", "Computer"]),
        TaskSnapshot(id: "t_3", name: "Check right rail shows newest staged changes first", tags: ["Turf Review"]),
        TaskSnapshot(id: "t_4", name: "Call out any installed-bundle drift in the closeout", tags: ["Phone"])
      ],
      recentlyCompletedTasks: [
        TaskSnapshot(
          id: "tc_1",
          name: "Reinstall /Applications/Vocal Review.app from the current build",
          completed: true,
          tags: ["Tools"],
          completionDate: yesterday
        )
      ],
      obsidianExcerpt: "## Pulse Check - 2026-06-14\nInstalled-app proof matters more than repo-only green tests. Watch the first coach reply, cutoffs, commit gate, and right rail."
    )
    let turfReview = ProjectSnapshot(
      id: "p_102",
      name: "Turf Review native queue and Pencil annotations",
      folder: "Turf Review",
      remainingTaskCount: 4,
      stalled: false,
      tasks: [
        TaskSnapshot(id: "t_11", name: "Run simulator queue proof for pending decisions", tags: ["iPad", "Simulator"]),
        TaskSnapshot(id: "t_12", name: "Check Pencil annotation replay on a review item", flagged: true, tags: ["iPad"]),
        TaskSnapshot(id: "t_13", name: "Publish a repo-backed Markdown packet to Turf Review", tags: ["Turf Review", "Computer"]),
        TaskSnapshot(id: "t_14", name: "Confirm native pending tab copies allowed actions", tags: ["Turf Review"])
      ],
      recentlyCompletedTasks: [
        TaskSnapshot(id: "tc_11", name: "Add pending-tab review targets to the backend queue", completed: true, tags: ["Turf Review"], completionDate: twoDaysAgo),
        TaskSnapshot(id: "tc_12", name: "Capture simulator infrastructure blocker", completed: true, tags: ["iPad"], completionDate: yesterday)
      ],
      obsidianExcerpt: "## Pulse Check - 2026-06-14\nTreat simulator proof and physical-iPad proof as separate value. Pencil annotations need queue-visible evidence."
    )
    let careerSourcers = ProjectSnapshot(
      id: "p_117",
      name: "Career and Manon daily sourcer runs",
      folder: "Career Development",
      remainingTaskCount: 4,
      stalled: true,
      tasks: [
        TaskSnapshot(id: "t_21", name: "Run James daily sourcer with since-last-successful scan", tags: ["Career", "Computer"]),
        TaskSnapshot(id: "t_22", name: "Publish strong packet to Turf Review", flagged: true, tags: ["Turf Review"]),
        TaskSnapshot(id: "t_23", name: "Run Manon daily sourcer broad-first", tags: ["Manon", "Computer"]),
        TaskSnapshot(id: "t_24", name: "Archive rejected roles with day-to-day fit notes", tags: ["Career"])
      ],
      recentlyCompletedTasks: [
        TaskSnapshot(id: "tc_21", name: "Refresh founder-operator thesis notes", completed: true, tags: ["Career"], completionDate: lastWeek)
      ],
      obsidianExcerpt: "## Pulse Check - 2026-06-14\nKeep runs incremental and read-only. James fit centers on founder-proximate AI transformation; Manon fit starts with day-to-day work."
    )
    let fmDeepener = ProjectSnapshot(
      id: "p_128",
      name: "FM26 Deepener tactics guide and save checks",
      folder: "FM26 Deepener",
      remainingTaskCount: 5,
      stalled: false,
      tasks: [
        TaskSnapshot(id: "t_31", name: "Refresh tactics.turfterrace.com tunnel proof", tags: ["FM26", "Computer"]),
        TaskSnapshot(id: "t_32", name: "Filter decoded corpus for mid-block examples", tags: ["FM26", "Deep Work"]),
        TaskSnapshot(id: "t_33", name: "Add low-block recommendation notes to Obsidian", tags: ["FM26", "Obsidian"]),
        TaskSnapshot(id: "t_34", name: "Trace suspicious ledger row back to source artifact", flagged: true, tags: ["FM Save"]),
        TaskSnapshot(id: "t_35", name: "Capture Newcastle CB hierarchy update after next match", tags: ["FM Save"])
      ],
      recentlyCompletedTasks: [
        TaskSnapshot(id: "tc_31", name: "Publish current tactical dossier snapshot", completed: true, tags: ["FM26"], completionDate: today)
      ],
      obsidianExcerpt: "## Pulse Check - 2026-06-14\nGood momentum, but the review should separate next actions from research notes and live-save evidence."
    )
    let focusObjects = [
      FocusObject.project(vocalReview),
      FocusObject.project(turfReview),
      FocusObject.project(careerSourcers),
      FocusObject.project(fmDeepener)
    ]
    let availableTags = [
      OmniFocusTagSnapshot(id: "tag_tools", name: "Tools", path: "Tools"),
      OmniFocusTagSnapshot(id: "tag_turf_review", name: "Turf Review", path: "Turf Review"),
      OmniFocusTagSnapshot(id: "tag_career", name: "Career", path: "Career"),
      OmniFocusTagSnapshot(id: "tag_manon", name: "Manon", path: "Manon"),
      OmniFocusTagSnapshot(id: "tag_fm26", name: "FM26", path: "FM26"),
      OmniFocusTagSnapshot(id: "tag_fm_save", name: "FM Save", path: "FM Save"),
      OmniFocusTagSnapshot(id: "tag_ipad", name: "iPad", path: "iPad"),
      OmniFocusTagSnapshot(id: "tag_simulator", name: "Simulator", path: "Simulator"),
      OmniFocusTagSnapshot(id: "tag_obsidian", name: "Obsidian", path: "Obsidian"),
      OmniFocusTagSnapshot(id: "tag_phone", name: "Phone", path: "Phone"),
      OmniFocusTagSnapshot(id: "tag_email", name: "Email", path: "Email"),
      OmniFocusTagSnapshot(id: "tag_computer", name: "Computer", path: "Computer"),
      OmniFocusTagSnapshot(id: "tag_deep_work", name: "Deep Work", path: "Deep Work"),
      OmniFocusTagSnapshot(id: "tag_waiting", name: "Waiting", path: "Waiting"),
      OmniFocusTagSnapshot(id: "tag_agendas", name: "Agendas", path: "Agendas"),
      OmniFocusTagSnapshot(id: "tag_agendas_manon", name: "Manon", path: "Agendas : Manon"),
      OmniFocusTagSnapshot(id: "tag_agendas_turf", name: "Turf Review", path: "Agendas : Turf Review"),
      OmniFocusTagSnapshot(id: "tag_agendas_fm", name: "FM", path: "Agendas : FM")
    ]
    let githubRepositories = [
      GitHubRepositorySnapshot(
        id: "vocal-review",
        name: "Vocal Review",
        path: "/Users/jamesheffernan/GitHub/Vocal Review"
      ),
      GitHubRepositorySnapshot(
        id: "turfterrace-review",
        name: "turfterrace-review",
        path: "/Users/jamesheffernan/GitHub/turfterrace-review"
      ),
      GitHubRepositorySnapshot(
        id: "fm26-deepener",
        name: "FM26 Deepener",
        path: "/Users/jamesheffernan/GitHub/FM26 Deepener"
      )
    ]
    return ReviewSession(
      stage: .projectWalk,
      focusObjects: focusObjects,
      availableTags: availableTags,
      githubRepositories: githubRepositories
    )
  }
}

public struct ReviewEvent: Codable, Equatable, Identifiable, Sendable {
  public var id: UUID
  public var date: Date
  public var name: String
  public var stage: ReviewStage
  public var subStep: ReviewSubStep
  public var focusIndex: Int
  public var focusKind: FocusKind
  public var focusID: String?
  public var focusTitle: String?
  public var metadata: [String: String]

  public init(
    id: UUID = UUID(),
    date: Date = Date(),
    name: String,
    stage: ReviewStage,
    subStep: ReviewSubStep,
    focusIndex: Int,
    focusKind: FocusKind,
    focusID: String? = nil,
    focusTitle: String? = nil,
    metadata: [String: String] = [:]
  ) {
    self.id = id
    self.date = date
    self.name = name
    self.stage = stage
    self.subStep = subStep
    self.focusIndex = focusIndex
    self.focusKind = focusKind
    self.focusID = focusID
    self.focusTitle = focusTitle
    self.metadata = metadata
  }
}

public struct ReviewSnapshot: Equatable, Sendable {
  public var stage: ReviewStage
  public var subStep: ReviewSubStep
  public var progress: ReviewProgress
  public var focus: LLMFocusContext
  public var availableTags: [OmniFocusTagSnapshot]
  public var routingDestinations: [LLMRoutingDestinationContext]
  public var githubRepositories: [GitHubRepositorySnapshot]
  public var stagedOperations: [StagedOperation]
  public var transcript: [TranscriptTurn]
  public var recentTurns: [TranscriptTurn]

  public var progressLabel: String {
    if progress.total == 0 {
      return "\(stage.displayName) - no items"
    }
    if stage == .close, progress.reviewed >= progress.total {
      return "\(stage.displayName) - review complete"
    }
    if stage == .close {
      return "\(stage.displayName) - reviewed \(progress.reviewed) of \(progress.total)"
    }
    return "\(stage.displayName) - project \(progress.index) of \(progress.total)"
  }
}
