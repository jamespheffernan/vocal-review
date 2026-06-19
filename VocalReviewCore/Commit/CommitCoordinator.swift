import Foundation

public protocol OperationApplier: Sendable {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation
}

public struct AppliedOperation: Codable, Equatable, Identifiable, Sendable {
  public var id: UUID
  public var stagedRef: String
  public var sink: String
  public var externalID: String?
  public var verified: Bool
  public var appliedAt: Date

  public init(
    id: UUID = UUID(),
    stagedRef: String,
    sink: String,
    externalID: String?,
    verified: Bool,
    appliedAt: Date = Date()
  ) {
    self.id = id
    self.stagedRef = stagedRef
    self.sink = sink
    self.externalID = externalID
    self.verified = verified
    self.appliedAt = appliedAt
  }
}

public enum CommitCoordinatorEventName: String, Sendable {
  case operationApplyStarted = "commit.operation.applyStarted"
  case stagedDependencyResolved = "commit.operation.stagedDependencyResolved"
  case operationApplied = "commit.operation.applied"
  case operationUnverified = "commit.operation.unverified"
  case operationApplyFailed = "commit.operation.applyFailed"
}

public struct CommitCoordinatorEvent: Sendable {
  public var name: CommitCoordinatorEventName
  public var metadata: [String: String]

  public init(name: CommitCoordinatorEventName, metadata: [String: String]) {
    self.name = name
    self.metadata = metadata
  }
}

public struct CommitCoordinator: Sendable {
  public var applier: any OperationApplier
  public var eventHandler: (@Sendable (CommitCoordinatorEvent) async -> Void)?

  public init(
    applier: any OperationApplier,
    eventHandler: (@Sendable (CommitCoordinatorEvent) async -> Void)? = nil
  ) {
    self.applier = applier
    self.eventHandler = eventHandler
  }

  public func apply(
    _ operations: [StagedOperation],
    previouslyApplied: [AppliedOperation] = []
  ) async throws -> [AppliedOperation] {
    var applied: [AppliedOperation] = []
    var appliedByStagedRef = Dictionary(uniqueKeysWithValues: previouslyApplied.map { ($0.stagedRef, $0) })
    for operation in operations where operation.state == .staged {
      let resolvedOperation = operation.resolvingStagedDependencies(using: appliedByStagedRef)
      if resolvedOperation != operation {
        await record(
          .stagedDependencyResolved,
          operation: resolvedOperation,
          metadata: [
            "targetIDBefore": operation.targetID ?? "",
            "targetIDAfter": resolvedOperation.targetID ?? "",
            "targetKindBefore": operation.targetKind?.rawValue ?? "",
            "targetKindAfter": resolvedOperation.targetKind?.rawValue ?? "",
            "destinationIDBefore": operation.destinationID ?? "",
            "destinationIDAfter": resolvedOperation.destinationID ?? ""
          ]
        )
      }
      await record(.operationApplyStarted, operation: resolvedOperation)
      let result: AppliedOperation
      do {
        result = try await applier.apply(resolvedOperation)
      } catch {
        await record(
          .operationApplyFailed,
          operation: resolvedOperation,
          metadata: ["error": String(describing: error)]
        )
        throw error
      }
      guard result.verified else {
        await record(
          .operationUnverified,
          operation: resolvedOperation,
          metadata: appliedOperationMetadata(result)
        )
        throw CommitError.unverified(operation.ref)
      }
      await record(
        .operationApplied,
        operation: resolvedOperation,
        metadata: appliedOperationMetadata(result)
      )
      applied.append(result)
      appliedByStagedRef[operation.ref] = result
    }
    return applied
  }

  private func record(
    _ name: CommitCoordinatorEventName,
    operation: StagedOperation,
    metadata: [String: String] = [:]
  ) async {
    guard let eventHandler else { return }
    var combined = operation.commitEventMetadata
    for (key, value) in metadata {
      combined[key] = value
    }
    await eventHandler(CommitCoordinatorEvent(name: name, metadata: combined))
  }

  private func appliedOperationMetadata(_ result: AppliedOperation) -> [String: String] {
    [
      "appliedStagedRef": result.stagedRef,
      "sink": result.sink,
      "externalID": result.externalID ?? "",
      "verified": String(result.verified)
    ]
  }
}

public enum CommitError: Error, Equatable {
  case unverified(String)
}

extension CommitError: LocalizedError {
  public var errorDescription: String? {
    switch self {
    case .unverified(let stagedRef):
      return "Staged change \(stagedRef) was sent to OmniFocus, but Vocal Review could not verify the write. Check the item in OmniFocus before retrying commit."
    }
  }
}

private extension StagedOperation {
  var commitEventMetadata: [String: String] {
    [
      "ref": ref,
      "kind": kind.rawValue,
      "targetRef": targetRef ?? "",
      "targetID": targetID ?? "",
      "targetName": targetName ?? "",
      "targetKind": targetKind?.rawValue ?? "",
      "destinationRef": destinationRef ?? "",
      "destinationID": destinationID ?? "",
      "destinationName": destinationName ?? "",
      "destinationKind": destinationKind?.rawValue ?? "",
      "summary": summary
    ]
  }
}

private extension StagedOperation {
  func resolvingStagedDependencies(using appliedByStagedRef: [String: AppliedOperation]) -> StagedOperation {
    var operation = self
    if
      operation.targetID?.isEmpty ?? true,
      let targetRef = operation.targetRef,
      let appliedTargetID = appliedByStagedRef[targetRef]?.externalID,
      !appliedTargetID.isEmpty
    {
      operation.targetID = appliedTargetID
      if operation.targetKind == .stagedChange {
        operation.targetKind = .project
      }
    }
    if
      operation.destinationID?.isEmpty ?? true,
      let destinationRef = operation.destinationRef,
      let appliedDestinationID = appliedByStagedRef[destinationRef]?.externalID,
      !appliedDestinationID.isEmpty
    {
      operation.destinationID = appliedDestinationID
    }
    return operation
  }
}
