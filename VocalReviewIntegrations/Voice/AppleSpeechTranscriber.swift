import AVFAudio
import Foundation
import Speech
import VocalReviewCore

public final class AppleSpeechTranscriber: NSObject, SpeechTranscriber, @unchecked Sendable {
  private let audioEngine = AVAudioEngine()
  private let recognizer: SFSpeechRecognizer?
  private let stateQueue = DispatchQueue(label: "VocalReview.AppleSpeechTranscriber")
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private var latestTurn = SpeechTurn(transcript: "", confidence: 0)

  public init(locale: Locale = Locale.current) {
    recognizer = SFSpeechRecognizer(locale: locale)
    super.init()
  }

  public func start() async throws {
    let authorization = await Self.requestAuthorization()
    guard authorization == .authorized else {
      throw AppleSpeechTranscriberError.notAuthorized
    }
    guard let recognizer, recognizer.isAvailable else {
      throw AppleSpeechTranscriberError.recognizerUnavailable
    }

    await cancel()
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.shouldReportPartialResults = true
    if #available(macOS 10.15, *) {
      request.requiresOnDeviceRecognition = true
    }

    let inputNode = audioEngine.inputNode
    let format = inputNode.outputFormat(forBus: 0)
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
      request.append(buffer)
    }

    stateQueue.sync {
      latestTurn = SpeechTurn(transcript: "", confidence: 0)
      recognitionRequest = request
    }

    recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, _ in
      guard let result else { return }
      let best = result.bestTranscription
      let confidence = best.segments.last?.confidence ?? 0
      self?.stateQueue.async {
        self?.latestTurn = SpeechTurn(transcript: best.formattedString, confidence: Double(confidence))
      }
    }

    audioEngine.prepare()
    try audioEngine.start()
  }

  public func stop() async throws -> SpeechTurn {
    audioEngine.stop()
    audioEngine.inputNode.removeTap(onBus: 0)
    stateQueue.sync {
      recognitionRequest?.endAudio()
      recognitionRequest = nil
    }
    recognitionTask?.finish()
    recognitionTask = nil
    return stateQueue.sync { latestTurn }
  }

  public func cancel() async {
    if audioEngine.isRunning {
      audioEngine.stop()
      audioEngine.inputNode.removeTap(onBus: 0)
    }
    stateQueue.sync {
      recognitionRequest?.endAudio()
      recognitionRequest = nil
    }
    recognitionTask?.cancel()
    recognitionTask = nil
  }

  private static func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
    await withCheckedContinuation { continuation in
      SFSpeechRecognizer.requestAuthorization { status in
        continuation.resume(returning: status)
      }
    }
  }
}

public enum AppleSpeechTranscriberError: Error {
  case notAuthorized
  case recognizerUnavailable
}
