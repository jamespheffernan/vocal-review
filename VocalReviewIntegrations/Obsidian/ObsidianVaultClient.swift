import Foundation
import VocalReviewCore

public enum SomedayScope: String, Codable, Sendable {
  case general
  case kitchenLux

  public var displayName: String {
    switch self {
    case .general: "general"
    case .kitchenLux: "KitchenLux"
    }
  }
}

public protocol ObsidianClient: Sendable {
  func appendPulseCheck(projectID: String, projectNote: String?, markdown: String) async throws -> URL
  func createReferenceNote(title: String, ofID: String?, note: String?) async throws -> URL
  func createSomedayNote(scope: SomedayScope, title: String, ofID: String?, note: String?) async throws -> URL
  func projectExcerpt(projectID: String, projectNote: String?, maxCharacters: Int) async throws -> String?
}

public extension ObsidianClient {
  func appendPulseCheck(projectID: String, markdown: String) async throws -> URL {
    try await appendPulseCheck(projectID: projectID, projectNote: nil, markdown: markdown)
  }

  func projectExcerpt(projectID: String, maxCharacters: Int) async throws -> String? {
    try await projectExcerpt(projectID: projectID, projectNote: nil, maxCharacters: maxCharacters)
  }
}

public struct ObsidianVaultClient: ObsidianClient {
  public let vaultURL: URL

  public init(vaultURL: URL) {
    self.vaultURL = vaultURL
  }

  public func appendPulseCheck(projectID: String, projectNote: String? = nil, markdown: String) async throws -> URL {
    let noteURL = try findProjectNote(projectID: projectID, projectNote: projectNote)
    let existing = try String(contentsOf: noteURL, encoding: .utf8)
    let day = Self.dayFormatter.string(from: Date())
    let body = markdown.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !body.isEmpty else {
      throw ObsidianVaultError.emptyContent
    }
    let section = "\n\n## Pulse Check — \(day)\n\n\(body)\n"
    try (existing + section).write(to: noteURL, atomically: true, encoding: .utf8)
    let saved = try String(contentsOf: noteURL, encoding: .utf8)
    guard saved.contains("## Pulse Check — \(day)") && saved.contains(body) else {
      throw ObsidianVaultError.writeNotVerified(noteURL)
    }
    return noteURL
  }

  public func createReferenceNote(title: String, ofID: String?, note: String?) async throws -> URL {
    let directory = vaultURL.appendingPathComponent("Reference Inbox")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

    if let ofID, let existing = try findReferenceNote(in: directory, ofID: ofID) {
      return existing
    }

    let fileURL = uniqueFileURL(in: directory, title: title)
    let body = referenceFrontmatter(ofID: ofID, note: note) + "\n# \(title)\n"
    try body.write(to: fileURL, atomically: true, encoding: .utf8)
    let saved = try String(contentsOf: fileURL, encoding: .utf8)
    guard saved.contains("# \(title)") else {
      throw ObsidianVaultError.writeNotVerified(fileURL)
    }
    return fileURL
  }

  public func createSomedayNote(scope: SomedayScope, title: String, ofID: String?, note: String?) async throws -> URL {
    let directory = scope == .kitchenLux
      ? vaultURL.appendingPathComponent("Someday-Maybe/KitchenLux")
      : vaultURL.appendingPathComponent("Someday-Maybe")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

    if let ofID, let existing = try findSomedayNote(in: directory, ofID: ofID) {
      return existing
    }

    let fileURL = uniqueFileURL(in: directory, title: title)
    let body = frontmatter(scope: scope, ofID: ofID, note: note) + "\n# \(title)\n"
    try body.write(to: fileURL, atomically: true, encoding: .utf8)
    let saved = try String(contentsOf: fileURL, encoding: .utf8)
    guard saved.contains("# \(title)") else {
      throw ObsidianVaultError.writeNotVerified(fileURL)
    }
    return fileURL
  }

  public func projectExcerpt(projectID: String, projectNote: String? = nil, maxCharacters: Int = 1200) async throws -> String? {
    let noteURL = try findProjectNote(projectID: projectID, projectNote: projectNote)
    let text = try String(contentsOf: noteURL, encoding: .utf8)
    let excerpt = Self.excerpt(from: text, maxCharacters: maxCharacters)
    return excerpt.isEmpty ? nil : excerpt
  }

