import Foundation
import Observation
import SwiftUI
import PithBackend
import PithIntegrations

struct AppSettings: Equatable, Sendable {
  var runtimeProfileID: String?
  var allowsDevelopmentProfiles: Bool
  var usesLocalVoice: Bool
  var openRouterSpokenModelID: String?
  var openRouterEditModelID: String?
  var openRouterEditPolicyID: String?

  init(
    runtimeProfileID: String? = nil,
    allowsDevelopmentProfiles: Bool = false,
    usesLocalVoice: Bool = true,
    openRouterSpokenModelID: String? = nil,
    openRouterEditModelID: String? = nil,
    openRouterEditPolicyID: String? = nil
  ) {
    self.runtimeProfileID = runtimeProfileID
    self.allowsDevelopmentProfiles = allowsDevelopmentProfiles
    self.usesLocalVoice = usesLocalVoice
    self.openRouterSpokenModelID = openRouterSpokenModelID
    self.openRouterEditModelID = openRouterEditModelID
    self.openRouterEditPolicyID = openRouterEditPolicyID
  }

  static func live(
    environment: [String: String] = ProcessInfo.processInfo.environment,
    defaults: UserDefaults = .standard
  ) -> AppSettings {
    AppSettings(
      runtimeProfileID: normalizedEnvironmentValue(environment["PITH_PROFILE"])
        ?? normalizedDefaultValue(defaults.string(forKey: AppSettingsDefaultsKey.runtimeProfileID)),
      allowsDevelopmentProfiles: resolvedBool(
        environmentValue: environment["PITH_ENABLE_DEV_PROFILES"],
        defaults: defaults,
        key: AppSettingsDefaultsKey.allowsDevelopmentProfiles,
        defaultValue: false
      ),
      usesLocalVoice: resolvedLocalVoice(environment: environment, defaults: defaults),
      openRouterSpokenModelID: normalizedEnvironmentValue(environment["PITH_OPENROUTER_SPOKEN_MODEL"])
        ?? normalizedDefaultValue(defaults.string(forKey: AppSettingsDefaultsKey.openRouterSpokenModelID)),
      openRouterEditModelID: normalizedEnvironmentValue(environment["PITH_OPENROUTER_EDIT_MODEL"])
        ?? normalizedEnvironmentValue(environment["PITH_EDIT_MODEL"])
        ?? normalizedDefaultValue(defaults.string(forKey: AppSettingsDefaultsKey.openRouterEditModelID)),
      openRouterEditPolicyID: normalizedEnvironmentValue(environment["PITH_OPENROUTER_EDIT_POLICY"])
        ?? normalizedDefaultValue(defaults.string(forKey: AppSettingsDefaultsKey.openRouterEditPolicyID))
    )
  }

  func resolvedProfile(registry: ProviderRegistry = ProviderRegistry()) throws -> RuntimeProfile {
    let profile = try ProviderRegistry(
      profiles: registry.profiles,
      allowsDevelopmentProfiles: allowsDevelopmentProfiles
    ).profile(id: runtimeProfileID)
    return profile.applyingBrainModelOverrides(
      defaultModelID: nil,
      spokenModelID: openRouterSpokenModelID,
      editModelID: openRouterEditModelID,
      providerID: ProviderID.openRouter
    )
  }

  var openRouterEditRequestPolicy: OpenRouterRequestPolicy {
    .named(openRouterEditPolicyID)
  }

  var openRouterEditSupportedParameters: Set<String>? {
    guard let openRouterEditModelID else { return nil }
    return OpenRouterModelPreset(rawValue: openRouterEditModelID)?.editSupportedParameters
  }

  private static func normalizedEnvironmentValue(_ value: String?) -> String? {
    guard let value else { return nil }
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
  }

  private static func normalizedDefaultValue(_ value: String?) -> String? {
    normalizedEnvironmentValue(value)
  }

