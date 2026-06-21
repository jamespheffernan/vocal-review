import XCTest
@testable import VocalReviewCore

final class SessionStoreTests: XCTestCase {
  func testJSONSessionStorePersistsSession() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    let store = JSONSessionStore(rootURL: root)
    let session = ReviewSession.previewStageA()

    try await store.save(session)
    let loaded = try await store.load(sessionID: session.id)

    XCTAssertEqual(loaded, session)
  }

  func testJSONSessionStoreWritesMarkdownAuditTrail() async throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    let sessionsRoot = root.appendingPathComponent("Sessions", isDirectory: true)
    let auditsRoot = root.appendingPathComponent("Audits", isDirectory: true)
    let store = JSONSessionStore(rootURL: sessionsRoot, auditRootURL: auditsRoot)
    var session = ReviewSession.previewStageA()
    session.transcript.append(
      TranscriptTurn(
        userUtterance: "Search logs for the installed-app proof.",
        asrConfidence: 0.914,
        assistantReply: "Staged a next action to call Sam.",
        flowSignal: .stay,
        stagedRefs: ["S1"]
      )
    )
    session.stagedOperations.append(
      StagedOperation(
        ref: "S1",
        kind: .createNextAction,
        targetRef: "P1",
        targetID: "p_91",
        targetName: "Vocal Review installed-app trust repair",
        targetKind: .project,
        appliedTags: ["Phone"],
        summary: "Search logs for the installed-app proof.",
        needsConfirmation: false
      )
    )
    session.recordEvent(
      "operation.proposed",
      metadata: [
        "op": "createNextAction",
        "title": "Search logs for the installed-app proof."
      ]
    )
    session.recordEvent(
      "operation.accepted",
      metadata: [
        "stagedRef": "S1",
        "summary": "Search logs for the installed-app proof."
      ]
    )
    session.recordEvent(
      "commit.operation.applied",
      metadata: [
        "appliedStagedRef": "S1",
        "sink": "OmniFocus",
        "externalID": "task-123",
        "verified": "true"
      ]
    )
    session.recordEvent(
      "backend.profile.selected",
      metadata: [
        "profileID": "fixture-offline",
        "displayName": "Fixture Offline",
        "developmentOnly": "false",
        "spokenProviderID": "fixture",
        "spokenModelID": "fixture",
        "editProviderID": "fixture",
        "editModelID": "fixture",
        "promptVersion": "coach-system-prompt-v4",
        "schemaVersion": "submit-turn-v1",
        "timeoutSeconds": "45.0",
        "fallbackPolicy": "none",
        "deterministicPolicyMode": "enabled"
      ]
    )
    session.recordEvent(
      "backend.providerTrace",
      metadata: [
        "profileID": "fixture-offline",
        "providerID": "fixture",
        "component": "submitTurn",
        "modelID": "fixture",
        "promptVersion": "coach-system-prompt-v4",
        "schemaVersion": "submit-turn-v1",
        "latencyMilliseconds": "12.4",
        "outcome": "success",
        "outputCharacters": "38",
        "error": ""
      ]
    )

    try await store.save(session)

    let auditURL = auditsRoot.appendingPathComponent("\(session.id.uuidString).md")
    let audit = try String(contentsOf: auditURL)
    XCTAssertTrue(audit.contains("# Vocal Review Audit"))
    XCTAssertTrue(audit.contains("## Conversation Transcript"))
    XCTAssertTrue(audit.contains("Search logs for the installed-app proof."))
    XCTAssertTrue(audit.contains("Staged a next action to call Sam."))
    XCTAssertTrue(audit.contains("## Decision Ledger"))
    XCTAssertTrue(audit.contains("Correct target"))
    XCTAssertTrue(audit.contains("S1 - Create next action"))
    XCTAssertTrue(audit.contains("## Event Timeline"))
    XCTAssertTrue(audit.contains("## Provider Profile"))
    XCTAssertTrue(audit.contains("fixture-offline"))
    XCTAssertTrue(audit.contains("Spoken brain: `fixture` / `fixture`"))
    XCTAssertTrue(audit.contains("Edit brain: `fixture` / `fixture`"))
    XCTAssertTrue(audit.contains("Deterministic policy: `enabled`"))
    XCTAssertTrue(audit.contains("## Provider Trace Summary"))
    XCTAssertTrue(audit.contains("Trace count: 1"))
    XCTAssertTrue(audit.contains("submitTurn"))
    XCTAssertTrue(audit.contains("operation.proposed"))
    XCTAssertTrue(audit.contains("commit.operation.applied"))
    XCTAssertTrue(audit.contains("verified"))
  }
}
