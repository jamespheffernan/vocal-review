import Foundation
import VocalReviewCore
import VocalReviewIntegrations

public struct AppBackendRuntime: Sendable {
  public var backend: any ReviewBackend
  public var snapshot: ReviewSnapshot
  public var turnControllerProvider: (@Sendable () -> any TurnController)?
  public var speechSynthesizer: (any SpeechSynthesizing)?
  public var reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))?
  public var microphonePermissionStatusProvider: @Sendable () -> MicrophonePermissionStatus
  public var microphonePermissionRequester: @Sendable () async -> MicrophonePermissionStatus
  public var auditURL: URL?
  public var profile: RuntimeProfile

  public init(
    backend: any ReviewBackend,
    snapshot: ReviewSnapshot,
    turnControllerProvider: (@Sendable () -> any TurnController)?,
    speechSynthesizer: (any SpeechSynthesizing)?,
    reviewDataLoader: (@Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]))?,
    microphonePermissionStatusProvider: @escaping @Sendable () -> MicrophonePermissionStatus,
    microphonePermissionRequester: @escaping @Sendable () async -> MicrophonePermissionStatus,
    auditURL: URL?,
    profile: RuntimeProfile
  ) {
    self.backend = backend
    self.snapshot = snapshot
    self.turnControllerProvider = turnControllerProvider
    self.speechSynthesizer = speechSynthesizer
    self.reviewDataLoader = reviewDataLoader
    self.microphonePermissionStatusProvider = microphonePermissionStatusProvider
    self.microphonePermissionRequester = microphonePermissionRequester
    self.auditURL = auditURL
    self.profile = profile
  }
}

