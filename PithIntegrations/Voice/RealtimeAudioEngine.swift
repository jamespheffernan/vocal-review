import AVFoundation
import Foundation

public protocol RealtimeAudioControlling: Sendable {
  func startCapture(onChunk: @escaping @Sendable (Data) -> Void) async throws
  func stopCapture() async
  func playPCM16(_ data: Data) async throws
  func waitForPlaybackToFinish() async
  func stopPlayback() async
}

public final class RealtimeAudioEngine: RealtimeAudioControlling, @unchecked Sendable {
  public static let sampleRate: Double = 24_000
  public static let channelCount: AVAudioChannelCount = 1

  private let lock = NSLock()
  private var captureEngine: AVAudioEngine?
  private var playbackEngine: AVAudioEngine?
  private var playbackNode: AVAudioPlayerNode?
  private var pendingPlaybackBuffers = 0
  private var playbackWaiters: [CheckedContinuation<Void, Never>] = []

  public init() {}

  public static func microphonePermissionStatus() -> MicrophonePermissionStatus {
    switch AVCaptureDevice.authorizationStatus(for: .audio) {
    case .authorized:
      .authorized
    case .denied, .restricted:
      .denied
    case .notDetermined:
      .notDetermined
    @unknown default:
      .unavailable
    }
  }

  public static func requestMicrophonePermissionIfNeeded() async -> MicrophonePermissionStatus {
    switch AVCaptureDevice.authorizationStatus(for: .audio) {
    case .authorized:
      return .authorized
    case .denied, .restricted:
      return .denied
    case .notDetermined:
      let granted = await AVCaptureDevice.requestAccess(for: .audio)
      return granted ? .authorized : .denied
    @unknown default:
      return .unavailable
    }
  }

  public func startCapture(onChunk: @escaping @Sendable (Data) -> Void) async throws {
    try await MainActor.run {
      try startCaptureOnMain(onChunk: onChunk)
    }
  }

  public func stopCapture() async {
    await MainActor.run {
      lock.lock()
      let engine = captureEngine
      captureEngine = nil
      lock.unlock()

      engine?.inputNode.removeTap(onBus: 0)
      engine?.stop()
    }
  }

  public func playPCM16(_ data: Data) async throws {
    try await MainActor.run {
      try playPCM16OnMain(data)
    }
  }

  public func waitForPlaybackToFinish() async {
    await withCheckedContinuation { continuation in
      lock.lock()
      if pendingPlaybackBuffers == 0 {
        lock.unlock()
        continuation.resume()
      } else {
        playbackWaiters.append(continuation)
        lock.unlock()
      }
    }
  }

  public func stopPlayback() async {
    await MainActor.run {
      lock.lock()
      let node = playbackNode
      let waiters = playbackWaiters
      pendingPlaybackBuffers = 0
      playbackWaiters = []
      lock.unlock()
      node?.stop()
      waiters.forEach { $0.resume() }
    }
  }

  private func startCaptureOnMain(onChunk: @escaping @Sendable (Data) -> Void) throws {
    lock.lock()
    if captureEngine != nil {
      lock.unlock()
      return
    }
    lock.unlock()

    let engine = AVAudioEngine()
    let input = engine.inputNode
    try? input.setVoiceProcessingEnabled(true)
    let inputFormat = input.outputFormat(forBus: 0)
    guard let outputFormat = AVAudioFormat(
      commonFormat: .pcmFormatInt16,
      sampleRate: Self.sampleRate,
      channels: Self.channelCount,
      interleaved: true
    ),
    let converter = AVAudioConverter(from: inputFormat, to: outputFormat)
    else {
      throw RealtimeAudioEngineError.unsupportedFormat
    }

    input.installTap(onBus: 0, bufferSize: 2048, format: inputFormat) { buffer, _ in
      guard let converted = Self.convert(buffer, converter: converter, outputFormat: outputFormat),
            let data = Self.data(from: converted),
            !data.isEmpty else {
        return
      }
      onChunk(data)
    }

    engine.prepare()
    if !engine.isRunning {
      try engine.start()
    }

    lock.lock()
    captureEngine = engine
    lock.unlock()
  }

