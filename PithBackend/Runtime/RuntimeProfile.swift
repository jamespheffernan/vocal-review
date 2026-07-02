import Foundation
import PithCore
import PithIntegrations

public struct RuntimeProfile: Codable, Equatable, Identifiable, Sendable {
  public var id: String
  public var displayName: String
  public var developmentOnly: Bool
  public var spokenBrain: BrainRuntimeComponent
  public var editBrain: BrainRuntimeComponent
  public var voice: VoiceRuntimeProfile
  public var promptVersion: String
  public var schemaVersion: String
  public var timeoutSeconds: Double
  public var fallbackPolicy: RuntimeFallbackPolicy
  public var deterministicPolicyMode: DeterministicPolicyMode
  /// Raw OpenRouter edit-lane request policy ID (e.g. "strict-medium-reasoning"). Nil falls back
  /// to `.defaultEdit`. Reasoning models (glm-5.2) return empty edit content under the default
  /// strict-exclude-reasoning policy, so the hosted profile pins a reasoning-allowing policy here.
  /// An explicit param or PITH_OPENROUTER_EDIT_POLICY override still wins over this default.
  public var editRequestPolicyID: String?

  public init(
    id: String,
    displayName: String,
    developmentOnly: Bool = false,
    spokenBrain: BrainRuntimeComponent,
    editBrain: BrainRuntimeComponent,
    voice: VoiceRuntimeProfile = .textOnly,
    promptVersion: String = "coach-system-prompt-v5",
    schemaVersion: String = "submit-turn-v1",
    timeoutSeconds: Double = 45,
    fallbackPolicy: RuntimeFallbackPolicy = .none,
    deterministicPolicyMode: DeterministicPolicyMode = .disabled,
    editRequestPolicyID: String? = nil
  ) {
    self.id = id
    self.displayName = displayName
    self.developmentOnly = developmentOnly
    self.spokenBrain = spokenBrain
    self.editBrain = editBrain
    self.voice = voice
    self.promptVersion = promptVersion
    self.schemaVersion = schemaVersion
    self.timeoutSeconds = timeoutSeconds
    self.fallbackPolicy = fallbackPolicy
    self.deterministicPolicyMode = deterministicPolicyMode
    self.editRequestPolicyID = editRequestPolicyID
  }

  private enum CodingKeys: String, CodingKey {
    case id
    case displayName
    case developmentOnly
    case spokenBrain
    case editBrain
    case voice
    case promptVersion
    case schemaVersion
    case timeoutSeconds
    case fallbackPolicy
    case deterministicPolicyMode
    case editRequestPolicyID
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decode(String.self, forKey: .id)
    displayName = try container.decode(String.self, forKey: .displayName)
    developmentOnly = try container.decodeIfPresent(Bool.self, forKey: .developmentOnly) ?? false
    spokenBrain = try container.decode(BrainRuntimeComponent.self, forKey: .spokenBrain)
    editBrain = try container.decode(BrainRuntimeComponent.self, forKey: .editBrain)
    voice = try container.decodeIfPresent(VoiceRuntimeProfile.self, forKey: .voice) ?? .textOnly
    promptVersion = try container.decodeIfPresent(String.self, forKey: .promptVersion) ?? "coach-system-prompt-v5"
    schemaVersion = try container.decodeIfPresent(String.self, forKey: .schemaVersion) ?? "submit-turn-v1"
    timeoutSeconds = try container.decodeIfPresent(Double.self, forKey: .timeoutSeconds) ?? 45
    fallbackPolicy = try container.decodeIfPresent(RuntimeFallbackPolicy.self, forKey: .fallbackPolicy) ?? .none
    deterministicPolicyMode = try container.decodeIfPresent(
      DeterministicPolicyMode.self,
      forKey: .deterministicPolicyMode
    ) ?? .disabled
    editRequestPolicyID = try container.decodeIfPresent(String.self, forKey: .editRequestPolicyID)
  }
}

public struct BrainRuntimeComponent: Codable, Equatable, Sendable {
  public var providerID: String
  public var modelID: String?
  public var capability: ProviderCapability

  public init(
    providerID: String,
    modelID: String? = nil,
    capability: ProviderCapability = .init()
  ) {
    self.providerID = providerID
    self.modelID = modelID
    self.capability = capability
  }
}

public extension RuntimeProfile {
  func applyingBrainModelOverride(_ rawModelID: String?, providerID: String) -> RuntimeProfile {
    applyingBrainModelOverrides(defaultModelID: rawModelID, spokenModelID: nil, editModelID: nil, providerID: providerID)
  }

  func applyingDeterministicPolicyMode(_ rawMode: String?) -> RuntimeProfile {
    guard let rawMode,
          let mode = DeterministicPolicyMode(rawValue: rawMode.trimmingCharacters(in: .whitespacesAndNewlines))
    else {
      return self
    }
    var profile = self
    profile.deterministicPolicyMode = mode
    return profile
  }

  func applyingTimeoutSeconds(_ rawValue: String?) -> RuntimeProfile {
    guard let rawValue,
          let timeout = Double(rawValue.trimmingCharacters(in: .whitespacesAndNewlines)),
          timeout > 0 else {
      return self
    }
    var profile = self
    profile.timeoutSeconds = timeout
    return profile
  }

