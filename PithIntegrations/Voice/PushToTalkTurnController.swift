import Foundation

public struct PushToTalkTurnController: TrailingSilenceAwareTurnController {
  private let transcriber: any SpeechTranscriber

  public init(transcriber: any SpeechTranscriber) {
    self.transcriber = transcriber
  }

  public func start() async throws {
    try await transcriber.start()
  }

  public func finish() async throws -> SpeechTurn {
    try await transcriber.stop()
  }

  public func waitForTrailingSilence(_ seconds: TimeInterval) async throws {
    guard let detector = transcriber as? any TrailingSilenceDetecting else {
      throw PushToTalkTurnControllerError.trailingSilenceDetectionUnavailable
    }
    try await detector.waitForTrailingSilence(seconds)
  }

  public func cancel() async {
    await transcriber.cancel()
  }
}

public enum PushToTalkTurnControllerError: LocalizedError, Equatable {
  case trailingSilenceDetectionUnavailable

  public var errorDescription: String? {
    switch self {
    case .trailingSilenceDetectionUnavailable:
      "Trailing silence detection is unavailable for this voice transcriber."
    }
  }
}
