import Foundation
import PithCore
import PithIntegrations

public struct AppBackendRuntime: Sendable {
  public var backend: any ReviewBackend
  public var snapshot: ReviewSnapshot
  public var turnControllerProvider: (@Sendable () -> any TurnController)?
  public var realtimeSessionProvider: (@Sendable () -> any RealtimeReviewSessionControlling)?
  public var speechSynthesizer: (any SpeechSynthesizing)?
  public var reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))?
  public var microphonePermissionStatusProvider: @Sendable () -> MicrophonePermissionStatus
  public var microphonePermissionRequester: @Sendable () async -> MicrophonePermissionStatus
  public var auditURL: URL?
  public var profile: RuntimeProfile
  /// Raw ID of the OpenRouter edit-lane request policy that was actually resolved for this runtime
  /// (e.g. "strict-medium-reasoning"). Nil for non-OpenRouter providers. Surfaced for diagnostics
  /// and to let tests assert the resolved edit policy.
  public var openRouterEditPolicyID: String?

  public init(
    backend: any ReviewBackend,
    snapshot: ReviewSnapshot,
    turnControllerProvider: (@Sendable () -> any TurnController)?,
    realtimeSessionProvider: (@Sendable () -> any RealtimeReviewSessionControlling)? = nil,
    speechSynthesizer: (any SpeechSynthesizing)?,
    reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))?,
    microphonePermissionStatusProvider: @escaping @Sendable () -> MicrophonePermissionStatus,
    microphonePermissionRequester: @escaping @Sendable () async -> MicrophonePermissionStatus,
    auditURL: URL?,
    profile: RuntimeProfile,
    openRouterEditPolicyID: String? = nil
  ) {
    self.backend = backend
    self.snapshot = snapshot
    self.turnControllerProvider = turnControllerProvider
    self.realtimeSessionProvider = realtimeSessionProvider
    self.speechSynthesizer = speechSynthesizer
    self.reviewDataLoader = reviewDataLoader
    self.microphonePermissionStatusProvider = microphonePermissionStatusProvider
    self.microphonePermissionRequester = microphonePermissionRequester
    self.auditURL = auditURL
    self.profile = profile
    self.openRouterEditPolicyID = openRouterEditPolicyID
  }
}