  private func frontmatter(scope: SomedayScope, ofID: String?, note: String?) -> String {
    switch scope {
    case .general:
      return """
      ---
      base: '[[Someday-Maybe.base]]'
      omnifocus-project-id: \(Self.yamlScalar(ofID ?? ""))
      status: dropped status
      omnifocus_link: \(Self.yamlScalar(ofID.map { "omnifocus:///task/\($0)" } ?? ""))
      ---
      """
    case .kitchenLux:
      return """
      ---
      base: "[[KitchenLux Someday-Maybe.base]]"
      OF-ID: \(Self.yamlScalar(ofID ?? ""))
      Status: dropped status
      Note: \(Self.yamlScalar(note ?? ""))
      OmniFocus Link: \(Self.yamlScalar(ofID.map { "omnifocus:///task/\($0)" } ?? ""))
      Last edit: \(ISO8601DateFormatter().string(from: Date()))
      Sync Hash: ""
      ---
      """
    }
  }

  private func referenceFrontmatter(ofID: String?, note: String?) -> String {
    """
    ---
    base: '[[Reference Inbox.base]]'
    source: "OmniFocus Inbox"
    omnifocus-task-id: \(Self.yamlScalar(ofID ?? ""))
    omnifocus_link: \(Self.yamlScalar(ofID.map { "omnifocus:///task/\($0)" } ?? ""))
    Note: \(Self.yamlScalar(note ?? ""))
    Last edit: \(ISO8601DateFormatter().string(from: Date()))
    ---
    """
  }