  func applyingBrainModelOverrides(
    defaultModelID rawDefaultModelID: String?,
    spokenModelID rawSpokenModelID: String?,
    editModelID rawEditModelID: String?,
    providerID: String
  ) -> RuntimeProfile {
    let defaultModelID = Self.normalizedModelID(rawDefaultModelID)
    let spokenModelID = Self.normalizedModelID(rawSpokenModelID) ?? defaultModelID
    let editModelID = Self.normalizedModelID(rawEditModelID) ?? defaultModelID

    guard spokenModelID != nil || editModelID != nil else { return self }

    var profile = self
    if profile.spokenBrain.providerID == providerID, let spokenModelID {
      profile.spokenBrain.modelID = spokenModelID
    }
    if profile.editBrain.providerID == providerID, let editModelID {
      profile.editBrain.modelID = editModelID
    }
    return profile
  }

  private static func normalizedModelID(_ rawModelID: String?) -> String? {
    guard let modelID = rawModelID?.trimmingCharacters(in: .whitespacesAndNewlines), !modelID.isEmpty else {
      return nil
    }
    return modelID
  }
}

public struct VoiceRuntimeProfile: Codable, Equatable, Sendable {
  public var transcriptionProviderID: String?
  public var synthesisProviderID: String?
  public var turnModeID: String?
  public var fallbackPolicy: RuntimeFallbackPolicy

  public init(
    transcriptionProviderID: String?,
    synthesisProviderID: String?,
    turnModeID: String?,
    fallbackPolicy: RuntimeFallbackPolicy = .none
  ) {
    self.transcriptionProviderID = transcriptionProviderID
    self.synthesisProviderID = synthesisProviderID
    self.turnModeID = turnModeID
    self.fallbackPolicy = fallbackPolicy
  }

  public static let textOnly = VoiceRuntimeProfile(
    transcriptionProviderID: nil,
    synthesisProviderID: nil,
    turnModeID: nil
  )

  public static let localParakeetAppleSpeech = VoiceRuntimeProfile(
    transcriptionProviderID: ProviderID.parakeetCppSTT,
    synthesisProviderID: ProviderID.appleSpeechTTS,
    turnModeID: TurnModeID.pushToTalk
  )

  public static let openAIRealtimeAudio = VoiceRuntimeProfile(
    transcriptionProviderID: ProviderID.openAIRealtime,
    synthesisProviderID: ProviderID.openAIRealtime,
    turnModeID: TurnModeID.realtimeConversation
  )
}

public struct ProviderCapability: Codable, Equatable, Sendable {
  public var supportsStructuredOutput: Bool
  public var supportsStreaming: Bool
  public var worksOffline: Bool
  public var requiresCredential: Bool
  public var expectedLatencyClass: ProviderLatencyClass
  public var costPerMillionOutputTokens: Double?

  public init(
    supportsStructuredOutput: Bool = false,
    supportsStreaming: Bool = false,
    worksOffline: Bool = false,
    requiresCredential: Bool = false,
    expectedLatencyClass: ProviderLatencyClass = .interactive,
    costPerMillionOutputTokens: Double? = nil
  ) {
    self.supportsStructuredOutput = supportsStructuredOutput
    self.supportsStreaming = supportsStreaming
    self.worksOffline = worksOffline
    self.requiresCredential = requiresCredential
    self.expectedLatencyClass = expectedLatencyClass
    self.costPerMillionOutputTokens = costPerMillionOutputTokens
  }
}

public enum ProviderLatencyClass: String, Codable, Equatable, Sendable {
  case local
  case interactive
  case slow
  case unknown
}

public enum RuntimeFallbackPolicy: String, Codable, Equatable, Sendable {
  case none
  case explicitFallbackOnly
}

public enum ProviderID {
  public static let fixture = "fixture"
  public static let codexAppServer = "codex-app-server"
  public static let openRouter = "openrouter"
  public static let openAIResponses = "openai-responses"
  public static let openAIRealtime = "openai-realtime"
  public static let parakeetCppSTT = "parakeet-cpp-stt"
  public static let appleSpeechSTT = "apple-speech-stt"
  public static let appleSpeechTTS = "apple-speech-tts"
}

public enum TurnModeID {
  public static let pushToTalk = "push-to-talk"
  public static let realtimeConversation = "realtime-conversation"
  public static let textOnly = "text-only"
}

public extension RuntimeProfile {
  static let fixtureOffline = RuntimeProfile(
    id: "fixture-offline",
    displayName: "Fixture Offline Smoke",
    spokenBrain: BrainRuntimeComponent(
      providerID: ProviderID.fixture,
      modelID: "fixture",
      capability: ProviderCapability(worksOffline: true, expectedLatencyClass: .local)
    ),
    editBrain: BrainRuntimeComponent(
      providerID: ProviderID.fixture,
      modelID: "fixture",
      capability: ProviderCapability(supportsStructuredOutput: true, worksOffline: true, expectedLatencyClass: .local)
    ),
    voice: .textOnly
  )

