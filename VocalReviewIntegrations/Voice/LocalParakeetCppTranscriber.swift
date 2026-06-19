import AVFoundation
import Foundation

public enum LocalParakeetCppVariant: Sendable, Equatable {
  case fast110M
  case recommended06B

  var providerName: String {
    switch self {
    case .fast110M:
      "parakeet.cpp 110M Q4_K"
    case .recommended06B:
      "parakeet.cpp 0.6B v2 Q4_K"
    }
  }

  var engineName: String {
    switch self {
    case .fast110M:
      "Parakeet.cpp Fast"
    case .recommended06B:
      "Parakeet.cpp Recommended"
    }
  }

  var modelFilename: String {
    switch self {
    case .fast110M:
      "tdt_ctc-110m-q4_k.gguf"
    case .recommended06B:
      "tdt-0.6b-v2-q4_k.gguf"
    }
  }

  var forceCPU: Bool {
    switch self {
    case .fast110M:
      true
    case .recommended06B:
      false
    }
  }
}

public struct LocalParakeetCppConfiguration: Sendable, Equatable {
  public var variant: LocalParakeetCppVariant
  public var installBaseURL: URL
  public var timeout: TimeInterval
  public var confidence: Double
  public var removeTemporaryAudio: Bool
  public var correctionDictionary: SpeechCorrectionDictionary

  public init(
    variant: LocalParakeetCppVariant = Self.autoImproveRecorderPreferredVariant,
    installBaseURL: URL = Self.autoImproveRecorderInstallBaseURL,
    timeout: TimeInterval = 180,
    confidence: Double = 0.86,
    removeTemporaryAudio: Bool = true,
    correctionDictionary: SpeechCorrectionDictionary = .vocalReviewDefault
  ) {
    self.variant = variant
    self.installBaseURL = installBaseURL
    self.timeout = timeout
    self.confidence = confidence
    self.removeTemporaryAudio = removeTemporaryAudio
    self.correctionDictionary = correctionDictionary
  }

  public static var autoImproveRecorderInstallBaseURL: URL {
    FileManager.default.homeDirectoryForCurrentUser
      .appendingPathComponent("Library/Application Support/AutoImproveRecorder/ParakeetCpp")
  }

  public static var autoImproveRecorderPreferredVariant: LocalParakeetCppVariant {
    let rawMode = UserDefaults(suiteName: "com.fieldtheory.autoimproverecorder")?
      .string(forKey: "transcriptionMode")
    return variant(forAutoImproveRecorderTranscriptionMode: rawMode)
  }

  public static var vocalReviewDefault: LocalParakeetCppConfiguration {
    LocalParakeetCppConfiguration(variant: .recommended06B)
  }

  public static func variant(forAutoImproveRecorderTranscriptionMode rawMode: String?) -> LocalParakeetCppVariant {
    switch rawMode {
    case "localParakeetCppRecommended":
      .recommended06B
    case "localParakeetCppFast":
      .fast110M
    default:
      .fast110M
    }
  }
}

public struct SpeechCorrectionDictionary: Sendable, Equatable {
  public var replacements: [String: String]

  public init(replacements: [String: String] = [:]) {
    self.replacements = replacements
  }

  public static let vocalReviewDefault = SpeechCorrectionDictionary(
    replacements: [
      "Manhal": "Manon",
      "Mannon": "Manon",
      "Manan": "Manon",
      "Man on": "Manon"
    ]
  )

  public func apply(to text: String) -> (text: String, corrections: [SpeechCorrection]) {
    var corrected = text
    var corrections: [SpeechCorrection] = []
    for (original, replacement) in replacements.sorted(by: { $0.key.count > $1.key.count }) {
      let pattern = #"(?i)(?<![A-Za-z])"# + NSRegularExpression.escapedPattern(for: original) + #"(?![A-Za-z])"#
      guard corrected.range(of: pattern, options: .regularExpression) != nil else {
        continue
      }
      corrected = corrected.replacingOccurrences(
        of: pattern,
        with: replacement,
        options: .regularExpression
      )
      corrections.append(SpeechCorrection(original: original, replacement: replacement))
    }
    return (corrected, corrections)
  }
}

public enum MicrophonePermissionStatus: String, Sendable, Equatable {
  case unavailable
  case notDetermined
  case authorized
  case denied
}

public final class LocalParakeetCppTranscriber: SpeechTranscriber, TrailingSilenceDetecting, @unchecked Sendable {
  private let configuration: LocalParakeetCppConfiguration
  private let recorder = ParakeetAudioRecorder()

  public init(configuration: LocalParakeetCppConfiguration = .init()) {
    self.configuration = configuration
  }

  public static func microphonePermissionStatus() -> MicrophonePermissionStatus {
    ParakeetAudioRecorder.microphonePermissionStatus()
  }

  public static func requestMicrophonePermissionIfNeeded() async -> MicrophonePermissionStatus {
    do {
      try await ParakeetAudioRecorder.requestMicrophonePermission()
      return .authorized
    } catch {
      return ParakeetAudioRecorder.microphonePermissionStatus()
    }
  }