  private static func resolvedBool(
    environmentValue: String?,
    defaults: UserDefaults,
    key: String,
    defaultValue: Bool
  ) -> Bool {
    if let environmentValue {
      return environmentValue == "1"
    }
    guard defaults.object(forKey: key) != nil else {
      return defaultValue
    }
    return defaults.bool(forKey: key)
  }

  private static func resolvedLocalVoice(environment: [String: String], defaults: UserDefaults) -> Bool {
    if environment["PITH_DISABLE_LOCAL_VOICE"] == "1" {
      return false
    }
    guard defaults.object(forKey: AppSettingsDefaultsKey.usesLocalVoice) != nil else {
      return true
    }
    return defaults.bool(forKey: AppSettingsDefaultsKey.usesLocalVoice)
  }
}

enum AppSettingsDefaultsKey {
  static let runtimeProfileID = "vr.runtimeProfileID"
  static let allowsDevelopmentProfiles = "vr.allowsDevelopmentProfiles"
  static let usesLocalVoice = "vr.usesLocalVoice"
  static let openRouterSpokenModelID = "vr.openRouter.spokenModelID"
  static let openRouterEditModelID = "vr.openRouter.editModelID"
  static let openRouterEditPolicyID = "vr.openRouter.editPolicyID"
}

enum OpenRouterModelPreset: String, CaseIterable, Identifiable {
  case gemini25Flash = "google/gemini-2.5-flash"
  case gemma431b = "google/gemma-4-31b-it"
  case gpt55 = "openai/gpt-5.5"
  case gpt54Mini = "openai/gpt-5.4-mini"
  case gpt52 = "openai/gpt-5.2"
  case mistralLarge = "mistralai/mistral-large-2512"
  case grok43 = "x-ai/grok-4.3"
  case claudeSonnet46 = "anthropic/claude-sonnet-4.6"

  var id: String { rawValue }

  var displayName: String {
    switch self {
    case .gemini25Flash:
      "Gemini 2.5 Flash"
    case .gemma431b:
      "Gemma 4 31B"
    case .gpt55:
      "GPT-5.5"
    case .gpt54Mini:
      "GPT-5.4 Mini"
    case .gpt52:
      "GPT-5.2"
    case .mistralLarge:
      "Mistral Large 2512"
    case .grok43:
      "Grok 4.3"
    case .claudeSonnet46:
      "Claude Sonnet 4.6"
    }
  }

  var defaultEditPolicyID: OpenRouterRequestPolicy.ID {
    switch self {
    case .gemini25Flash:
      .schemaNoReasoningParam
    case .gpt55, .grok43:
      .strictMediumReasoning
    case .gpt54Mini, .gemma431b, .mistralLarge:
      .strictExcludeReasoning
    case .gpt52, .claudeSonnet46:
      .schemaNoReasoningParam
    }
  }

  var editSupportedParameters: Set<String>? {
    nil
  }
}

@MainActor
@Observable
final class AppSettingsStore {
  @ObservationIgnored private let defaults: UserDefaults
  @ObservationIgnored private let environment: [String: String]

  var runtimeProfileID: String {
    didSet { saveString(runtimeProfileID, key: AppSettingsDefaultsKey.runtimeProfileID) }
  }

  var allowsDevelopmentProfiles: Bool {
    didSet { defaults.set(allowsDevelopmentProfiles, forKey: AppSettingsDefaultsKey.allowsDevelopmentProfiles) }
  }

  var usesLocalVoice: Bool {
    didSet { defaults.set(usesLocalVoice, forKey: AppSettingsDefaultsKey.usesLocalVoice) }
  }

  var openRouterSpokenModelID: String {
    didSet { saveString(openRouterSpokenModelID, key: AppSettingsDefaultsKey.openRouterSpokenModelID) }
  }

  var openRouterEditModelID: String {
    didSet { saveString(openRouterEditModelID, key: AppSettingsDefaultsKey.openRouterEditModelID) }
  }