  private func playPCM16OnMain(_ data: Data) throws {
    let node: AVAudioPlayerNode
    let engine: AVAudioEngine

    lock.lock()
    if let existingEngine = playbackEngine, let existingNode = playbackNode {
      engine = existingEngine
      node = existingNode
      lock.unlock()
    } else {
      let createdEngine = AVAudioEngine()
      let createdNode = AVAudioPlayerNode()
      guard let format = playbackFormat else {
        lock.unlock()
        throw RealtimeAudioEngineError.unsupportedFormat
      }
      createdEngine.attach(createdNode)
      try? createdEngine.outputNode.setVoiceProcessingEnabled(true)
      createdEngine.connect(createdNode, to: createdEngine.mainMixerNode, format: format)
      createdEngine.prepare()
      try createdEngine.start()
      createdNode.play()
      playbackEngine = createdEngine
      playbackNode = createdNode
      engine = createdEngine
      node = createdNode
      lock.unlock()
    }

    if !engine.isRunning {
      try engine.start()
    }
    if !node.isPlaying {
      node.play()
    }
    guard let buffer = Self.floatBuffer(fromPCM16: data) else { return }
    lock.lock()
    pendingPlaybackBuffers += 1
    lock.unlock()
    node.scheduleBuffer(buffer) { [weak self] in
      self?.finishScheduledPlaybackBuffer()
    }
  }

  private func finishScheduledPlaybackBuffer() {
    let waiters: [CheckedContinuation<Void, Never>]
    lock.lock()
    pendingPlaybackBuffers = max(pendingPlaybackBuffers - 1, 0)
    if pendingPlaybackBuffers == 0 {
      waiters = playbackWaiters
      playbackWaiters = []
    } else {
      waiters = []
    }
    lock.unlock()
    waiters.forEach { $0.resume() }
  }

  private var playbackFormat: AVAudioFormat? {
    AVAudioFormat(
      commonFormat: .pcmFormatFloat32,
      sampleRate: Self.sampleRate,
      channels: Self.channelCount,
      interleaved: false
    )
  }

  private static func convert(
    _ input: AVAudioPCMBuffer,
    converter: AVAudioConverter,
    outputFormat: AVAudioFormat
  ) -> AVAudioPCMBuffer? {
    let ratio = outputFormat.sampleRate / input.format.sampleRate
    let capacity = AVAudioFrameCount(Double(input.frameLength) * ratio) + 32
    guard let output = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: capacity) else {
      return nil
    }
    var didProvideInput = false
    var error: NSError?
    converter.convert(to: output, error: &error) { _, status in
      if didProvideInput {
        status.pointee = .noDataNow
        return nil
      }
      didProvideInput = true
      status.pointee = .haveData
      return input
    }
    return error == nil ? output : nil
  }

  private static func data(from buffer: AVAudioPCMBuffer) -> Data? {
    guard let channelData = buffer.int16ChannelData else { return nil }
    let frames = Int(buffer.frameLength)
    guard frames > 0 else { return nil }
    return Data(bytes: channelData[0], count: frames * MemoryLayout<Int16>.size)
  }

  private static func floatBuffer(fromPCM16 data: Data) -> AVAudioPCMBuffer? {
    guard let format = AVAudioFormat(
      commonFormat: .pcmFormatFloat32,
      sampleRate: sampleRate,
      channels: channelCount,
      interleaved: false
    ) else {
      return nil
    }
    let sampleCount = data.count / MemoryLayout<Int16>.size
    guard sampleCount > 0,
          let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(sampleCount)),
          let output = buffer.floatChannelData?[0] else {
      return nil
    }
    buffer.frameLength = AVAudioFrameCount(sampleCount)
    data.withUnsafeBytes { rawBuffer in
      let samples = rawBuffer.bindMemory(to: Int16.self)
      for index in 0..<sampleCount {
        output[index] = Float(samples[index]) / Float(Int16.max)
      }
    }
    return buffer
  }
}

public enum RealtimeAudioEngineError: Error, LocalizedError, Equatable {
  case unsupportedFormat

  public var errorDescription: String? {
    switch self {
    case .unsupportedFormat:
      "Realtime audio format is not supported on this device."
    }
  }
}