  public func start() async throws {
    try await ParakeetAudioRecorder.requestMicrophonePermission()
    try recorder.start()
  }

  public func stop() async throws -> SpeechTurn {
    let audioURL = try recorder.stop()
    defer {
      if configuration.removeTemporaryAudio {
        try? FileManager.default.removeItem(at: audioURL)
      }
    }

    let rawText = try await ParakeetCppRunner.transcribe(audioURL: audioURL, configuration: configuration)
    let corrected = configuration.correctionDictionary.apply(to: rawText)
    let text = corrected.text
    guard !text.isEmpty else {
      throw LocalParakeetCppTranscriberError.emptyTranscript(configuration.variant.providerName)
    }
    return SpeechTurn(transcript: text, confidence: configuration.confidence, corrections: corrected.corrections)
  }

  public func waitForTrailingSilence(_ seconds: TimeInterval) async throws {
    try await recorder.waitForTrailingSilence(seconds)
  }

  public func cancel() async {
    recorder.cancel()
  }
}

public enum LocalParakeetCppTranscriberError: LocalizedError, Equatable {
  case microphoneDenied
  case inputUnavailable
  case notRecording
  case executableMissing(String)
  case modelMissing(String)
  case audioMissing(String)
  case timedOut(String)
  case processFailed(provider: String, status: Int32, stderr: String)
  case emptyTranscript(String)

  public var errorDescription: String? {
    switch self {
    case .microphoneDenied:
      "Microphone access is required for Vocal Review voice turns."
    case .inputUnavailable:
      "No microphone input is available."
    case .notRecording:
      "No active voice recording is available to transcribe."
    case .executableMissing(let path):
      "Parakeet.cpp executable is missing at \(path). Install AutoImproveRecorder's ParakeetCpp runtime first."
    case .modelMissing(let path):
      "Parakeet.cpp model is missing at \(path). Install AutoImproveRecorder's ParakeetCpp model bundle first."
    case .audioMissing(let path):
      "Voice recording is missing at \(path)."
    case .timedOut(let provider):
      "\(provider) transcription timed out."
    case .processFailed(let provider, let status, let stderr):
      "\(provider) transcription failed with status \(status): \(stderr)"
    case .emptyTranscript(let provider):
      "\(provider) returned an empty transcript."
    }
  }
}

private final class ParakeetAudioRecorder {
  private static let voiceActivityRMSFloor: Float = 0.008
  private static let silencePollingInterval: Duration = .milliseconds(200)

  private let engine = AVAudioEngine()
  private let lock = NSLock()
  private var audioFile: AVAudioFile?
  private var audioURL: URL?
  private var hasDetectedVoice = false
  private var lastVoiceActivityAt: Date?
  private var isRecording = false
  private var tapInstalled = false

  static func requestMicrophonePermission() async throws {
    switch microphonePermissionStatus() {
    case .authorized:
      return
    case .notDetermined:
      let granted = await withCheckedContinuation { continuation in
        AVCaptureDevice.requestAccess(for: .audio) { granted in
          continuation.resume(returning: granted)
        }
      }
      if !granted {
        throw LocalParakeetCppTranscriberError.microphoneDenied
      }
    case .denied, .unavailable:
      throw LocalParakeetCppTranscriberError.microphoneDenied
    }
  }

  static func microphonePermissionStatus() -> MicrophonePermissionStatus {
    switch AVCaptureDevice.authorizationStatus(for: .audio) {
    case .authorized:
      .authorized
    case .notDetermined:
      .notDetermined
    case .denied, .restricted:
      .denied
    @unknown default:
      .unavailable
    }
  }

  func start() throws {
    cancel()

    let input = engine.inputNode
    let format = input.outputFormat(forBus: 0)
    guard format.sampleRate > 0, format.channelCount > 0 else {
      throw LocalParakeetCppTranscriberError.inputUnavailable
    }

    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent("vocal-review-\(UUID().uuidString)")
      .appendingPathExtension("wav")
    let file = try AVAudioFile(forWriting: url, settings: format.settings)

    lock.lock()
    audioFile = file
    audioURL = url
    hasDetectedVoice = false
    lastVoiceActivityAt = nil
    isRecording = true
    lock.unlock()

    input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
      self?.write(buffer)
    }
    tapInstalled = true

