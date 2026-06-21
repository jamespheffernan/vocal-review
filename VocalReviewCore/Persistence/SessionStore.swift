import Foundation

public protocol SessionStore: Sendable {
  func save(_ session: ReviewSession) async throws
  func load(sessionID: UUID) async throws -> ReviewSession?
}

public actor InMemorySessionStore: SessionStore {
  private var sessions: [UUID: ReviewSession]

  public init(session: ReviewSession? = nil) {
    if let session {
      sessions = [session.id: session]
    } else {
      sessions = [:]
    }
  }

  public func save(_ session: ReviewSession) async throws {
    sessions[session.id] = session
  }

  public func load(sessionID: UUID) async throws -> ReviewSession? {
    sessions[sessionID]
  }
}

public actor JSONSessionStore: SessionStore {
  private let rootURL: URL
  private let auditExporter: SessionAuditExporter?
  private let encoder = JSONEncoder()
  private let decoder = JSONDecoder()

  public static var defaultRootURL: URL {
    let applicationSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    return applicationSupport
      .appendingPathComponent("Vocal Review", isDirectory: true)
      .appendingPathComponent("Sessions", isDirectory: true)
  }

  public static var defaultAuditRootURL: URL {
    defaultRootURL
      .deletingLastPathComponent()
      .appendingPathComponent("Audits", isDirectory: true)
  }

  public static func defaultAuditURL(for sessionID: UUID) -> URL {
    defaultAuditRootURL.appendingPathComponent("\(sessionID.uuidString).md")
  }

  public init(rootURL: URL, auditRootURL: URL? = nil) {
    self.rootURL = rootURL
    let resolvedAuditRoot = auditRootURL ?? Self.auditRootURL(for: rootURL)
    auditExporter = SessionAuditExporter(rootURL: resolvedAuditRoot)
    encoder.dateEncodingStrategy = .deferredToDate
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    decoder.dateDecodingStrategy = .deferredToDate
  }

  public func save(_ session: ReviewSession) async throws {
    try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
    let data = try encoder.encode(session)
    try data.write(to: url(for: session.id), options: [.atomic])
    try auditExporter?.export(session)
  }

  public func load(sessionID: UUID) async throws -> ReviewSession? {
    let target = url(for: sessionID)
    guard FileManager.default.fileExists(atPath: target.path) else { return nil }
    let data = try Data(contentsOf: target)
    return try decoder.decode(ReviewSession.self, from: data)
  }

  private func url(for id: UUID) -> URL {
    rootURL.appendingPathComponent("\(id.uuidString).json")
  }

  private static func auditRootURL(for sessionRootURL: URL) -> URL {
    if sessionRootURL.lastPathComponent == "Sessions" {
      return sessionRootURL
        .deletingLastPathComponent()
        .appendingPathComponent("Audits", isDirectory: true)
    }
    return sessionRootURL.appendingPathComponent("Audits", isDirectory: true)
  }
}

public struct SessionAuditExporter: Sendable {
  public let rootURL: URL

  public init(rootURL: URL) {
    self.rootURL = rootURL
  }

  public func url(for sessionID: UUID) -> URL {
    rootURL.appendingPathComponent("\(sessionID.uuidString).md")
  }

  @discardableResult
  public func export(_ session: ReviewSession) throws -> URL {
    try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
    let target = url(for: session.id)
    try render(session).write(to: target, atomically: true, encoding: .utf8)
    return target
  }

  public func render(_ session: ReviewSession) -> String {
    var lines: [String] = []
    lines.append("# Vocal Review Audit")
    lines.append("")
    lines.append("- Session: `\(session.id.uuidString)`")
    lines.append("- Created: \(format(session.createdAt))")
    lines.append("- Updated: \(format(session.updatedAt))")
    lines.append("- Stage: \(session.stage.displayName)")
    lines.append("- Step: \(session.subStep.displayName)")
    lines.append("- Progress: \(session.snapshot.progressLabel)")
    lines.append("- Current focus: \(inline(session.currentFocus.title ?? "none"))")
    lines.append("")
    lines.append("> Audit note: staged edits are not written to OmniFocus or Obsidian until the commit gate records verified commit events.")
    lines.append("")
    appendConversation(to: &lines, session: session)
    appendDecisionLedger(to: &lines, session: session)
    appendProviderProfileSummary(to: &lines, session: session)
    appendProviderTraceSummary(to: &lines, session: session)
    appendEventTimeline(to: &lines, session: session)
    return lines.joined(separator: "\n") + "\n"
  }