  private static func safeFilename(_ title: String) -> String {
    title
      .replacingOccurrences(of: "/", with: "-")
      .replacingOccurrences(of: ":", with: "-")
      .trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private func findProjectNote(projectID: String, projectNote: String?) throws -> URL {
    if let noteURL = Self.projectNoteURL(from: projectNote, vaultURL: vaultURL),
       FileManager.default.fileExists(atPath: noteURL.path) {
      return noteURL
    }

    guard let enumerator = FileManager.default.enumerator(
      at: vaultURL,
      includingPropertiesForKeys: [.isRegularFileKey],
      options: [.skipsHiddenFiles]
    ) else {
      throw ObsidianVaultError.vaultNotReadable(vaultURL)
    }

    for case let fileURL as URL in enumerator where fileURL.pathExtension == "md" {
      let values = try fileURL.resourceValues(forKeys: [.isRegularFileKey])
      guard values.isRegularFile == true else { continue }
      let text = try String(contentsOf: fileURL, encoding: .utf8)
      if Self.frontmatter(text, containsProjectID: projectID)
        || fileURL.deletingPathExtension().lastPathComponent.hasSuffix("-- \(projectID)") {
        return fileURL
      }
    }

    throw ObsidianVaultError.projectNoteNotFound(projectID)
  }

  private func findSomedayNote(in directory: URL, ofID: String) throws -> URL? {
    guard FileManager.default.fileExists(atPath: directory.path) else { return nil }
    guard let enumerator = FileManager.default.enumerator(
      at: directory,
      includingPropertiesForKeys: [.isRegularFileKey],
      options: [.skipsHiddenFiles]
    ) else {
      throw ObsidianVaultError.vaultNotReadable(directory)
    }

    for case let fileURL as URL in enumerator where fileURL.pathExtension == "md" {
      let values = try fileURL.resourceValues(forKeys: [.isRegularFileKey])
      guard values.isRegularFile == true else { continue }
      let text = try String(contentsOf: fileURL, encoding: .utf8)
      if Self.frontmatter(text, containsProjectID: ofID) {
        return fileURL
      }
    }
    return nil
  }

  private func findReferenceNote(in directory: URL, ofID: String) throws -> URL? {
    guard FileManager.default.fileExists(atPath: directory.path) else { return nil }
    guard let enumerator = FileManager.default.enumerator(
      at: directory,
      includingPropertiesForKeys: [.isRegularFileKey],
      options: [.skipsHiddenFiles]
    ) else {
      throw ObsidianVaultError.vaultNotReadable(directory)
    }

    for case let fileURL as URL in enumerator where fileURL.pathExtension == "md" {
      let values = try fileURL.resourceValues(forKeys: [.isRegularFileKey])
      guard values.isRegularFile == true else { continue }
      let text = try String(contentsOf: fileURL, encoding: .utf8)
      if Self.frontmatter(text, containsProjectID: ofID) {
        return fileURL
      }
    }
    return nil
  }

  private func uniqueFileURL(in directory: URL, title: String) -> URL {
    let base = Self.safeFilename(title).isEmpty ? "Untitled" : Self.safeFilename(title)
    var candidate = directory.appendingPathComponent(base).appendingPathExtension("md")
    var index = 2
    while FileManager.default.fileExists(atPath: candidate.path) {
      candidate = directory.appendingPathComponent("\(base) \(index)").appendingPathExtension("md")
      index += 1
    }
    return candidate
  }

  private static func frontmatter(_ text: String, containsProjectID projectID: String) -> Bool {
    let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
    guard lines.first == "---" else { return false }
    for line in lines.dropFirst() {
      if line == "---" { break }
      let normalized = line.trimmingCharacters(in: .whitespaces)
      if normalized.hasPrefix("omnifocus-project-id:")
        || normalized.hasPrefix("OF-ID:")
        || normalized.hasPrefix("omnifocus-task-id:")
        || normalized.hasPrefix("of_id:")
        || normalized.hasPrefix("omnifocus_link:") {
        return normalized.contains(projectID)
      }
    }
    return false
  }

  private static func excerpt(from text: String, maxCharacters: Int) -> String {
    let body = stripFrontmatter(text)
    let pulseMarker = "## Pulse Check"
    let excerptSource: String
    if let latestPulseRange = body.range(of: pulseMarker, options: [.backwards]) {
      excerptSource = String(body[latestPulseRange.lowerBound...])
    } else {
      excerptSource = body
    }

    let trimmed = excerptSource.trimmingCharacters(in: .whitespacesAndNewlines)
    guard maxCharacters > 0, trimmed.count > maxCharacters else {
      return trimmed
    }
    let end = trimmed.index(trimmed.startIndex, offsetBy: maxCharacters)
    return String(trimmed[..<end]).trimmingCharacters(in: .whitespacesAndNewlines) + "..."
  }

  private static func stripFrontmatter(_ text: String) -> String {
    guard text.hasPrefix("---") else { return text }
    let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
    guard lines.first == "---" else { return text }
    var bodyStartLine: Int?
    for (index, line) in lines.dropFirst().enumerated() where line == "---" {
      bodyStartLine = index + 2
      break
    }
    guard let bodyStartLine, lines.indices.contains(bodyStartLine) else { return text }
    return lines[bodyStartLine...].joined(separator: "\n")
  }

  public static func projectNoteURL(from projectNote: String?, vaultURL: URL) -> URL? {
    guard let token = projectNoteURLToken(from: projectNote),
          let components = URLComponents(string: token) else {
      return nil
    }
    let queryItems = components.queryItems ?? []
    if let path = queryItems.first(where: { $0.name == "path" })?.value,
       !path.isEmpty {
      return URL(fileURLWithPath: path)
    }
    if let file = queryItems.first(where: { $0.name == "file" })?.value,
       !file.isEmpty {
      return vaultURL.appendingPathComponent(file)
    }
    return nil
  }

  private static func projectNoteURLToken(from projectNote: String?) -> String? {
    guard let projectNote else { return nil }
    let tokens = projectNote.components(separatedBy: .whitespacesAndNewlines)
    return tokens
      .first { $0.hasPrefix("obsidian://open") }?
      .trimmingCharacters(in: CharacterSet(charactersIn: "<>\"'"))
  }

  private static func yamlScalar(_ value: String) -> String {
    let escaped = value.replacingOccurrences(of: "\"", with: "\\\"")
    return "\"\(escaped)\""
  }

  private static let dayFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter
  }()
}