    engine.prepare()
    try engine.start()
  }

  func stop() throws -> URL {
    if engine.isRunning {
      engine.stop()
    }
    removeTapIfNeeded()

    lock.lock()
    let url = audioURL
    audioFile = nil
    audioURL = nil
    hasDetectedVoice = false
    lastVoiceActivityAt = nil
    isRecording = false
    lock.unlock()

    guard let url else {
      throw LocalParakeetCppTranscriberError.notRecording
    }
    return url
  }

  func cancel() {
    if engine.isRunning {
      engine.stop()
    }
    removeTapIfNeeded()

    lock.lock()
    let url = audioURL
    audioFile = nil
    audioURL = nil
    hasDetectedVoice = false
    lastVoiceActivityAt = nil
    isRecording = false
    lock.unlock()

    if let url {
      try? FileManager.default.removeItem(at: url)
    }
  }

  private func removeTapIfNeeded() {
    guard tapInstalled else { return }
    engine.inputNode.removeTap(onBus: 0)
    tapInstalled = false
  }

  private func write(_ buffer: AVAudioPCMBuffer) {
    let hasVoice = buffer.rootMeanSquareLevel >= Self.voiceActivityRMSFloor
    lock.lock()
    let file = audioFile
    if hasVoice {
      hasDetectedVoice = true
      lastVoiceActivityAt = Date()
    }
    lock.unlock()
    try? file?.write(from: buffer)
  }

  func waitForTrailingSilence(_ seconds: TimeInterval) async throws {
    while true {
      try Task.checkCancellation()
      try await Task.sleep(for: Self.silencePollingInterval)
      if try shouldFinishForTrailingSilence(seconds) {
        return
      }
    }
  }

  private func shouldFinishForTrailingSilence(_ seconds: TimeInterval) throws -> Bool {
    lock.lock()
    let recording = isRecording
    let detectedVoice = hasDetectedVoice
    let lastVoiceActivity = lastVoiceActivityAt
    lock.unlock()

    guard recording else {
      throw LocalParakeetCppTranscriberError.notRecording
    }
    guard detectedVoice, let lastVoiceActivity else {
      return false
    }
    return Date().timeIntervalSince(lastVoiceActivity) >= seconds
  }
}

private extension AVAudioPCMBuffer {
  var rootMeanSquareLevel: Float {
    guard let channelData = floatChannelData else { return 0 }
    let frameCount = Int(frameLength)
    let channelCount = Int(format.channelCount)
    guard frameCount > 0, channelCount > 0 else { return 0 }

    var sumOfSquares: Float = 0
    for channel in 0..<channelCount {
      let samples = channelData[channel]
      for frame in 0..<frameCount {
        let sample = samples[frame]
        sumOfSquares += sample * sample
      }
    }
    return sqrt(sumOfSquares / Float(frameCount * channelCount))
  }
}

enum ParakeetCppRunner {
  static func transcribe(audioURL: URL, configuration: LocalParakeetCppConfiguration) async throws -> String {
    let selectedConfiguration = configuration
    return try await Task.detached(priority: .userInitiated) {
      try runTranscription(audioURL: audioURL, configuration: selectedConfiguration)
    }.value
  }

  static func runTranscription(audioURL: URL, configuration: LocalParakeetCppConfiguration) throws -> String {
    let fileManager = FileManager.default
    guard fileManager.fileExists(atPath: audioURL.path) else {
      throw LocalParakeetCppTranscriberError.audioMissing(audioURL.path)
    }

    let cliPath = configuration.installBaseURL.appendingPathComponent("bin/parakeet-cli").path
    let modelPath = configuration.installBaseURL
      .appendingPathComponent("models/\(configuration.variant.modelFilename)")
      .path

    guard fileManager.isExecutableFile(atPath: cliPath) else {
      throw LocalParakeetCppTranscriberError.executableMissing(cliPath)
    }
    guard fileManager.fileExists(atPath: modelPath) else {
      throw LocalParakeetCppTranscriberError.modelMissing(modelPath)
    }

    let stdout = try runProcess(
      executablePath: cliPath,
      arguments: ["transcribe", "--model", modelPath, "--input", audioURL.path, "--json"],
      forceCPU: configuration.variant.forceCPU,
      timeout: configuration.timeout,
      provider: configuration.variant.providerName
    )
    return try decodeTranscript(stdout: stdout, provider: configuration.variant.providerName)
  }

  static func decodeTranscript(stdout: String, provider: String) throws -> String {
    let trimmed = stdout.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return "" }

    guard let data = trimmed.data(using: .utf8),
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else {
      return trimmed
    }

    if let ok = object["ok"] as? Bool, !ok {
      let error = object["error"] as? String ?? "Unknown parakeet.cpp error."
      throw LocalParakeetCppTranscriberError.processFailed(provider: provider, status: -1, stderr: error)
    }
    return (object["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
  }

  private static func runProcess(
    executablePath: String,
    arguments: [String],
    forceCPU: Bool,
    timeout: TimeInterval,
    provider: String
  ) throws -> String {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executablePath)
    process.arguments = arguments

    var environment = ProcessInfo.processInfo.environment
    if forceCPU {
      environment["PARAKEET_DEVICE"] = "cpu"
    }
    process.environment = environment

    let stdoutPipe = Pipe()
    let stderrPipe = Pipe()
    process.standardOutput = stdoutPipe
    process.standardError = stderrPipe

    let finished = DispatchSemaphore(value: 0)
    process.terminationHandler = { _ in
      finished.signal()
    }

    try process.run()
    if finished.wait(timeout: .now() + timeout) == .timedOut {
      process.terminate()
      throw LocalParakeetCppTranscriberError.timedOut(provider)
    }

    let stdout = String(data: stdoutPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    let stderr = String(data: stderrPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    guard process.terminationStatus == 0 else {
      throw LocalParakeetCppTranscriberError.processFailed(
        provider: provider,
        status: process.terminationStatus,
        stderr: stderr
      )
    }
    return stdout
  }
}