  private func appendConversation(to lines: inout [String], session: ReviewSession) {
    lines.append("## Conversation Transcript")
    lines.append("")
    guard !session.transcript.isEmpty else {
      lines.append("No conversation turns recorded yet.")
      lines.append("")
      return
    }

    for (index, turn) in session.transcript.enumerated() {
      lines.append("### Turn \(index + 1)")
      lines.append("")
      lines.append("- Time: \(format(turn.date))")
      lines.append("- Flow: `\(turn.flowSignal.rawValue)`")
      lines.append("- ASR confidence: \(formatConfidence(turn.asrConfidence))")
      lines.append("- Staged refs: \(turn.stagedRefs.isEmpty ? "none" : turn.stagedRefs.map { "`\($0)`" }.joined(separator: ", "))")
      lines.append("")
      lines.append("**User**")
      lines.append("")
      lines.append(fenced(turn.userUtterance.isEmpty ? "[session opening]" : turn.userUtterance))
      lines.append("")
      lines.append("**Coach**")
      lines.append("")
      lines.append(fenced(turn.assistantReply))
      lines.append("")
    }
  }

  private func appendDecisionLedger(to lines: inout [String], session: ReviewSession) {
    lines.append("## Decision Ledger")
    lines.append("")
    guard !session.stagedOperations.isEmpty else {
      lines.append("No staged operations recorded yet.")
      lines.append("")
      return
    }

    for operation in session.stagedOperations {
      lines.append("### \(operation.ref) - \(operation.kind.displayName)")
      lines.append("")
      lines.append("- [ ] Correct target")
      lines.append("- [ ] Correct operation")
      lines.append("- [ ] Correct text, date, tags, and destination")
      lines.append("- [ ] Safe to commit")
      lines.append("")
      lines.append("- State: `\(operation.state.rawValue)`")
      lines.append("- Needs confirmation: \(operation.needsConfirmation ? "yes" : "no")")
      lines.append("- Confidence: \(formatConfidence(operation.confidence))")
      lines.append("- Created: \(format(operation.createdAt))")
      lines.append("- Summary: \(inline(operation.summary))")
      for row in operation.exactDetailRows {
        lines.append("- \(row.label): \(inline(row.value))")
      }
      lines.append("")
    }
  }

  private func appendProviderProfileSummary(to lines: inout [String], session: ReviewSession) {
    lines.append("## Provider Profile")
    lines.append("")
    guard let event = session.events.last(where: { $0.name == "backend.profile.selected" }) else {
      lines.append("No backend provider profile recorded yet.")
      lines.append("")
      return
    }

    let metadata = event.metadata
    lines.append("- Profile: `\(metadata["profileID"] ?? "unknown")`")
    lines.append("- Display name: \(inline(metadata["displayName"] ?? "unknown"))")
    lines.append("- Development only: `\(metadata["developmentOnly"] ?? "unknown")`")
    lines.append("- Spoken brain: `\(metadata["spokenProviderID"] ?? "unknown")` / `\(emptyAsNone(metadata["spokenModelID"]))`")
    lines.append("- Edit brain: `\(metadata["editProviderID"] ?? "unknown")` / `\(emptyAsNone(metadata["editModelID"]))`")
    lines.append("- Transcription: `\(emptyAsNone(metadata["transcriptionProviderID"]))`")
    lines.append("- Synthesis: `\(emptyAsNone(metadata["synthesisProviderID"]))`")
    lines.append("- Turn mode: `\(emptyAsNone(metadata["turnModeID"]))`")
    lines.append("- Prompt version: `\(metadata["promptVersion"] ?? "unknown")`")
    lines.append("- Schema version: `\(metadata["schemaVersion"] ?? "unknown")`")
    lines.append("- Timeout: `\(emptyAsNone(metadata["timeoutSeconds"]))` seconds")
    lines.append("- Fallback policy: `\(emptyAsNone(metadata["fallbackPolicy"]))`")
    lines.append("- Deterministic policy: `\(emptyAsNone(metadata["deterministicPolicyMode"]))`")
    lines.append("")
  }

