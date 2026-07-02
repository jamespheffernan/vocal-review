import Foundation
import PithCore

public struct GoldenEditExemplar: Equatable, Sendable {
  public var fixtureID: String
  public var turnIndex: Int
  public var heldOut: Bool
  public var behaviorTags: [String]
  public var flowSignal: FlowSignal
  public var forbiddenOperations: [OperationKind]
  public var score: Int
  public var utterance: String
  public var renderedJSON: String
}

public enum GoldenEditExemplarSelector {
  public static let maximumCount = 6

  public static func clampedCount(_ count: Int) -> Int {
    min(max(count, 0), maximumCount)
  }

  public static func defaultManifestURL(
    fileManager: FileManager = .default
  ) -> URL {
    URL(fileURLWithPath: fileManager.currentDirectoryPath)
      .appendingPathComponent("Fixtures/golden-opsets/corpus-manifest.json")
  }

  public static func select(
    manifestURL: URL = defaultManifestURL(),
    count: Int,
    fileManager: FileManager = .default
  ) throws -> [GoldenEditExemplar] {
    let limit = clampedCount(count)
    guard limit > 0 else { return [] }

    let manifest = try loadManifest(from: manifestURL)
    // Self. is required: older compilers (CI's Xcode) resolve a bare `candidates` here to the
    // local being declared, not the static method.
    let candidates = try manifest.fixtures.enumerated().flatMap { fixtureIndex, fixture in
      try Self.candidates(
        from: fixture,
        fixtureIndex: fixtureIndex,
        manifestURL: manifestURL,
        fileManager: fileManager
      )
    }.sorted(by: candidateSort)

    var selected: [Candidate] = []
    var usedFixtureIDs: Set<String> = []
    for bucket in selectionBuckets {
      appendFirstCandidate(
        from: candidates,
        to: &selected,
        usedFixtureIDs: &usedFixtureIDs,
        limit: limit,
        where: bucket
      )
    }

    if selected.count < limit {
      let selectedIDs = Set(selected.map(\.id))
      for candidate in candidates
        where selected.count < limit
          && !selectedIDs.contains(candidate.id)
          && !usedFixtureIDs.contains(candidate.exemplar.fixtureID) {
        selected.append(candidate)
        usedFixtureIDs.insert(candidate.exemplar.fixtureID)
      }
    }

    return selected.map(\.exemplar)
  }

  public static func renderPromptSection(_ exemplars: [GoldenEditExemplar]) -> String {
    guard !exemplars.isEmpty else { return "" }
    let blocks = exemplars.enumerated().map { index, exemplar in
      """
      Example \(index + 1): \(exemplar.fixtureID) turn \(exemplar.turnIndex + 1); tags: \(exemplar.behaviorTags.joined(separator: ", "))
      User utterance:
      \(exemplar.utterance)

      Context refs:
      Use P1 for the current project, T1/T2/T3/T4 for visible tasks, D1 for a known destination, and S1 for the latest staged change when present.

      Expected behavior:
      flow=\(exemplar.flowSignal.rawValue); forbiddenOps=\(renderedForbiddenOperations(exemplar.forbiddenOperations))

      Expected JSON:
      \(exemplar.renderedJSON)
      """
    }
    return """
    Golden edit examples (non-held-out):
    \(blocks.joined(separator: "\n\n"))
    """
  }

  private static func loadManifest(from url: URL) throws -> Manifest {
    let data = try Data(contentsOf: url)
    let manifest = try JSONDecoder().decode(Manifest.self, from: data)
    guard !manifest.fixtures.isEmpty else {
      throw GoldenEditExemplarSelectorError.emptyManifest
    }
    return manifest
  }