public enum AppBackendFactory {
  public static func makeRuntime(
    profileID: String? = nil,
    useLocalVoice: Bool = true,
    allowsDevelopmentProfiles: Bool = ProcessInfo.processInfo.environment["PITH_ENABLE_DEV_PROFILES"] == "1",
    credentialStore: any CredentialStore = AppCredentialStore(),
    openRouterDefaultModelID: String? = nil,
    openRouterSpokenModelID: String? = nil,
    openRouterEditModelID: String? = nil,
    openRouterEditRequestPolicy: OpenRouterRequestPolicy? = nil,
    openRouterSpokenSupportedParameters: Set<String>? = nil,
    openRouterEditSupportedParameters: Set<String>? = nil,
    openRouterEditReasoningSupportedEfforts: Set<String>? = nil,
    openRouterExemplarCount: Int? = nil,
    openRouterModelCatalogSnapshot: OpenRouterModelCatalogSnapshot? = nil,
    openRouterModelCatalog: OpenRouterModelCatalog = OpenRouterModelCatalog(),
    omniFocusClient: (any OmniFocusClient & OperationApplier)? = nil,
    reviewDataProgressHandler: (@Sendable (String) -> Void)? = nil
  ) throws -> AppBackendRuntime {
    let registry = ProviderRegistry(allowsDevelopmentProfiles: allowsDevelopmentProfiles)
    let environment = ProcessInfo.processInfo.environment
    let resolvedProfileID = try blockingAwait {
      try await selectedProfileID(
        requestedProfileID: profileID,
        environment: environment,
        credentialStore: credentialStore
      )
    }
    var profile = try registry.profile(id: resolvedProfileID)
    profile = profile.applyingBrainModelOverrides(
      defaultModelID: openRouterDefaultModelID ?? environment["PITH_OPENROUTER_MODEL"],
      spokenModelID: openRouterSpokenModelID ?? environment["PITH_OPENROUTER_SPOKEN_MODEL"],
      editModelID: openRouterEditModelID ?? environment["PITH_OPENROUTER_EDIT_MODEL"] ?? environment["PITH_EDIT_MODEL"],
      providerID: ProviderID.openRouter
    )
    profile = profile.applyingDeterministicPolicyMode(
      environment["PITH_DETERMINISTIC_POLICY_MODE"]
    )
    profile = profile.applyingTimeoutSeconds(
      environment["PITH_TIMEOUT_SECONDS"]
    )
    let profileUsesRealtimeAudio = profile.voice.turnModeID == TurnModeID.realtimeConversation
      && profile.voice.transcriptionProviderID == ProviderID.openAIRealtime
      && profile.voice.synthesisProviderID == ProviderID.openAIRealtime
    if !useLocalVoice && !profileUsesRealtimeAudio {
      profile.voice = .textOnly
    }
    let openRouterOptions = try blockingAwait {
      try await resolvedOpenRouterOptions(
        profile: profile,
        credentialStore: credentialStore,
        // Precedence: explicit param > PITH_OPENROUTER_EDIT_POLICY env > profile default > .defaultEdit.
        editRequestPolicy: openRouterEditRequestPolicy
          ?? environment["PITH_OPENROUTER_EDIT_POLICY"].map { OpenRouterRequestPolicy.named($0) }
          ?? profile.editRequestPolicyID.map { OpenRouterRequestPolicy.named($0) }
          ?? .defaultEdit,
        spokenSupportedParameters: openRouterSpokenSupportedParameters,
        editSupportedParameters: openRouterEditSupportedParameters,
        editReasoningSupportedEfforts: openRouterEditReasoningSupportedEfforts,
        exemplarCount: openRouterExemplarCount,
        catalogSnapshot: openRouterModelCatalogSnapshot,
        catalog: openRouterModelCatalog
      )
    }

    let session = ReviewSession.previewStageA()
    let store = JSONSessionStore(rootURL: JSONSessionStore.defaultRootURL)
    let brain = try blockingAwait {
      try await BrainProviderFactory(
        credentialStore: credentialStore,
        openRouterOptions: openRouterOptions
      ).makeBrain(profile: profile)
    }
    let voiceFactory = VoiceProviderFactory()
    let usesRealtimeAudio = profile.voice.turnModeID == TurnModeID.realtimeConversation
      && profile.voice.transcriptionProviderID == ProviderID.openAIRealtime
      && profile.voice.synthesisProviderID == ProviderID.openAIRealtime
    let turnControllerProvider = usesRealtimeAudio ? nil : try voiceFactory.makeTurnControllerProvider(profile: profile)
    let speechSynthesizer = usesRealtimeAudio ? nil : try voiceFactory.makeSpeechSynthesizer(profile: profile)
    let resolvedOmniFocusClient = omniFocusClient ?? OmniFocusAutomationClient()
    let obsidianClient: (any ObsidianClient)? = ObsidianVaultLocator.defaultVaultURL().map {
      ObsidianVaultClient(vaultURL: $0)
    }
    let operationContext = ReviewOperationContextStore()
    let auditURL = JSONSessionStore.defaultAuditURL(for: session.id)
    let backend = InProcessReviewBackend(
      session: session,
      brain: brain,
      store: store,
      commitCoordinator: CommitCoordinator(
        applier: ReviewOperationApplier(
          omniFocus: resolvedOmniFocusClient,
          obsidian: obsidianClient,
          contextStore: operationContext
        )
      ),
      profile: profile,
      auditURL: auditURL
    )
    let realtimeSessionProvider: (@Sendable () -> any RealtimeReviewSessionControlling)?
    if usesRealtimeAudio {
      let realtimeBackend = backend
      let realtimeProfile = profile
      let realtimeCredentialStore = credentialStore
      realtimeSessionProvider = {
        OpenAIRealtimeReviewSessionController(
          backend: realtimeBackend,
          profile: realtimeProfile,
          credentialStore: realtimeCredentialStore
        )
      }
    } else {
      realtimeSessionProvider = nil
    }
    let microphonePermissionStatusProvider: @Sendable () -> MicrophonePermissionStatus
    let microphonePermissionRequester: @Sendable () async -> MicrophonePermissionStatus
    if usesRealtimeAudio {
      microphonePermissionStatusProvider = { RealtimeAudioEngine.microphonePermissionStatus() }
      microphonePermissionRequester = { await RealtimeAudioEngine.requestMicrophonePermissionIfNeeded() }
    } else {
      microphonePermissionStatusProvider = voiceFactory.microphonePermissionStatusProvider(profile: profile)
      microphonePermissionRequester = voiceFactory.microphonePermissionRequester(profile: profile)
    }

    let reviewDataLoader: @Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]) = {
      reviewDataProgressHandler?("loadActiveProjects.started")
      let loadedProjects = try await resolvedOmniFocusClient.loadActiveProjects()
      reviewDataProgressHandler?("loadActiveProjects.finished count=\(loadedProjects.count)")
      reviewDataProgressHandler?("loadObsidianExcerpts.started")
      let projects = await projectsWithObsidianExcerpts(
        loadedProjects,
        obsidianClient: obsidianClient
      )
      reviewDataProgressHandler?("loadObsidianExcerpts.finished count=\(projects.count)")
      await operationContext.replaceProjects(projects)
      let projectFocusObjects = projects.map(FocusObject.project)
      reviewDataProgressHandler?("loadRemainingInboxTasks.started")
      let loadedInboxTasks = try await resolvedOmniFocusClient.loadRemainingInboxTasks()
      reviewDataProgressHandler?("loadRemainingInboxTasks.finished count=\(loadedInboxTasks.count)")
      let inboxFocusObjects = loadedInboxTasks.map(FocusObject.inboxItem)
      let focusObjects = projectFocusObjects + inboxFocusObjects
      reviewDataProgressHandler?("loadTags.started")
      let tags = try await resolvedOmniFocusClient.loadTags()
      reviewDataProgressHandler?("loadTags.finished count=\(tags.count)")
      reviewDataProgressHandler?("loadRoutingDestinations.started")
      let routingDestinations = try await resolvedOmniFocusClient.loadRoutingDestinations()
      reviewDataProgressHandler?("loadRoutingDestinations.finished count=\(routingDestinations.count)")
      reviewDataProgressHandler?("loadLocalGitHubRepositories.started")
      let githubRepositories = Self.loadLocalGitHubRepositories()
      reviewDataProgressHandler?("loadLocalGitHubRepositories.finished count=\(githubRepositories.count)")
      return (
        focusObjects: focusObjects,
        availableTags: tags,
        routingDestinations: routingDestinations,
        githubRepositories: githubRepositories
      )
    }

    return AppBackendRuntime(
      backend: backend,
      snapshot: session.snapshot,
      turnControllerProvider: turnControllerProvider,
      realtimeSessionProvider: realtimeSessionProvider,
      speechSynthesizer: speechSynthesizer,
      reviewDataLoader: reviewDataLoader,
      microphonePermissionStatusProvider: microphonePermissionStatusProvider,
      microphonePermissionRequester: microphonePermissionRequester,
      auditURL: auditURL,
      profile: profile,
      openRouterEditPolicyID: openRouterOptions?.editRequestPolicy.id.rawValue
    )
  }

  public static func makeReplayBackend(
    profileID: String,
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    sessionFactory: () -> ReviewSession = { ReviewSession.previewStageA() },
    openRouterOptions: OpenRouterProviderOptions? = nil,
    openRouterModelCatalogSnapshot: OpenRouterModelCatalogSnapshot? = nil,
    openRouterModelCatalog: OpenRouterModelCatalog = OpenRouterModelCatalog(),
    store: (any SessionStore)? = nil,
    auditURL: URL? = nil
  ) async throws -> InProcessReviewBackend {
    let registry = ProviderRegistry(allowsDevelopmentProfiles: true)
    let profile = try registry.profile(id: profileID).applyingBrainModelOverrides(
      defaultModelID: ProcessInfo.processInfo.environment["PITH_OPENROUTER_MODEL"],
      spokenModelID: ProcessInfo.processInfo.environment["PITH_OPENROUTER_SPOKEN_MODEL"],
      editModelID: ProcessInfo.processInfo.environment["PITH_OPENROUTER_EDIT_MODEL"] ?? ProcessInfo.processInfo.environment["PITH_EDIT_MODEL"],
      providerID: ProviderID.openRouter
    ).applyingDeterministicPolicyMode(
      ProcessInfo.processInfo.environment["PITH_DETERMINISTIC_POLICY_MODE"]
    ).applyingTimeoutSeconds(
      ProcessInfo.processInfo.environment["PITH_TIMEOUT_SECONDS"]
    )
    return try await makeReplayBackend(
      profile: profile,
      credentialStore: credentialStore,
      sessionFactory: sessionFactory,
      openRouterOptions: openRouterOptions,
      openRouterModelCatalogSnapshot: openRouterModelCatalogSnapshot,
      openRouterModelCatalog: openRouterModelCatalog,
      store: store,
      auditURL: auditURL
    )
  }

  public static func makeReplayBackend(
    profile: RuntimeProfile,
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    sessionFactory: () -> ReviewSession = { ReviewSession.previewStageA() },
    openRouterOptions: OpenRouterProviderOptions? = nil,
    openRouterModelCatalogSnapshot: OpenRouterModelCatalogSnapshot? = nil,
    openRouterModelCatalog: OpenRouterModelCatalog = OpenRouterModelCatalog(),
    store: (any SessionStore)? = nil,
    auditURL: URL? = nil
  ) async throws -> InProcessReviewBackend {
    let session = sessionFactory()
    let resolvedOptions = try await resolvedOpenRouterOptions(
      profile: profile,
      credentialStore: credentialStore,
      providedOptions: openRouterOptions,
      catalogSnapshot: openRouterModelCatalogSnapshot,
      catalog: openRouterModelCatalog
    )
    let brain = try await BrainProviderFactory(
      credentialStore: credentialStore,
      openRouterOptions: resolvedOptions
    ).makeBrain(profile: profile)
    return InProcessReviewBackend(
      session: session,
      brain: brain,
      store: store ?? InMemorySessionStore(session: session),
      commitCoordinator: CommitCoordinator(applier: PreviewBackendOperationApplier()),
      profile: profile,
      auditURL: auditURL
    )
  }

  private static func projectsWithObsidianExcerpts(
    _ projects: [ProjectSnapshot],
    obsidianClient: (any ObsidianClient)?
  ) async -> [ProjectSnapshot] {
    guard let obsidianClient else { return projects }

    var enriched: [ProjectSnapshot] = []
    enriched.reserveCapacity(projects.count)
    for var project in projects {
      do {
        project.obsidianExcerpt = try await obsidianClient.projectExcerpt(
          projectID: project.id,
          projectNote: project.omnifocusNote,
          maxCharacters: 1200
        )
      } catch {
        project.obsidianExcerpt = nil
      }
      enriched.append(project)
    }
    return enriched
  }

  private static func loadLocalGitHubRepositories(
    environment: [String: String] = ProcessInfo.processInfo.environment,
    fileManager: FileManager = .default
  ) -> [GitHubRepositorySnapshot] {
    let basePath = environment["PITH_GITHUB_REPOS_DIR"]
      ?? fileManager.homeDirectoryForCurrentUser.appendingPathComponent("GitHub").path
    let baseURL = URL(fileURLWithPath: (basePath as NSString).expandingTildeInPath)
    guard let children = try? fileManager.contentsOfDirectory(
      at: baseURL,
      includingPropertiesForKeys: [.isDirectoryKey],
      options: [.skipsHiddenFiles]
    ) else {
      return []
    }

    return children.compactMap { url in
      guard let values = try? url.resourceValues(forKeys: [.isDirectoryKey]),
            values.isDirectory == true else {
        return nil
      }
      guard fileManager.fileExists(atPath: url.appendingPathComponent(".git").path) else {
        return nil
      }
      let name = url.lastPathComponent
      return GitHubRepositorySnapshot(
        id: normalizedRepositoryID(name),
        name: name,
        path: url.path
      )
    }
    .sorted { lhs, rhs in
      lhs.displayName.localizedCaseInsensitiveCompare(rhs.displayName) == .orderedAscending
    }
  }

  private static func normalizedRepositoryID(_ value: String) -> String {
    value
      .lowercased()
      .components(separatedBy: CharacterSet.alphanumerics.inverted)
      .filter { !$0.isEmpty }
      .joined(separator: "-")
  }

  private static func selectedProfileID(
    requestedProfileID: String?,
    environment: [String: String],
    credentialStore: any CredentialStore
  ) async throws -> String? {
    if let requestedProfileID, !requestedProfileID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      return requestedProfileID
    }
    if let environmentProfileID = environment["PITH_PROFILE"]?.trimmingCharacters(in: .whitespacesAndNewlines),
       !environmentProfileID.isEmpty {
      return environmentProfileID
    }
    if let openRouterKey = try await credentialStore.credential(named: "OPENROUTER_API_KEY"), !openRouterKey.isEmpty {
      return RuntimeProfile.hostedOpenRouter.id
    }
    if let openAIKey = try await credentialStore.credential(named: "OPENAI_API_KEY"), !openAIKey.isEmpty {
      return RuntimeProfile.directOpenAI.id
    }
    return nil
  }

  private static func resolvedOpenRouterOptions(
    profile: RuntimeProfile,
    credentialStore: any CredentialStore,
    providedOptions: OpenRouterProviderOptions?,
    catalogSnapshot: OpenRouterModelCatalogSnapshot?,
    catalog: OpenRouterModelCatalog
  ) async throws -> OpenRouterProviderOptions? {
    guard profile.spokenBrain.providerID == ProviderID.openRouter || profile.editBrain.providerID == ProviderID.openRouter else {
      return providedOptions
    }
    return try await resolvedOpenRouterOptions(
      profile: profile,
      credentialStore: credentialStore,
      editRequestPolicy: providedOptions?.editRequestPolicy
        ?? profile.editRequestPolicyID.map { OpenRouterRequestPolicy.named($0) }
        ?? .defaultEdit,
      spokenSupportedParameters: providedOptions?.spokenSupportedParameters,
      editSupportedParameters: providedOptions?.editSupportedParameters,
      editReasoningSupportedEfforts: providedOptions?.editReasoningSupportedEfforts,
      exemplarCount: providedOptions?.exemplarCount,
      catalogSnapshot: catalogSnapshot,
      catalog: catalog
    )
  }

  private static func resolvedOpenRouterOptions(
    profile: RuntimeProfile,
    credentialStore: any CredentialStore,
    editRequestPolicy: OpenRouterRequestPolicy,
    spokenSupportedParameters: Set<String>?,
    editSupportedParameters: Set<String>?,
    editReasoningSupportedEfforts: Set<String>?,
    exemplarCount: Int?,
    catalogSnapshot: OpenRouterModelCatalogSnapshot?,
    catalog: OpenRouterModelCatalog
  ) async throws -> OpenRouterProviderOptions? {
    guard profile.spokenBrain.providerID == ProviderID.openRouter || profile.editBrain.providerID == ProviderID.openRouter else {
      return nil
    }

    let apiKey = try await requiredCredential("OPENROUTER_API_KEY", credentialStore: credentialStore)
    let snapshot: OpenRouterModelCatalogSnapshot
    if let catalogSnapshot {
      snapshot = catalogSnapshot
    } else {
      snapshot = try await catalog.fetch(apiKey: apiKey)
    }
    let spokenModelID = profile.spokenBrain.modelID ?? "google/gemma-4-31b-it"
    let editModelID = profile.editBrain.modelID ?? spokenModelID
    let spokenMetadata = try modelMetadata(spokenModelID, in: snapshot, lane: "spoken")
    let editMetadata = try modelMetadata(editModelID, in: snapshot, lane: "edit")
    let resolvedSpokenParameters = spokenSupportedParameters ?? spokenMetadata.supportedParameterSet
    let resolvedEditParameters = editSupportedParameters ?? editMetadata.supportedParameterSet
    let resolvedReasoningEfforts = editReasoningSupportedEfforts ?? editMetadata.reasoning?.supportedEffortSet

    try validateOpenRouterEditContract(
      modelID: editModelID,
      policy: editRequestPolicy,
      supportedParameters: resolvedEditParameters
    )

    return OpenRouterProviderOptions(
      editRequestPolicy: editRequestPolicy,
      spokenSupportedParameters: resolvedSpokenParameters,
      editSupportedParameters: resolvedEditParameters,
      editReasoningSupportedEfforts: resolvedReasoningEfforts,
      exemplarCount: exemplarCount
    )
  }

  private static func requiredCredential(_ name: String, credentialStore: any CredentialStore) async throws -> String {
    guard let value = try await credentialStore.credential(named: name), !value.isEmpty else {
      throw CredentialStoreError.missingCredential(name)
    }
    return value
  }

  private static func modelMetadata(
    _ modelID: String,
    in snapshot: OpenRouterModelCatalogSnapshot,
    lane: String
  ) throws -> OpenRouterModelMetadata {
    guard let metadata = snapshot.model(id: modelID) else {
      throw AppBackendFactoryError.openRouterModelNotFound(modelID: modelID, lane: lane)
    }
    return metadata
  }

  private static func validateOpenRouterEditContract(
    modelID: String,
    policy: OpenRouterRequestPolicy,
    supportedParameters: Set<String>
  ) throws {
    guard supportedParameters.contains("max_tokens") else {
      throw AppBackendFactoryError.openRouterModelMissingRequiredParameter(
        modelID: modelID,
        parameter: "max_tokens"
      )
    }
    guard !policy.strictSchema || supportedParameters.contains("response_format") else {
      throw AppBackendFactoryError.openRouterModelMissingRequiredParameter(
        modelID: modelID,
        parameter: "response_format"
      )
    }
  }

  private static func blockingAwait<T>(_ work: @escaping @Sendable () async throws -> T) throws -> T {
    let semaphore = DispatchSemaphore(value: 0)
    let box = BlockingResultBox<T>()
    Task {
      do {
        box.set(.success(try await work()))
      } catch {
        box.set(.failure(error))
      }
      semaphore.signal()
    }
    semaphore.wait()
    return try box.value()
  }
}