  private func appendProviderTraceSummary(to lines: inout [String], session: ReviewSession) {
    lines.append("## Provider Trace Summary")
    lines.append("")
    let traces = session.events.filter { $0.name == "backend.providerTrace" }
    guard !traces.isEmpty else {
      lines.append("No provider traces recorded yet.")
      lines.append("")
      return
    }

    let failureCount = traces.filter { $0.metadata["outcome"] == "failure" }.count
    let fallbackCount = traces.filter { event in
      event.metadata["fallback"]?.isEmpty == false
        || event.metadata["fallbackFrom"]?.isEmpty == false
        || event.metadata["fallbackTo"]?.isEmpty == false
    }.count
    let latencies = traces.compactMap { Double($0.metadata["latencyMilliseconds"] ?? "") }
    let totalLatency = latencies.reduce(0, +)
    let averageLatency = latencies.isEmpty ? 0 : totalLatency / Double(latencies.count)

    lines.append("- Trace count: \(traces.count)")
    lines.append("- Failure count: \(failureCount)")
    lines.append("- Fallback count: \(fallbackCount)")
    lines.append("- Total latency: \(String(format: "%.1f", totalLatency)) ms")
    lines.append("- Average latency: \(String(format: "%.1f", averageLatency)) ms")
    lines.append("")
    lines.append("| Component | Provider | Model | Policy | Outcome | Status | Class | Latency | Output | Error |")
    lines.append("| --- | --- | --- | --- | --- | ---: | --- | ---: | ---: | --- |")
    for event in traces {
      let metadata = event.metadata
      lines.append(
        "| `\(metadata["component"] ?? "unknown")` | `\(metadata["providerID"] ?? "unknown")` | `\(emptyAsNone(metadata["modelID"]))` | `\(emptyAsNone(metadata["requestPolicyID"]))` | `\(metadata["outcome"] ?? "unknown")` | \(emptyAsNone(metadata["statusCode"])) | `\(emptyAsNone(metadata["errorClass"]))` | \(metadata["latencyMilliseconds"] ?? "") ms | \(metadata["outputCharacters"] ?? "") | \(inline(emptyAsNone(metadata["error"]))) |"
      )
    }
    lines.append("")
  }

  private func appendEventTimeline(to lines: inout [String], session: ReviewSession) {
    lines.append("## Event Timeline")
    lines.append("")
    guard !session.events.isEmpty else {
      lines.append("No events recorded yet.")
      lines.append("")
      return
    }

    for (index, event) in session.events.enumerated() {
      lines.append("### Event \(index + 1) - `\(event.name)`")
      lines.append("")
      lines.append("- Time: \(format(event.date))")
      lines.append("- Stage: \(event.stage.displayName)")
      lines.append("- Step: \(event.subStep.displayName)")
      lines.append("- Focus: \(inline(event.focusTitle ?? event.focusID ?? "none"))")
      if event.metadata.isEmpty {
        lines.append("- Metadata: none")
      } else {
        lines.append("- Metadata:")
        for key in event.metadata.keys.sorted() {
          lines.append("  - `\(key)`: \(inline(event.metadata[key] ?? ""))")
        }
      }
      lines.append("")
    }
  }

  private func format(_ date: Date) -> String {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter.string(from: date)
  }

  private func formatConfidence(_ confidence: Double) -> String {
    String(format: "%.3f", confidence)
  }

  private func emptyAsNone(_ value: String?) -> String {
    guard let value, !value.isEmpty else { return "none" }
    return value
  }

  private func inline(_ value: String) -> String {
    value
      .replacingOccurrences(of: "\n", with: " ")
      .trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func fenced(_ value: String) -> String {
    let fence = value.contains("```") ? "````" : "```"
    return "\(fence)\n\(value)\n\(fence)"
  }
}
