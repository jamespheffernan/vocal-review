import Foundation
import VocalReviewIntegrations

public struct VoiceProviderFactory: Sendable {
  public init() {}

  public func makeTurnControllerProvider(profile: RuntimeProfile) throws -> (() -> any TurnController)? {
    guard let providerID = profile.voice.transcriptionProviderID else {
      return nil
    }
    let turnModeID = profile.voice.turnModeID ?? TurnModeID.pushToTalk
    guard turnModeID == TurnModeID.pushToTalk else {
      throw VoiceProviderFactoryError.unsupportedTurnMode(turnModeID)
    }

    switch providerID {
    case ProviderID.parakeetCppSTT:
      return {
        PushToTalkTurnController(
          transcriber: LocalParakeetCppTranscriber(configuration: .vocalReviewDefault)
        )
      }
    case ProviderID.appleSpeechSTT:
      return {
        PushToTalkTurnController(transcriber: AppleSpeechTranscriber())
      }
    default:
      throw VoiceProviderFactoryError.unsupportedTranscriptionProvider(providerID)
    }
  }

  public func makeSpeechSynthesizer(profile: RuntimeProfile) throws -> (any SpeechSynthesizing)? {
    guard let providerID = profile.voice.synthesisProviderID else {
      return nil
    }
    switch providerID {
    case ProviderID.appleSpeechTTS:
      return AppleSpeechSynthesizer()
    default:
      throw VoiceProviderFactoryError.unsupportedSynthesisProvider(providerID)
    }
  }

  public func microphonePermissionStatusProvider(profile: RuntimeProfile) -> @Sendable () -> MicrophonePermissionStatus {
    guard let providerID = profile.voice.transcriptionProviderID else {
      return { .unavailable }
    }
    switch providerID {
    case ProviderID.parakeetCppSTT:
      return { LocalParakeetCppTranscriber.microphonePermissionStatus() }
    case ProviderID.appleSpeechSTT:
      return { .notDetermined }
    default:
      return { .unavailable }
    }
  }

  public func microphonePermissionRequester(profile: RuntimeProfile) -> @Sendable () async -> MicrophonePermissionStatus {
    guard let providerID = profile.voice.transcriptionProviderID else {
      return { .unavailable }
    }
    switch providerID {
    case ProviderID.parakeetCppSTT:
      return { await LocalParakeetCppTranscriber.requestMicrophonePermissionIfNeeded() }
    case ProviderID.appleSpeechSTT:
      return { .notDetermined }
    default:
      return { .unavailable }
    }
  }
}

public enum VoiceProviderFactoryError: Error, Equatable, LocalizedError {
  case unsupportedTranscriptionProvider(String)
  case unsupportedSynthesisProvider(String)
  case unsupportedTurnMode(String)

  public var errorDescription: String? {
    switch self {
    case .unsupportedTranscriptionProvider(let providerID):
      "Unsupported transcription provider: \(providerID)."
    case .unsupportedSynthesisProvider(let providerID):
      "Unsupported speech synthesis provider: \(providerID)."
    case .unsupportedTurnMode(let turnModeID):
      "Unsupported turn mode: \(turnModeID)."
    }
  }
}
