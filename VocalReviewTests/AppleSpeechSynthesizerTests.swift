import AVFAudio
import XCTest
@testable import VocalReviewIntegrations

final class AppleSpeechSynthesizerTests: XCTestCase {
  func testReviewCoachConfigurationIsFasterThanRawDefault() {
    let configuration = AppleSpeechSynthesizer.Configuration()

    XCTAssertGreaterThan(configuration.rate, AVSpeechUtteranceDefaultSpeechRate)
    XCTAssertLessThanOrEqual(configuration.rate, AVSpeechUtteranceMaximumSpeechRate)
    XCTAssertGreaterThan(configuration.volume, 0)
    XCTAssertLessThanOrEqual(configuration.volume, 1)
  }

  func testReviewCoachConfigurationResolvesAnEnglishVoice() {
    let voice = AppleSpeechSynthesizer.resolveVoice(configuration: .init())

    XCTAssertNotNil(voice)
    XCTAssertTrue(voice?.language.hasPrefix("en") == true)
  }

  func testSpokenTextCollapsesTrackedHTTPURLToHost() {
    let text = "Check https://sendcity.com/statement/abc?utm_source=email&utm_campaign=weekly before we move on."

    XCTAssertEqual(
      AppleSpeechSynthesizer.spokenText(for: text),
      "Check sendcity.com before we move on."
    )
  }

  func testSpokenTextCollapsesBareURLAndKeepsSentencePunctuation() {
    let text = "Use SendCity.com/landing?utm_medium=mail, then tell me if this is still live."

    XCTAssertEqual(
      AppleSpeechSynthesizer.spokenText(for: text),
      "Use sendcity.com, then tell me if this is still live."
    )
  }

  func testSpokenTextCollapsesWWWURLAndStripsWWW() {
    let text = "The receipt is at www.sendcity.com/payments/123#details."

    XCTAssertEqual(
      AppleSpeechSynthesizer.spokenText(for: text),
      "The receipt is at sendcity.com."
    )
  }

  func testSpokenTextDoesNotRewriteEmailDomains() {
    let text = "Reply to support@sendcity.com, not the tracking link."

    XCTAssertEqual(AppleSpeechSynthesizer.spokenText(for: text), text)
  }
}