public enum AppBackendFactory {
  public static func makeRuntime(
    profileID: String? = nil,
    useLocalVoice: Bool = true,
    allowsDevelopmentProfiles: Bool = ProcessInfo.processInfo.environment["VOCAL_REVIEW_ENABLE_DEV_PROFILES"] == "1",
    credentialStore: any CredentialStore = AppCredentialStore(),
    openRouterDefaultModelID: String? = nil,
    openRouterSpokenModelID: String? = nil,
    openRouterEditModelID: String? = nil,
    openRouterEditRequestPolicy: OpenRouterRequestPolicy? = nil,
    openRouterEditSupportedParameters: Set<String>? = nil,
    openRouterEditReasoningSupportedEfforts: Set<String>? = nil
  ) throws -> AppBackendRuntime {
    let registry = ProviderRegistry(allowsDevelopmentProfiles: allowsDevelopmentProfiles)
    var profile = try registry.profile(id: profileID ?? ProcessInfo.processInfo.environment["VOCAL_REVIEW_PROFILE"])
    profile = profile.applyingBrainModelOverrides(
      defaultModelID: openRouterDefaultModelID ?? ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_MODEL"],
      spokenModelID: openRouterSpokenModelID ?? ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL"],
      editModelID: openRouterEditModelID ?? ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_EDIT_MODEL"] ?? ProcessInfo.processInfo.environment["VOCAL_REVIEW_EDIT_MODEL"],
      providerID: ProviderID.openRouter
    )
    profile = profile.applyingDeterministicPolicyMode(
      ProcessInfo.processInfo.environment["VOCAL_REVIEW_DETERMINISTIC_POLICY_MODE"]
    )
    if !useLocalVoice {
      profile.voice = .textOnly
    }

    let session = ReviewSession.previewStageA()
    let store = JSONSessionStore(rootURL: JSONSessionStore.defaultRootURL)
    let brain = try blockingAwait {
      try await BrainProviderFactory(
        credentialStore: credentialStore,
        openRouterOptions: OpenRouterProviderOptions(
          editRequestPolicy: openRouterEditRequestPolicy ?? .named(ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_EDIT_POLICY"]),
          editSupportedParameters: openRouterEditSupportedParameters,
          editReasoningSupportedEfforts: openRouterEditReasoningSupportedEfforts
        )
      ).makeBrain(profile: profile)
    }
    let voiceFactory = VoiceProviderFactory()
    let turnControllerProvider = try voiceFactory.makeTurnControllerProvider(profile: profile)
    let speechSynthesizer = try voiceFactory.makeSpeechSynthesizer(profile: profile)
    let omniFocusClient = OmniFocusAutomationClient()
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
          omniFocus: omniFocusClient,
          obsidian: obsidianClient,
          contextStore: operationContext
        )
      ),
      profile: profile,
      auditURL: auditURL
    )

    let reviewDataLoader: @Sendable () async throws -> (focusObjects: [FocusObject], availableTags: [OmniFocusTagSnapshot], routingDestinations: [RoutingDestinationSnapshot], githubRepositories: [GitHubRepositorySnapshot]) = {
      let loadedProjects = try await omniFocusClient.loadActiveProjects()
      let projects = await projectsWithObsidianExcerpts(
        loadedProjects,
        obsidianClient: obsidianClient
      )
      await operationContext.replaceProjects(projects)
      let projectFocusObjects = projects.map(FocusObject.project)
      let loadedInboxTasks = try await omniFocusClient.loadRemainingInboxTasks()
      let inboxFocusObjects = loadedInboxTasks.map(FocusObject.inboxItem)
      let focusObjects = projectFocusObjects + inboxFocusObjects
      let tags = try await omniFocusClient.loadTags()
      let routingDestinations = try await omniFocusClient.loadRoutingDestinations()
      let githubRepositories = Self.loadLocalGitHubRepositories()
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
      speechSynthesizer: speechSynthesizer,
      reviewDataLoader: reviewDataLoader,
      microphonePermissionStatusProvider: voiceFactory.microphonePermissionStatusProvider(profile: profile),
      microphonePermissionRequester: voiceFactory.microphonePermissionRequester(profile: profile),
      auditURL: auditURL,
      profile: profile
    )
  }

  public static func makeReplayBackend(
    profileID: String,
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    sessionFactory: () -> ReviewSession = { ReviewSession.previewStageA() },
    openRouterOptions: OpenRouterProviderOptions? = nil
  ) async throws -> InProcessReviewBackend {
    let registry = ProviderRegistry(allowsDevelopmentProfiles: true)
    let profile = try registry.profile(id: profileID).applyingBrainModelOverrides(
      defaultModelID: ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_MODEL"],
      spokenModelID: ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL"],
      editModelID: ProcessInfo.processInfo.environment["VOCAL_REVIEW_OPENROUTER_EDIT_MODEL"] ?? ProcessInfo.processInfo.environment["VOCAL_REVIEW_EDIT_MODEL"],
      providerID: ProviderID.openRouter
    ).applyingDeterministicPolicyMode(
      ProcessInfo.processInfo.environment["VOCAL_REVIEW_DETERMINISTIC_POLICY_MODE"]
    )
    return try await makeReplayBackend(
      profile: profile,
      credentialStore: credentialStore,
      sessionFactory: sessionFactory,
      openRouterOptions: openRouterOptions
    )
  }

  public static func makeReplayBackend(
    profile: RuntimeProfile,
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    sessionFactory: () -> ReviewSession = { ReviewSession.previewStageA() },
    openRouterOptions: OpenRouterProviderOptions? = nil
  ) async throws -> InProcessReviewBackend {
    let session = sessionFactory()
    let brain = try await BrainProviderFactory(
      credentialStore: credentialStore,
      openRouterOptions: openRouterOptions
    ).makeBrain(profile: profile)
    return InProcessReviewBackend(
      session: session,
      brain: brain,
      store: InMemorySessionStore(session: session),
      commitCoordinator: CommitCoordinator(applier: PreviewBackendOperationApplier()),
      profile: profile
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
    let basePath = environment["VOCAL_REVIEW_GITHUB_REPOS_DIR"]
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