  private static func candidates(
    from fixture: Fixture,
    fixtureIndex: Int,
    manifestURL: URL,
    fileManager: FileManager
  ) throws -> [Candidate] {
    guard fixture.heldOut != true else { return [] }
    let url = try fixtureURL(for: fixture.path, manifestURL: manifestURL, fileManager: fileManager)
    let turns = try GoldenTurnCase.loadJSONL(from: url)
    return try turns.enumerated().map { turnIndex, turn in
      let score = score(fixture: fixture, turn: turn)
      let exemplar = GoldenEditExemplar(
        fixtureID: fixture.id,
        turnIndex: turnIndex,
        heldOut: fixture.heldOut ?? false,
        behaviorTags: fixture.behaviorTags ?? [],
        flowSignal: turn.expectedFlowSignal,
        forbiddenOperations: turn.forbiddenOperations,
        score: score,
        utterance: turn.utterance,
        renderedJSON: try renderedJSON(for: turn)
      )
      return Candidate(
        id: "\(fixture.id)#\(turnIndex)",
        fixtureIndex: fixtureIndex,
        turnIndex: turnIndex,
        operationCount: turn.expectedOperations.count,
        flowSignal: turn.expectedFlowSignal,
        hasRetract: turn.expectedOperations.contains(.retract),
        utterance: turn.utterance,
        needsConfirmation: turn.expectedOperationAssertions.contains(where: { $0.needsConfirmation == true })
          || !(turn.expectedSnapshot?.pendingConfirmationRefs ?? []).isEmpty,
        exemplar: exemplar
      )
    }
  }

  private static func fixtureURL(
    for path: String,
    manifestURL: URL,
    fileManager: FileManager
  ) throws -> URL {
    let expandedPath = (path as NSString).expandingTildeInPath
    let candidates: [URL]
    if expandedPath.hasPrefix("/") {
      candidates = [URL(fileURLWithPath: expandedPath)]
    } else {
      let cwdURL = URL(fileURLWithPath: fileManager.currentDirectoryPath)
      candidates = [
        cwdURL.appendingPathComponent(expandedPath),
        manifestURL.deletingLastPathComponent().appendingPathComponent(expandedPath)
      ]
    }
    if let found = candidates.first(where: { fileManager.fileExists(atPath: $0.path) }) {
      return found
    }
    throw GoldenEditExemplarSelectorError.missingFixture(path)
  }

  private static func score(fixture: Fixture, turn: GoldenTurnCase) -> Int {
    let tags = Set(fixture.behaviorTags ?? [])
    var value = 0
    value += tags.intersection(["correction", "routing-retarget", "defer-date-retraction"]).count * 8
    value += tags.intersection(["destructive-confirmation", "advance-after-confirmation"]).count * 7
    value += tags.intersection(["multi-action-drop", "completion-followup", "complete-and-waiting", "waiting-subtype"]).count * 6
    value += tags.intersection(["single-action-routing", "project-shape-disambiguation", "clarify-before-routing"]).count * 5
    if turn.expectedOperations.count > 1 {
      value += 5
    }
    if turn.expectedOperations.contains(.retract) {
      value += 8
    }
    if turn.expectedOperationAssertions.contains(where: { $0.needsConfirmation == true })
      || !(turn.expectedSnapshot?.pendingConfirmationRefs ?? []).isEmpty {
      value += 6
    }
    if turn.expectedFlowSignal == .clarify {
      value += 2
    }
    return value
  }

  private static func renderedJSON(for turn: GoldenTurnCase) throws -> String {
    let operations = turn.expectedOperationAssertions.map(operationJSON)
    let result: [String: Any] = [
      "operations": operations,
      "clarifyingQuestion": turn.expectedFlowSignal == .clarify ? (turn.requiredSpokenPhrases.first ?? "") : ""
    ]
    let data = try JSONSerialization.data(withJSONObject: result, options: [.prettyPrinted, .sortedKeys])
    return String(data: data, encoding: .utf8) ?? "{\"operations\":[],\"clarifyingQuestion\":\"\"}"
  }

  private static func operationJSON(_ assertion: ExpectedOperationAssertion) -> [String: Any] {
    [
      "op": assertion.op.rawValue,
      "targetRef": schemaRef(assertion.target),
      "destinationRef": schemaRef(assertion.destination),
      "title": assertion.title ?? "",
      "text": assertion.text ?? "",
      "date": assertion.date ?? "",
      "status": assertion.status?.rawValue ?? "",
      "tags": assertion.tags ?? [],
      "needsConfirmation": assertion.needsConfirmation ?? false,
      "confidence": 1.0
    ]
  }