public enum ObsidianVaultLocator {
  public static func defaultVaultURL(
    environment: [String: String] = ProcessInfo.processInfo.environment,
    fileManager: FileManager = .default
  ) -> URL? {
    if let override = environment["VOCAL_REVIEW_OBSIDIAN_VAULT"], !override.isEmpty {
      return URL(fileURLWithPath: (override as NSString).expandingTildeInPath)
    }

    let home = fileManager.homeDirectoryForCurrentUser
    let candidates = [
      home.appendingPathComponent("Obsidian"),
      home.appendingPathComponent("Obsidian/Notes"),
      home.appendingPathComponent("Library/Mobile Documents/iCloud~md~obsidian/Documents")
    ]
    return candidates.first { candidate in
      fileManager.fileExists(atPath: candidate.appendingPathComponent(".obsidian").path)
        || fileManager.fileExists(atPath: candidate.appendingPathComponent("Someday-Maybe").path)
    }
  }
}

public actor ReviewOperationContextStore {
  private var projectsByID: [String: ProjectSnapshot]

  public init(projects: [ProjectSnapshot] = []) {
    self.projectsByID = Dictionary(uniqueKeysWithValues: projects.map { ($0.id, $0) })
  }

  public func replaceProjects(_ projects: [ProjectSnapshot]) {
    projectsByID = Dictionary(uniqueKeysWithValues: projects.map { ($0.id, $0) })
  }

  public func project(id: String?) -> ProjectSnapshot? {
    guard let id else { return nil }
    return projectsByID[id]
  }
}

public struct ReviewOperationApplier: OperationApplier {
  private let omniFocus: any OperationApplier
  private let obsidian: (any ObsidianClient)?
  private let contextStore: ReviewOperationContextStore?

  public init(
    omniFocus: any OperationApplier,
    obsidian: (any ObsidianClient)?,
    contextStore: ReviewOperationContextStore? = nil
  ) {
    self.omniFocus = omniFocus
    self.obsidian = obsidian
    self.contextStore = contextStore
  }

