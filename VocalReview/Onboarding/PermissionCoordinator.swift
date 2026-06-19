import Foundation
import VocalReviewBackend
import VocalReviewIntegrations

struct PermissionCoordinator: Sendable {
  var microphonePermissionStatusProvider: @Sendable () -> MicrophonePermissionStatus
  var microphonePermissionRequester: @Sendable () async -> MicrophonePermissionStatus

  init(
    microphonePermissionStatusProvider: @escaping @Sendable () -> MicrophonePermissionStatus,
    microphonePermissionRequester: @escaping @Sendable () async -> MicrophonePermissionStatus
  ) {
    self.microphonePermissionStatusProvider = microphonePermissionStatusProvider
    self.microphonePermissionRequester = microphonePermissionRequester
  }

  init(profile: RuntimeProfile, voiceProviderFactory: VoiceProviderFactory = VoiceProviderFactory()) {
    microphonePermissionStatusProvider = voiceProviderFactory.microphonePermissionStatusProvider(profile: profile)
    microphonePermissionRequester = voiceProviderFactory.microphonePermissionRequester(profile: profile)
  }

  func currentMicrophoneStatus() -> MicrophonePermissionStatus {
    microphonePermissionStatusProvider()
  }

  func requestMicrophoneAccess() async -> MicrophonePermissionStatus {
    await microphonePermissionRequester()
  }
}
