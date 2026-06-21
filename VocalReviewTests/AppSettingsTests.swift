import XCTest
@testable import VocalReview
@testable import VocalReviewBackend
@testable import VocalReviewIntegrations

final class AppSettingsTests: XCTestCase {
  func testLiveSettingsReadRuntimeProfileEnvironment() throws {
    let settings = AppSettings.live(
      environment: [
        "VOCAL_REVIEW_PROFILE": RuntimeProfile.devCodex.id,
        "VOCAL_REVIEW_ENABLE_DEV_PROFILES": "1",
        "VOCAL_REVIEW_DISABLE_LOCAL_VOICE": "1"
      ]
    )

    XCTAssertEqual(settings.runtimeProfileID, RuntimeProfile.devCodex.id)
    XCTAssertTrue(settings.allowsDevelopmentProfiles)
    XCTAssertFalse(settings.usesLocalVoice)
    XCTAssertEqual(try settings.resolvedProfile().id, RuntimeProfile.devCodex.id)
  }

  func testDevelopmentProfileStaysDisabledByDefault() {
    let settings = AppSettings(runtimeProfileID: RuntimeProfile.devCodex.id)

    XCTAssertThrowsError(try settings.resolvedProfile()) { error in
      XCTAssertEqual(error as? ProviderRegistryError, .developmentProfileDisabled(RuntimeProfile.devCodex.id))
    }
  }

  func testLiveSettingsReadPersistedOpenRouterModelSelection() throws {
    let defaults = try Self.makeIsolatedDefaults()
    defaults.set(RuntimeProfile.hostedOpenRouter.id, forKey: AppSettingsDefaultsKey.runtimeProfileID)
    defaults.set(false, forKey: AppSettingsDefaultsKey.usesLocalVoice)
    defaults.set(OpenRouterModelPreset.gemini25Flash.id, forKey: AppSettingsDefaultsKey.openRouterSpokenModelID)
    defaults.set(OpenRouterModelPreset.gemini25Flash.id, forKey: AppSettingsDefaultsKey.openRouterEditModelID)
    defaults.set(OpenRouterRequestPolicy.ID.schemaNoReasoningParam.rawValue, forKey: AppSettingsDefaultsKey.openRouterEditPolicyID)

    let settings = AppSettings.live(environment: [:], defaults: defaults)
    let profile = try settings.resolvedProfile()

    XCTAssertEqual(settings.runtimeProfileID, RuntimeProfile.hostedOpenRouter.id)
    XCTAssertFalse(settings.usesLocalVoice)
    XCTAssertEqual(settings.openRouterSpokenModelID, OpenRouterModelPreset.gemini25Flash.id)
    XCTAssertEqual(settings.openRouterEditModelID, OpenRouterModelPreset.gemini25Flash.id)
    XCTAssertEqual(settings.openRouterEditRequestPolicy.id, .schemaNoReasoningParam)
    XCTAssertEqual(profile.spokenBrain.modelID, OpenRouterModelPreset.gemini25Flash.id)
    XCTAssertEqual(profile.editBrain.modelID, OpenRouterModelPreset.gemini25Flash.id)
  }

  @MainActor
  func testGeminiPresetSelectsHostedOpenRouterAndSchemaPolicy() throws {
    let store = AppSettingsStore(defaults: try Self.makeIsolatedDefaults(), environment: [:])

    store.selectGeminiFlash()

    XCTAssertEqual(store.settings.runtimeProfileID, RuntimeProfile.hostedOpenRouter.id)
    XCTAssertEqual(store.settings.openRouterSpokenModelID, OpenRouterModelPreset.gemini25Flash.id)
    XCTAssertEqual(store.settings.openRouterEditModelID, OpenRouterModelPreset.gemini25Flash.id)
    XCTAssertEqual(store.settings.openRouterEditRequestPolicy.id, .schemaNoReasoningParam)
  }

  func testPermissionCoordinatorUsesInjectedClosures() async {
    let coordinator = PermissionCoordinator(
      microphonePermissionStatusProvider: { .denied },
      microphonePermissionRequester: { .authorized }
    )

    XCTAssertEqual(coordinator.currentMicrophoneStatus(), .denied)
    let requested = await coordinator.requestMicrophoneAccess()
    XCTAssertEqual(requested, .authorized)
  }

  private static func makeIsolatedDefaults() throws -> UserDefaults {
    let suiteName = "VocalReview.AppSettingsTests.\(UUID().uuidString)"
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
    defaults.removePersistentDomain(forName: suiteName)
    return defaults
  }
}
