import Foundation
import PithCore

public protocol ReviewBackend: Sendable {
  var profile: RuntimeProfile { get }
  var sessionID: UUID { get }
  var auditURL: URL? { get }

  func recordEvent(_ name: String, metadata: [String: String]) async throws -> ReviewSnapshot
  func seedConversation(_ seedUtterance: String) async throws -> EngineOutput
  func submitText(_ utterance: String, asrConfidence: Double) async throws -> EngineOutput
  func replaceReviewData(
    focusObjects: [FocusObject],
    availableTags: [OmniFocusTagSnapshot],
    routingDestinations: [RoutingDestinationSnapshot],
    githubRepositories: [GitHubRepositorySnapshot]
  ) async throws -> ReviewSnapshot
  func recordRecoveryTurn(
    userUtterance: String,
    asrConfidence: Double,
    assistantReply: String
  ) async throws -> ReviewSnapshot
  func retract(_ stagedRef: String) async throws -> ReviewSnapshot
  func editStagedOperation(_ stagedRef: String, _ edit: StagedOperationEdit) async throws -> ReviewSnapshot
  func commitStage() async throws -> CommitStageOutput
}
