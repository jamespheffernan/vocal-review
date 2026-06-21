import Foundation

public enum VoiceState: Sendable, Equatable {
  case idle
  case listening
  case thinking
  case speaking
}

public struct SpeechCorrection: Sendable, Equatable {
  public var original: String
  public var replacement: String

  public init(original: String, replacement: String) {
    self.original = original
    self.replacement = replacement
  }

  public var auditSummary: String {
    "\(original)->\(replacement)"
  }
}

public struct SpeechTurn: Sendable, Equatable {
  public var transcript: String
  public var confidence: Double
  public var corrections: [SpeechCorrection]

  public init(transcript: String, confidence: Double, corrections: [SpeechCorrection] = []) {
    self.transcript = transcript
    self.confidence = confidence
    self.corrections = corrections
  }
}

public protocol SpeechTranscriber: Sendable {
  func start() async throws
  func stop() async throws -> SpeechTurn
  func cancel() async
}

public protocol TrailingSilenceDetecting: Sendable {
  func waitForTrailingSilence(_ seconds: TimeInterval) async throws
}

public protocol SpeechSynthesizing: Sendable {
  func speak(_ text: String) async throws
  func cancel() async
}

public protocol TurnController: Sendable {
  func start() async throws
  func finish() async throws -> SpeechTurn
  func cancel() async
}

public protocol TrailingSilenceAwareTurnController: TurnController {
  func waitForTrailingSilence(_ seconds: TimeInterval) async throws
}
