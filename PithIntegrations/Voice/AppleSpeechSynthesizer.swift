import AVFAudio
import Foundation

public final class AppleSpeechSynthesizer: NSObject, SpeechSynthesizing, AVSpeechSynthesizerDelegate, @unchecked Sendable {
  public struct Configuration: Sendable, Equatable {
    public var preferredVoiceNames: [String]
    public var fallbackLanguages: [String]
    public var rate: Float
    public var pitchMultiplier: Float
    public var volume: Float

    public init(
      preferredVoiceNames: [String] = ["Daniel", "Samantha", "Reed (English (UK))", "Shelley (English (UK))"],
      fallbackLanguages: [String] = ["en_GB", "en_US"],
      rate: Float = 0.57,
      pitchMultiplier: Float = 0.98,
      volume: Float = 0.92
    ) {
      self.preferredVoiceNames = preferredVoiceNames
      self.fallbackLanguages = fallbackLanguages
      self.rate = rate
      self.pitchMultiplier = pitchMultiplier
      self.volume = volume
    }
  }

  private let synthesizer = AVSpeechSynthesizer()
  private let configuration: Configuration
  private let continuationLock = NSLock()
  private var continuation: CheckedContinuation<Void, Error>?

  public init(configuration: Configuration = .init()) {
    self.configuration = configuration
    super.init()
    synthesizer.delegate = self
  }

  public func speak(_ text: String) async throws {
    if synthesizer.isSpeaking {
      synthesizer.stopSpeaking(at: .immediate)
    }
    let utterance = AVSpeechUtterance(string: Self.spokenText(for: text))
    utterance.rate = configuration.rate
    utterance.pitchMultiplier = configuration.pitchMultiplier
    utterance.volume = configuration.volume
    utterance.preUtteranceDelay = 0
    utterance.postUtteranceDelay = 0
    utterance.voice = Self.resolveVoice(configuration: configuration)
    try await withCheckedThrowingContinuation { continuation in
      // The delegate's didCancel for a stopped utterance can arrive after this
      // point; installing the new continuation must also release any pending one
      // or the previous speak() call would await forever.
      let previous = swapContinuation(with: continuation)
      previous?.resume()
      synthesizer.speak(utterance)
    }
  }

  public func cancel() async {
    synthesizer.stopSpeaking(at: .immediate)
    takeContinuation()?.resume()
  }

  public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    takeContinuation()?.resume()
  }

  public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    takeContinuation()?.resume()
  }

  private func swapContinuation(
    with new: CheckedContinuation<Void, Error>?
  ) -> CheckedContinuation<Void, Error>? {
    continuationLock.lock()
    defer { continuationLock.unlock() }
    let previous = continuation
    continuation = new
    return previous
  }

  private func takeContinuation() -> CheckedContinuation<Void, Error>? {
    swapContinuation(with: nil)
  }

  static func resolveVoice(configuration: Configuration) -> AVSpeechSynthesisVoice? {
    let voices = AVSpeechSynthesisVoice.speechVoices()
    for preferredName in configuration.preferredVoiceNames {
      if let voice = voices.first(where: { $0.name == preferredName }) {
        return voice
      }
    }
    for language in configuration.fallbackLanguages {
      if let voice = AVSpeechSynthesisVoice(language: language) {
        return voice
      }
    }
    return nil
  }

  static func spokenText(for text: String) -> String {
    let matches = urlRegex.matches(
      in: text,
      range: NSRange(text.startIndex..<text.endIndex, in: text)
    )
    guard !matches.isEmpty else { return text }

    var spoken = text
    for match in matches.reversed() {
      guard let range = Range(match.range, in: spoken) else { continue }
      let rawURL = String(spoken[range])
      let splitURL = splitTrailingPunctuation(from: rawURL)
      let hostLabel = hostLabel(for: splitURL.url)
      spoken.replaceSubrange(range, with: hostLabel + splitURL.trailingPunctuation)
    }
    return spoken
  }

  private static let urlRegex: NSRegularExpression = {
    let pattern = #"(?<!@)\b((?:https?://|www\.)[^\s<>()]+|(?:[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?\.)+(?:co\.uk|com|org|net|io|ai|app|dev|me|edu|gov|biz|info|xyz|site|online|shop|store|club|co|uk)(?:[/?#][^\s<>()]*)?)"#
    return try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
  }()

  private static func splitTrailingPunctuation(from rawURL: String) -> (url: String, trailingPunctuation: String) {
    var url = rawURL
    var trailingPunctuation = ""
    while let last = url.last, ".,;:!?)]}\"'".contains(last) {
      trailingPunctuation.insert(last, at: trailingPunctuation.startIndex)
      url.removeLast()
    }
    return url.isEmpty ? (rawURL, "") : (url, trailingPunctuation)
  }

  private static func hostLabel(for rawURL: String) -> String {
    let candidate = rawURL.localizedCaseInsensitiveContains("://") ? rawURL : "https://\(rawURL)"
    if let components = URLComponents(string: candidate),
       let host = components.host,
       !host.isEmpty {
      return normalizedHostLabel(host)
    }

    var fallback = rawURL
    if let schemeRange = fallback.range(of: "://") {
      fallback = String(fallback[schemeRange.upperBound...])
    }
    if let atIndex = fallback.lastIndex(of: "@") {
      fallback = String(fallback[fallback.index(after: atIndex)...])
    }
    if let cutIndex = fallback.firstIndex(where: { "/?#:".contains($0) }) {
      fallback = String(fallback[..<cutIndex])
    }
    return normalizedHostLabel(fallback)
  }

  private static func normalizedHostLabel(_ host: String) -> String {
    let lowercased = host.lowercased()
    return lowercased.hasPrefix("www.") ? String(lowercased.dropFirst(4)) : lowercased
  }
}