  static let devCodex = RuntimeProfile(
    id: "dev-codex",
    displayName: "Codex App Server Dev",
    developmentOnly: true,
    spokenBrain: BrainRuntimeComponent(
      providerID: ProviderID.codexAppServer,
      modelID: "gpt-5.5",
      capability: ProviderCapability(supportsStructuredOutput: true, supportsStreaming: true, expectedLatencyClass: .interactive)
    ),
    editBrain: BrainRuntimeComponent(
      providerID: ProviderID.codexAppServer,
      modelID: "gpt-5.5",
      capability: ProviderCapability(supportsStructuredOutput: true, supportsStreaming: true, expectedLatencyClass: .interactive)
    ),
    voice: .localParakeetAppleSpeech
  )

  static let hostedOpenRouter = RuntimeProfile(
    id: "hosted-openrouter",
    displayName: "Hosted OpenRouter",
    spokenBrain: BrainRuntimeComponent(
      providerID: ProviderID.openRouter,
      // Bake-off 2026-06-23 (docs/plans/2026-06-23-newer-gemini-model-bakeoff.md): switched from
      // z-ai/glm-5.2 to google/gemini-3.1-flash-lite. Same-binary full-corpus median semantic
      // 0.88 (vs glm 0.77 post project-walk-stay fix), provider-clean 5/5 (vs glm 0/5, 7 errors),
      // ~1.5s/turn (vs glm ~12.8s), and $1.50/1M out (vs $3.08) — strictly better on every axis.
      modelID: "google/gemini-3.1-flash-lite",
      capability: ProviderCapability(supportsStructuredOutput: true, requiresCredential: true, expectedLatencyClass: .interactive, costPerMillionOutputTokens: 1.50)
    ),
    editBrain: BrainRuntimeComponent(
      providerID: ProviderID.openRouter,
      modelID: "google/gemini-3.1-flash-lite",
      capability: ProviderCapability(supportsStructuredOutput: true, requiresCredential: true, expectedLatencyClass: .interactive, costPerMillionOutputTokens: 1.50)
    ),
    voice: .localParakeetAppleSpeech,
    // 90s (vs the 45s default): conservative headroom for provider tail latency. gemini-3.1-flash-lite
    // is fast (~1.5s/turn), so this is a safety margin, not a per-turn expectation.
    timeoutSeconds: 90,
    // .enabled = deterministic operation-PLANNING helpers on (project-walk preflight, github-issue
    // routing). Confirmation stays model-owned regardless: submitText runs handlePendingConfirmation
    // BEFORE this branch. Fully-.disabled was an over-reach — model-owned planning isn't reliable yet.
    deterministicPolicyMode: .enabled,
    // Gemini structured output only stays valid JSON under schema-no-reasoning-param; the reasoning
    // policies glm needed (strict-medium-reasoning) corrupt Gemini's submit-turn JSON (invalidJSON).
    // See the bake-off doc + [[pith-hosted-model-eval-findings]].
    editRequestPolicyID: OpenRouterRequestPolicy.ID.schemaNoReasoningParam.rawValue
  )

  static let directOpenAI = RuntimeProfile(
    id: "direct-openai",
    displayName: "Direct OpenAI Responses",
    spokenBrain: BrainRuntimeComponent(
      providerID: ProviderID.openAIResponses,
      modelID: "gpt-5.2",
      capability: ProviderCapability(supportsStructuredOutput: true, requiresCredential: true, expectedLatencyClass: .interactive)
    ),
    editBrain: BrainRuntimeComponent(
      providerID: ProviderID.openAIResponses,
      modelID: "gpt-5.2",
      capability: ProviderCapability(supportsStructuredOutput: true, requiresCredential: true, expectedLatencyClass: .interactive)
    ),
    voice: .localParakeetAppleSpeech
  )

  static let directOpenAIRealtimeTest = RuntimeProfile(
    id: "direct-openai-realtime-test",
    displayName: "Direct OpenAI Realtime Test",
    developmentOnly: true,
    spokenBrain: BrainRuntimeComponent(
      providerID: ProviderID.openAIRealtime,
      modelID: "gpt-realtime-2",
      capability: ProviderCapability(
        supportsStreaming: true,
        requiresCredential: true,
        expectedLatencyClass: .interactive,
        costPerMillionOutputTokens: 64
      )
    ),
    editBrain: BrainRuntimeComponent(
      providerID: ProviderID.openAIRealtime,
      modelID: "gpt-realtime-2",
      capability: ProviderCapability(
        supportsStreaming: true,
        requiresCredential: true,
        expectedLatencyClass: .interactive,
        costPerMillionOutputTokens: 64
      )
    ),
    voice: .openAIRealtimeAudio,
    timeoutSeconds: 60,
    // Match hosted-openrouter: the local backend owns the planning helpers (project-walk
    // preflights, review-mark stamping on advance). The profile default (.disabled) meant
    // advances never staged markProjectReviewed — real-data-dry-run failed with
    // "staged 0 review marks".
    deterministicPolicyMode: .enabled
  )
}