public enum AppBackendFactoryError: Error, Equatable, LocalizedError {
  case openRouterModelNotFound(modelID: String, lane: String)
  case openRouterModelMissingRequiredParameter(modelID: String, parameter: String)

  public var errorDescription: String? {
    switch self {
    case .openRouterModelNotFound(let modelID, let lane):
      "OpenRouter \(lane) model is not in the model catalog: \(modelID)."
    case .openRouterModelMissingRequiredParameter(let modelID, let parameter):
      "OpenRouter model \(modelID) cannot run the selected Pith edit policy; missing \(parameter)."
    }
  }
}

private final class BlockingResultBox<T: Sendable>: @unchecked Sendable {
  private let lock = NSLock()
  private var result: Result<T, Error>?

  func set(_ result: Result<T, Error>) {
    lock.lock()
    self.result = result
    lock.unlock()
  }

  func value() throws -> T {
    lock.lock()
    let result = result
    lock.unlock()
    switch result {
    case .success(let value):
      return value
    case .failure(let error):
      throw error
    case nil:
      fatalError("Blocking result was not set.")
    }
  }
}

private struct PreviewBackendOperationApplier: OperationApplier {
  func apply(_ operation: StagedOperation) async throws -> AppliedOperation {
    AppliedOperation(stagedRef: operation.ref, sink: "Preview", externalID: operation.targetID, verified: true)
  }
}