  var openRouterEditPolicyID: String {
    didSet { saveString(openRouterEditPolicyID, key: AppSettingsDefaultsKey.openRouterEditPolicyID) }
  }

  init(
    defaults: UserDefaults = .standard,
    environment: [String: String] = ProcessInfo.processInfo.environment
  ) {
    self.defaults = defaults
    self.environment = environment
    let settings = AppSettings.live(environment: environment, defaults: defaults)
    runtimeProfileID = settings.runtimeProfileID ?? ""
    allowsDevelopmentProfiles = settings.allowsDevelopmentProfiles
    usesLocalVoice = settings.usesLocalVoice
    openRouterSpokenModelID = settings.openRouterSpokenModelID ?? OpenRouterModelPreset.gemini25Flash.id
    openRouterEditModelID = settings.openRouterEditModelID ?? OpenRouterModelPreset.gemini25Flash.id
    openRouterEditPolicyID = settings.openRouterEditPolicyID
      ?? OpenRouterModelPreset.gemini25Flash.defaultEditPolicyID.rawValue
  }

  var settings: AppSettings {
    AppSettings(
      runtimeProfileID: normalized(runtimeProfileID),
      allowsDevelopmentProfiles: allowsDevelopmentProfiles,
      usesLocalVoice: usesLocalVoice,
      openRouterSpokenModelID: normalized(openRouterSpokenModelID),
      openRouterEditModelID: normalized(openRouterEditModelID),
      openRouterEditPolicyID: normalized(openRouterEditPolicyID)
    )
  }

  var profileOptions: [RuntimeProfile] {
    ProviderRegistry(allowsDevelopmentProfiles: true).profiles.filter {
      !$0.developmentOnly || allowsDevelopmentProfiles || $0.id == runtimeProfileID
    }
  }

  func selectGeminiFlash() {
    runtimeProfileID = RuntimeProfile.hostedOpenRouter.id
    openRouterSpokenModelID = OpenRouterModelPreset.gemini25Flash.id
    openRouterEditModelID = OpenRouterModelPreset.gemini25Flash.id
    openRouterEditPolicyID = OpenRouterModelPreset.gemini25Flash.defaultEditPolicyID.rawValue
  }

  func selectEditModel(_ modelID: String) {
    openRouterEditModelID = modelID
    guard let preset = OpenRouterModelPreset(rawValue: modelID) else { return }
    openRouterEditPolicyID = preset.defaultEditPolicyID.rawValue
  }

  private func saveString(_ value: String, key: String) {
    guard normalized(value) != nil else {
      defaults.removeObject(forKey: key)
      return
    }
    defaults.set(value, forKey: key)
  }

  private func normalized(_ value: String) -> String? {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
  }
}

struct PithSettingsView: View {
  @Bindable var store: AppSettingsStore
  let onApply: (AppSettings) -> Void
  @State private var openRouterAPIKey = ""
  @State private var openAIAPIKey = ""
  @State private var openRouterCredentialStatus: CredentialAvailabilityStatus = .unknown
  @State private var openAICredentialStatus: CredentialAvailabilityStatus = .unknown
  @State private var openRouterCredentialMessage: String?
  @State private var openAICredentialMessage: String?