  public func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    switch operation.kind {
    case .archiveReference:
      return try await archiveReference(operation)
    case .addNote:
      return try await appendPulseCheck(operation)
    case .moveToSomeday:
      return try await moveToSomeday(operation)
    default:
      return try await omniFocus.apply(operation)
    }
  }

  private func archiveReference(_ operation: StagedOperation) async throws -> AppliedOperation {
    let client = try requireObsidian()
    let taskID = try requireTaskTargetID(operation)
    let title = operation.summary
    let noteURL = try await client.createReferenceNote(
      title: title,
      ofID: taskID,
      note: operation.text
    )

    var dropOperation = operation
    dropOperation.kind = .dropTask
    dropOperation.summary = "Dropped after archiving to Obsidian reference"
    let omniResult = try await omniFocus.apply(dropOperation)
    guard omniResult.verified else {
      throw ReviewOperationApplierError.omniFocusDropUnverified(operation.ref)
    }

    return AppliedOperation(
      stagedRef: operation.ref,
      sink: "Obsidian + OmniFocus",
      externalID: "\(noteURL.path)|\(omniResult.externalID ?? taskID)",
      verified: true
    )
  }

  private func appendPulseCheck(_ operation: StagedOperation) async throws -> AppliedOperation {
    let client = try requireObsidian()
    let projectID = try requireProjectTargetID(operation)
    let project = await contextStore?.project(id: projectID)
    let note = operation.text ?? operation.summary
    let noteURL = try await client.appendPulseCheck(
      projectID: projectID,
      projectNote: project?.omnifocusNote,
      markdown: note
    )
    return AppliedOperation(
      stagedRef: operation.ref,
      sink: "Obsidian",
      externalID: noteURL.path,
      verified: true
    )
  }

  private func moveToSomeday(_ operation: StagedOperation) async throws -> AppliedOperation {
    let client = try requireObsidian()
    let targetID: String
    let project: ProjectSnapshot?
    switch operation.targetKind {
    case nil, .project:
      targetID = try requireProjectTargetID(operation)
      project = await contextStore?.project(id: targetID)
    case .task:
      targetID = try requireTaskTargetID(operation)
      project = nil
    case .stagedChange:
      throw ReviewOperationApplierError.projectTargetRequired(operation.ref)
    }
    let scope = project.map(ObsidianRouter.somedayScope)
      ?? ObsidianRouter.somedayScope(
        name: operation.targetName ?? operation.summary,
        folder: nil,
        tags: operation.targetTags ?? []
      )
    let title = project?.name ?? operation.targetName ?? operation.summary
    let note = operation.text ?? operation.summary
    let noteURL = try await client.createSomedayNote(
      scope: scope,
      title: title,
      ofID: targetID,
      note: note
    )

    var dropOperation = operation
    if operation.targetKind == .task {
      dropOperation.kind = .dropTask
      dropOperation.status = nil
    } else {
      dropOperation.kind = .setProjectStatus
      dropOperation.status = .dropped
    }
    dropOperation.summary = "Dropped after shelving to \(scope.displayName) Someday/Maybe"
    let omniResult = try await omniFocus.apply(dropOperation)
    guard omniResult.verified else {
      throw ReviewOperationApplierError.omniFocusDropUnverified(operation.ref)
    }

    return AppliedOperation(
      stagedRef: operation.ref,
      sink: "Obsidian + OmniFocus",
      externalID: "\(noteURL.path)|\(omniResult.externalID ?? targetID)",
      verified: true
    )
  }

  private func requireObsidian() throws -> any ObsidianClient {
    guard let obsidian else {
      throw ReviewOperationApplierError.obsidianUnavailable
    }
    return obsidian
  }

  private func requireProjectTargetID(_ operation: StagedOperation) throws -> String {
    guard operation.targetKind == nil || operation.targetKind == .project else {
      throw ReviewOperationApplierError.projectTargetRequired(operation.ref)
    }
    guard let targetID = operation.targetID, !targetID.isEmpty else {
      throw ReviewOperationApplierError.missingProjectID(operation.ref)
    }
    return targetID
  }

  private func requireTaskTargetID(_ operation: StagedOperation) throws -> String {
    guard operation.targetKind == nil || operation.targetKind == .task else {
      throw ReviewOperationApplierError.taskTargetRequired(operation.ref)
    }
    guard let targetID = operation.targetID, !targetID.isEmpty else {
      throw ReviewOperationApplierError.missingTaskID(operation.ref)
    }
    return targetID
  }
}

public enum ObsidianVaultError: Error {
  case vaultNotReadable(URL)
  case projectNoteNotFound(String)
  case emptyContent
  case writeNotVerified(URL)
}

public enum ReviewOperationApplierError: Error {
  case obsidianUnavailable
  case missingProjectID(String)
  case missingTaskID(String)
  case projectTargetRequired(String)
  case taskTargetRequired(String)
  case omniFocusDropUnverified(String)
}

extension ObsidianVaultError: LocalizedError {
  public var errorDescription: String? {
    switch self {
    case .vaultNotReadable(let url):
      "Obsidian vault is not readable: \(url.path)"
    case .projectNoteNotFound(let projectID):
      "No Obsidian project note found for OmniFocus project \(projectID)."
    case .emptyContent:
      "Obsidian note content was empty."
    case .writeNotVerified(let url):
      "Obsidian write could not be verified: \(url.path)"
    }
  }
}

extension ReviewOperationApplierError: LocalizedError {
  public var errorDescription: String? {
    switch self {
    case .obsidianUnavailable:
      "Obsidian vault is not configured. Set VOCAL_REVIEW_OBSIDIAN_VAULT or make ~/Obsidian available."
    case .missingProjectID(let ref):
      "Staged change \(ref) is missing an OmniFocus project ID."
    case .missingTaskID(let ref):
      "Staged change \(ref) is missing an OmniFocus task ID."
    case .projectTargetRequired(let ref):
      "Staged change \(ref) needs to target a project for the Obsidian write."
    case .taskTargetRequired(let ref):
      "Staged change \(ref) needs to target an inbox task for the Obsidian reference write."
    case .omniFocusDropUnverified(let ref):
      "Staged change \(ref) wrote to Obsidian, but the OmniFocus drop could not be verified."
    }
  }
}
