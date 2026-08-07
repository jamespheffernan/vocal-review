import Foundation

public struct ProviderRegistry: Sendable {
  public var profiles: [RuntimeProfile]
  public var allowsDevelopmentProfiles: Bool

  public init(
    profiles: [RuntimeProfile] = [
      .fixtureOffline,
      .hostedOpenRouter,
      .directOpenAI,
      .directOpenAIRealtimeTest,
      .devCodex
    ],
    allowsDevelopmentProfiles: Bool = false
  ) {
    self.profiles = profiles
    self.allowsDevelopmentProfiles = allowsDevelopmentProfiles
  }

  public func profile(id: String?) throws -> RuntimeProfile {
    let resolvedID = id ?? defaultProfileID
    guard let profile = profiles.first(where: { $0.id == resolvedID }) else {
      throw ProviderRegistryError.unknownProfile(resolvedID)
    }
    if profile.developmentOnly && !allowsDevelopmentProfiles {
      throw ProviderRegistryError.developmentProfileDisabled(profile.id)
    }
    return profile
  }

  public var defaultProfileID: String {
    if ProcessInfo.processInfo.environment["OPENROUTER_API_KEY"]?.isEmpty == false {
      return RuntimeProfile.hostedOpenRouter.id
    }
    if ProcessInfo.processInfo.environment["OPENAI_API_KEY"]?.isEmpty == false {
      return RuntimeProfile.directOpenAI.id
    }
    return RuntimeProfile.fixtureOffline.id
  }
}

public enum ProviderRegistryError: Error, Equatable, LocalizedError {
  case unknownProfile(String)
  case developmentProfileDisabled(String)

  public var errorDescription: String? {
    switch self {
    case .unknownProfile(let profileID):
      "Unknown Pith runtime profile: \(profileID)."
    case .developmentProfileDisabled(let profileID):
      "Runtime profile \(profileID) is a development-only profile."
    }
  }
}