  private static func schemaRef(_ value: String?) -> String {
    guard let value, !value.isEmpty else { return "" }
    switch value {
    case "currentProject":
      return "P1"
    case "currentTask":
      return "T1"
    case "latestStagedChange":
      return "S1"
    default:
      return value
    }
  }

  private static func candidateSort(_ lhs: Candidate, _ rhs: Candidate) -> Bool {
    if lhs.exemplar.score != rhs.exemplar.score {
      return lhs.exemplar.score > rhs.exemplar.score
    }
    if lhs.fixtureIndex != rhs.fixtureIndex {
      return lhs.fixtureIndex < rhs.fixtureIndex
    }
    return lhs.turnIndex < rhs.turnIndex
  }

  private static let selectionBuckets: [(Candidate) -> Bool] = [
    { $0.hasRetract || $0.hasTag("correction") || $0.hasTag("routing-retarget") },
    { $0.needsConfirmation || $0.hasTag("destructive-confirmation") },
    { $0.operationCount > 1 || $0.hasTag("multi-action-drop") },
    { $0.hasTag("completion-followup") || $0.hasTag("complete-and-waiting") || $0.hasTag("waiting-subtype") },
    { $0.isNoOperationClarification && $0.hasTag("project-shape-disambiguation") && $0.hasInternalPlanningCue },
    { $0.hasTag("single-action-routing") || $0.hasTag("project-shape-disambiguation") },
    { $0.hasTag("defer-date-retraction") }
  ]

  private static func appendFirstCandidate(
    from candidates: [Candidate],
    to selected: inout [Candidate],
    usedFixtureIDs: inout Set<String>,
    limit: Int,
    where predicate: (Candidate) -> Bool
  ) {
    guard selected.count < limit else { return }
    guard let candidate = candidates.first(where: { candidate in
      predicate(candidate) && !usedFixtureIDs.contains(candidate.exemplar.fixtureID)
    }) else {
      return
    }
    selected.append(candidate)
    usedFixtureIDs.insert(candidate.exemplar.fixtureID)
  }

  private struct Manifest: Decodable {
    var fixtures: [Fixture]
  }

  private struct Fixture: Decodable {
    var id: String
    var path: String
    var heldOut: Bool?
    var behaviorTags: [String]?

    private enum CodingKeys: String, CodingKey {
      case id
      case path
      case heldOut = "held_out"
      case behaviorTags = "behavior_tags"
    }
  }

  private struct Candidate {
    var id: String
    var fixtureIndex: Int
    var turnIndex: Int
    var operationCount: Int
    var flowSignal: FlowSignal
    var hasRetract: Bool
    var utterance: String
    var needsConfirmation: Bool
    var exemplar: GoldenEditExemplar

    var isNoOperationClarification: Bool {
      flowSignal == .clarify && operationCount == 0
    }

    var hasInternalPlanningCue: Bool {
      let lowercased = utterance.lowercased()
      return lowercased.contains("decide")
        || lowercased.contains("figure out")
        || lowercased.contains("think through")
        || lowercased.contains("plan ")
    }

    func hasTag(_ tag: String) -> Bool {
      exemplar.behaviorTags.contains(tag)
    }
  }

  private static func renderedForbiddenOperations(_ operations: [OperationKind]) -> String {
    guard !operations.isEmpty else { return "none" }
    return operations.map(\.rawValue).joined(separator: ", ")
  }
}

public enum GoldenEditExemplarSelectorError: Error, Equatable, LocalizedError {
  case emptyManifest
  case missingFixture(String)

  public var errorDescription: String? {
    switch self {
    case .emptyManifest:
      "Golden exemplar manifest has no fixtures."
    case .missingFixture(let path):
      "Golden exemplar fixture does not exist: \(path)"
    }
  }
}