  var body: some View {
    Form {
      Section("Runtime") {
        Picker("Profile", selection: $store.runtimeProfileID) {
          Text("Auto").tag("")
          ForEach(store.profileOptions) { profile in
            Text(profile.displayName).tag(profile.id)
          }
        }

        Toggle("Enable development profiles", isOn: $store.allowsDevelopmentProfiles)
        Toggle("Use local voice", isOn: $store.usesLocalVoice)
      }

      Section("OpenRouter") {
        Picker("Spoken reply model", selection: $store.openRouterSpokenModelID) {
          ForEach(OpenRouterModelPreset.allCases) { preset in
            Text(preset.displayName).tag(preset.id)
          }
        }

        Picker("Edit extraction model", selection: editModelBinding) {
          ForEach(OpenRouterModelPreset.allCases) { preset in
            Text(preset.displayName).tag(preset.id)
          }
        }

        Picker("Edit policy", selection: $store.openRouterEditPolicyID) {
          ForEach(OpenRouterRequestPolicy.ID.allCases, id: \.rawValue) { policyID in
            Text(policyID.settingsLabel).tag(policyID.rawValue)
          }
        }

        Button {
          store.selectGeminiFlash()
          onApply(store.settings)
        } label: {
          Label("Use Gemini 2.5 Flash", systemImage: "sparkle.magnifyingglass")
        }
      }

      Section("OpenAI") {
        HStack {
          Label(
            openAICredentialStatus.label(providerName: "OpenAI"),
            systemImage: openAICredentialStatus.symbol
          )
          .foregroundStyle(openAICredentialStatus.tint)
          Spacer()
          Button("Refresh") {
            Task { await refreshOpenAICredentialStatus() }
          }
        }

        SecureField("OpenAI API key", text: $openAIAPIKey)

        HStack {
          Button("Save Key") {
            Task { await saveOpenAIKey() }
          }
          .disabled(openAIAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

          Button("Remove Key") {
            Task { await removeOpenAIKey() }
          }
        }

        if let openAICredentialMessage {
          Text(openAICredentialMessage)
            .font(.caption)
            .foregroundStyle(Theme.ink2)
        }
      }

      Section("Credentials") {
        HStack {
          Label(
            openRouterCredentialStatus.label(providerName: "OpenRouter"),
            systemImage: openRouterCredentialStatus.symbol
          )
          .foregroundStyle(openRouterCredentialStatus.tint)
          Spacer()
          Button("Refresh") {
            Task { await refreshOpenRouterCredentialStatus() }
          }
        }

        SecureField("OpenRouter API key", text: $openRouterAPIKey)

        HStack {
          Button("Save Key") {
            Task { await saveOpenRouterKey() }
          }
          .disabled(openRouterAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

          Button("Remove Key") {
            Task { await removeOpenRouterKey() }
          }
        }

        if let openRouterCredentialMessage {
          Text(openRouterCredentialMessage)
            .font(.caption)
            .foregroundStyle(Theme.ink2)
        }
      }

      Section {
        Button {
          onApply(store.settings)
        } label: {
          Label("Restart Review Session", systemImage: "arrow.clockwise")
        }
        .buttonStyle(.borderedProminent)
      }
    }
    .formStyle(.grouped)
    .padding(20)
    .frame(width: 540)
    .task {
      await refreshOpenAICredentialStatus()
      await refreshOpenRouterCredentialStatus()
    }
  }

  private var editModelBinding: Binding<String> {
    Binding(
      get: { store.openRouterEditModelID },
      set: { store.selectEditModel($0) }
    )
  }

  private func saveOpenRouterKey() async {
    await saveKey(
      openRouterAPIKey,
      named: "OPENROUTER_API_KEY",
      providerName: "OpenRouter",
      clear: { openRouterAPIKey = "" },
      setMessage: { openRouterCredentialMessage = $0 },
      refresh: { await refreshOpenRouterCredentialStatus() }
    )
  }

  private func removeOpenRouterKey() async {
    await removeKey(
      named: "OPENROUTER_API_KEY",
      providerName: "OpenRouter",
      setMessage: { openRouterCredentialMessage = $0 },
      refresh: { await refreshOpenRouterCredentialStatus() }
    )
  }

  private func saveOpenAIKey() async {
    await saveKey(
      openAIAPIKey,
      named: "OPENAI_API_KEY",
      providerName: "OpenAI",
      clear: { openAIAPIKey = "" },
      setMessage: { openAICredentialMessage = $0 },
      refresh: { await refreshOpenAICredentialStatus() }
    )
  }

  private func removeOpenAIKey() async {
    await removeKey(
      named: "OPENAI_API_KEY",
      providerName: "OpenAI",
      setMessage: { openAICredentialMessage = $0 },
      refresh: { await refreshOpenAICredentialStatus() }
    )
  }

  private func saveKey(
    _ rawKey: String,
    named name: String,
    providerName: String,
    clear: () -> Void,
    setMessage: (String) -> Void,
    refresh: () async -> Void
  ) async {
    let key = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !key.isEmpty else { return }
    do {
      try KeychainCredentialStore().saveCredential(key, named: name)
      clear()
      setMessage("\(providerName) key saved.")
      await refresh()
      onApply(store.settings)
    } catch {
      setMessage(error.localizedDescription)
    }
  }

  private func removeKey(
    named name: String,
    providerName: String,
    setMessage: (String) -> Void,
    refresh: () async -> Void
  ) async {
    do {
      try KeychainCredentialStore().deleteCredential(named: name)
      setMessage("\(providerName) key removed from Keychain.")
      await refresh()
    } catch {
      setMessage(error.localizedDescription)
    }
  }

  private func refreshOpenRouterCredentialStatus() async {
    do {
      openRouterCredentialStatus = try await credentialStatus(named: "OPENROUTER_API_KEY")
    } catch {
      openRouterCredentialMessage = error.localizedDescription
      openRouterCredentialStatus = .error
    }
  }

  private func refreshOpenAICredentialStatus() async {
    do {
      openAICredentialStatus = try await credentialStatus(named: "OPENAI_API_KEY")
    } catch {
      openAICredentialMessage = error.localizedDescription
      openAICredentialStatus = .error
    }
  }

  private func credentialStatus(named name: String) async throws -> CredentialAvailabilityStatus {
    let environmentHasKey = ProcessInfo.processInfo.environment[name]?.isEmpty == false
    let keychainHasKey = try await KeychainCredentialStore().credential(named: name)?.isEmpty == false
    let dotEnvHasKey = try await DotEnvCredentialStore().credential(named: name)?.isEmpty == false
    let sourceCount = [environmentHasKey, keychainHasKey, dotEnvHasKey].filter { $0 }.count

    if sourceCount > 1 { return .multiple }
    if environmentHasKey { return .environment }
    if keychainHasKey { return .keychain }
    if dotEnvHasKey { return .dotEnv }
    return .missing
  }
}

private enum CredentialAvailabilityStatus {
  case unknown
  case missing
  case environment
  case keychain
  case dotEnv
  case multiple
  case error

  func label(providerName: String) -> String {
    switch self {
    case .unknown:
      "Checking \(providerName) key"
    case .missing:
      "\(providerName) key missing"
    case .environment:
      "\(providerName) key from environment"
    case .keychain:
      "\(providerName) key in Keychain"
    case .dotEnv:
      "\(providerName) key from .env"
    case .multiple:
      "\(providerName) key ready"
    case .error:
      "\(providerName) key check failed"
    }
  }

  var symbol: String {
    switch self {
    case .unknown:
      "key"
    case .missing:
      "key.slash"
    case .environment, .keychain, .dotEnv, .multiple:
      "key.fill"
    case .error:
      "exclamationmark.triangle"
    }
  }

  var tint: Color {
    switch self {
    case .unknown:
      Theme.faint
    case .missing, .error:
      Theme.statusRed
    case .environment, .keychain, .dotEnv, .multiple:
      Theme.accentText
    }
  }
}

private extension OpenRouterRequestPolicy.ID {
  var settingsLabel: String {
    switch self {
    case .strictExcludeReasoning:
      "Strict, exclude reasoning"
    case .strictLowReasoning:
      "Strict, low reasoning"
    case .strictMediumReasoning:
      "Strict, medium reasoning"
    case .schemaNoReasoningParam:
      "Schema, no reasoning parameter"
    case .jsonModeFallback:
      "JSON mode fallback"
    }
  }
}
