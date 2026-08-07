import Foundation
import PithCore
import PithIntegrations

public enum RealtimeReviewVoiceState: Sendable, Equatable {
  case idle
  case listening
  case thinking
  case speaking
}

public enum RealtimeReviewSessionEvent: Sendable, Equatable {
  case state(RealtimeReviewVoiceState)
  case userTranscript(String, isFinal: Bool)
  case assistantTranscript(String, isFinal: Bool)
  case snapshot(ReviewSnapshot)
  case error(String)
}

public protocol RealtimeReviewSessionControlling: Sendable {
  var events: AsyncStream<RealtimeReviewSessionEvent> { get }
  func connect() async throws
  func speak(_ text: String) async throws
  func startListening() async throws
  func finishListening() async throws
  func interrupt() async
  func close() async
}

public actor OpenAIRealtimeReviewSessionController: RealtimeReviewSessionControlling {
  public nonisolated let events: AsyncStream<RealtimeReviewSessionEvent>

  private let eventContinuation: AsyncStream<RealtimeReviewSessionEvent>.Continuation
  private let backend: any ReviewBackend
  private let profile: RuntimeProfile
  private let credentialStore: any CredentialStore
  private let audio: any RealtimeAudioControlling
  private let session: URLSession

  private var task: URLSessionWebSocketTask?
  private var receiveTask: Task<Void, Never>?
  private var isConnecting = false
  private var isClosed = false
  private var connectWaiters: [CheckedContinuation<Void, Error>] = []
  private var audioAppendTask: Task<Void, Never>?
  private var audioAppendContinuation: AsyncStream<Data>.Continuation?
  private var handledFunctionCalls = Set<String>()
  private var assistantTranscript = ""
  private var userTranscript = ""
  private var captureIsActive = false
  private var responseInFlight = false
  /// Set on barge-in (user speech started while a response streams): late audio deltas from
  /// the cancelled response must not replay over the user or flip the UI back to speaking.
  private var suppressResponseAudio = false
  /// Invalidates in-flight playback-completion waits when a newer response/listen cycle starts.
  private var playbackCompletionGeneration: UInt64 = 0
  private var accumulatedCostUSD: Double = 0
  private var costWarningIssued = false

  /// Session cost guard from the test-version plan: warn once at $7, hard-stop at $10.
  static let costWarnThresholdUSD: Double = 7
  static let costStopThresholdUSD: Double = 10

  public init(
    backend: any ReviewBackend,
    profile: RuntimeProfile,
    credentialStore: any CredentialStore = AppCredentialStore(),
    audio: any RealtimeAudioControlling = RealtimeAudioEngine(),
    session: URLSession = .openAIRealtime
  ) {
    self.backend = backend
    self.profile = profile
    self.credentialStore = credentialStore
    self.audio = audio
    self.session = session
    let pair = AsyncStream<RealtimeReviewSessionEvent>.makeStream()
    events = pair.stream
    eventContinuation = pair.continuation
  }

  public func connect() async throws {
    guard task == nil else { return }
    if isConnecting {
      try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
        connectWaiters.append(continuation)
      }
      return
    }

    isConnecting = true
    do {
      let apiKey = try await requiredCredential("OPENAI_API_KEY")
      let websocket = session.webSocketTask(with: request(apiKey: apiKey))
      task = websocket
      websocket.resume()
      receiveTask = Task { [weak self] in
        await self?.receiveLoop()
      }
      try await send(sessionUpdateEvent())
      isConnecting = false
      resumeConnectWaiters()
    } catch {
      isConnecting = false
      resumeConnectWaiters(throwing: error)
      throw error
    }
  }

  public func speak(_ text: String) async throws {
    try await connect()
    assistantTranscript = ""
    suppressResponseAudio = false
    playbackCompletionGeneration &+= 1
    eventContinuation.yield(.state(.speaking))
    try await send(
      OpenAIRealtimeResponseCreateClientEvent(
        instructions: "Say exactly this Pith coach line and nothing else:\n\(text)",
        outputModalities: ["audio"],
        toolChoice: "none",
        input: []
      )
    )
    // Optimistic: mark the response in flight now, not on the server's response.created
    // round-trip, so an immediate interrupt/startListening can cancel it. A premature
    // response.cancel is answered with a benign "no active response" error we already filter.
    responseInFlight = true
  }

  public func startListening() async throws {
    try await connect()
    guard !captureIsActive else { return }
    await audio.stopPlayback()
    if responseInFlight {
      try? await send(OpenAIRealtimeResponseCancelClientEvent())
    }
    let audioStream = AsyncStream<Data>.makeStream()
    audioAppendContinuation = audioStream.continuation
    audioAppendTask = Task { [weak self, stream = audioStream.stream] in
      for await data in stream {
        await self?.appendAudio(data)
      }
    }
    captureIsActive = true
    eventContinuation.yield(.state(.listening))
    do {
      try await audio.startCapture { data in
        audioStream.continuation.yield(data)
      }
    } catch {
      audioStream.continuation.finish()
      audioAppendTask?.cancel()
      audioAppendTask = nil
      audioAppendContinuation = nil
      captureIsActive = false
      eventContinuation.yield(.state(.idle))
      throw error
    }
  }

  public func finishListening() async throws {
    await audio.stopCapture()
    audioAppendContinuation?.finish()
    audioAppendContinuation = nil
    audioAppendTask?.cancel()
    audioAppendTask = nil
    captureIsActive = false
  }

  public func interrupt() async {
    await audio.stopCapture()
    await audio.stopPlayback()
    playbackCompletionGeneration &+= 1
    suppressResponseAudio = true
    audioAppendContinuation?.finish()
    audioAppendContinuation = nil
    audioAppendTask?.cancel()
    audioAppendTask = nil
    captureIsActive = false
    if responseInFlight {
      try? await send(OpenAIRealtimeResponseCancelClientEvent())
    }
    responseInFlight = false
    eventContinuation.yield(.state(.idle))
  }

  public func close() async {
    isClosed = true
    playbackCompletionGeneration &+= 1
    receiveTask?.cancel()
    receiveTask = nil
    await audio.stopCapture()
    await audio.stopPlayback()
    audioAppendContinuation?.finish()
    audioAppendContinuation = nil
    audioAppendTask?.cancel()
    audioAppendTask = nil
    captureIsActive = false
    responseInFlight = false
    isConnecting = false
    resumeConnectWaiters(throwing: CancellationError())
    task?.cancel(with: .normalClosure, reason: nil)
    task = nil
    eventContinuation.yield(.state(.idle))
  }

  private func appendAudio(_ data: Data) async {
    do {
      try await send(OpenAIRealtimeInputAudioAppendClientEvent(pcm16Data: data))
    } catch {
      eventContinuation.yield(.error(error.localizedDescription))
    }
  }

  private func receiveLoop() async {
    while !Task.isCancelled {
      guard let websocket = task else { return }
      do {
        let message = try await websocket.receive()
        let data = try data(from: message)
        let event = try OpenAIRealtimeServerEvent.decode(from: data)
        do {
          try await handle(event)
        } catch is CancellationError {
          return
        } catch {
          // Handler errors (malformed event payloads, a failed send, an unplayable audio
          // chunk) are per-event problems. Surface them and keep the session alive — only
          // socket-level failures below tear the session down.
          eventContinuation.yield(.error(error.localizedDescription))
        }
      } catch is CancellationError {
        return
      } catch {
        if isClosed {
          // close() cancels the socket out from under a blocked receive(); that throw is
          // expected teardown, not an error the user should see.
          return
        }
        await audio.stopCapture()
        await audio.stopPlayback()
        audioAppendContinuation?.finish()
        audioAppendContinuation = nil
        audioAppendTask?.cancel()
        audioAppendTask = nil
        captureIsActive = false
        responseInFlight = false
        isConnecting = false
        resumeConnectWaiters(throwing: error)
        self.task?.cancel(with: .goingAway, reason: nil)
        self.task = nil
        receiveTask = nil
        eventContinuation.yield(.error(error.localizedDescription))
        eventContinuation.yield(.state(.idle))
        return
      }
    }
  }

  private func handle(_ event: OpenAIRealtimeServerEvent) async throws {
    switch event {
    case .responseOutputAudioDelta(let audioDelta):
      guard !suppressResponseAudio else { return }
      if let data = Data(base64Encoded: audioDelta.delta) {
        eventContinuation.yield(.state(.speaking))
        try await audio.playPCM16(data)
      }
    case .responseOutputAudioTranscriptDelta(let transcript):
      assistantTranscript += transcript.delta
      eventContinuation.yield(.assistantTranscript(assistantTranscript, isFinal: false))
    case .responseOutputAudioTranscriptDone(let transcript):
      let final = transcript.transcript ?? assistantTranscript
      assistantTranscript = final
      eventContinuation.yield(.assistantTranscript(final, isFinal: true))
    case .conversationInputAudioTranscriptDelta(let transcript):
      // Deltas are fragments; accumulate so the draft box shows the whole utterance so far.
      userTranscript += transcript.delta
      eventContinuation.yield(.userTranscript(userTranscript, isFinal: false))
    case .conversationInputAudioTranscriptCompleted(let transcript):
      userTranscript = ""
      eventContinuation.yield(.userTranscript(transcript.transcript, isFinal: true))
    case .responseFunctionCallArgumentsDone(let done):
      try await handleFunctionCall(
        name: done.name ?? done.item?.name,
        callID: done.callID ?? done.item?.callID ?? done.itemID,
        arguments: done.arguments ?? done.item?.arguments
      )
    case .responseOutputItemDone(let done):
      guard done.item.type == "function_call" else { return }
      try await handleFunctionCall(
        name: done.item.name,
        callID: done.item.callID ?? done.item.id,
        arguments: done.item.arguments
      )
    case .responseDone(let response):
      responseInFlight = false
      await applyCostGuard(response.usage)
      let containsFunctionCall = response.output.contains { $0.type == "function_call" }
      for item in response.output where item.type == "function_call" {
        try await handleFunctionCall(
          name: item.name,
          callID: item.callID ?? item.id,
          arguments: item.arguments
        )
      }
      if containsFunctionCall {
        return
      }
      if !response.outputText.isEmpty {
        eventContinuation.yield(.assistantTranscript(response.outputText, isFinal: true))
      }
      // Audio generation outruns real-time playback: response.done routinely arrives with
      // seconds of audio still queued. Waiting here would block the receive loop — barge-in
      // (speech_started) and errors would sit unprocessed until playback drained. Wait off
      // the loop; the generation counter discards the yield if a newer cycle started.
      playbackCompletionGeneration &+= 1
      let generation = playbackCompletionGeneration
      Task { [weak self] in
        await self?.completeResponsePlayback(generation: generation)
      }
    case .error(let error):
      if error.message.localizedCaseInsensitiveContains("no active response") {
        return
      }
      eventContinuation.yield(.error(error.message))
      eventContinuation.yield(.state(.idle))
    case .inputAudioBufferSpeechStarted:
      // Barge-in: kill the in-flight response server-side, stop local playback, and suppress
      // any late audio deltas from the cancelled response so they don't replay over the user.
      if responseInFlight {
        try? await send(OpenAIRealtimeResponseCancelClientEvent())
        responseInFlight = false
      }
      suppressResponseAudio = true
      playbackCompletionGeneration &+= 1
      await audio.stopPlayback()
      assistantTranscript = ""
      userTranscript = ""
      eventContinuation.yield(.state(.listening))
    case .inputAudioBufferSpeechStopped:
      eventContinuation.yield(.state(.thinking))
    case .responseCreated:
      responseInFlight = true
      suppressResponseAudio = false
    case .responseOutputTextDelta,
         .responseOutputAudioDone,
         .responseOutputItemAdded,
         .responseFunctionCallArgumentsDelta,
         .inputAudioBufferCommitted,
         .inputAudioBufferCleared,
         .sessionReady,
         .rateLimitsUpdated,
         .unknown:
      return
    }
  }

  private func completeResponsePlayback(generation: UInt64) async {
    await audio.waitForPlaybackToFinish()
    guard generation == playbackCompletionGeneration, !isClosed, task != nil else { return }
    eventContinuation.yield(.state(captureIsActive ? .listening : .idle))
  }

  private func applyCostGuard(_ usage: OpenAIRealtimeUsage?) async {
    guard let usage else { return }
    accumulatedCostUSD += usage.estimatedCostUSD(pricing: .gptRealtime2)
    if accumulatedCostUSD >= Self.costStopThresholdUSD {
      eventContinuation.yield(.error(String(
        format: "Realtime session stopped: estimated cost $%.2f reached the $%.0f limit.",
        accumulatedCostUSD,
        Self.costStopThresholdUSD
      )))
      await close()
      return
    }
    if !costWarningIssued, accumulatedCostUSD >= Self.costWarnThresholdUSD {
      costWarningIssued = true
      eventContinuation.yield(.error(String(
        format: "Realtime session cost estimate is $%.2f — the session stops at $%.0f.",
        accumulatedCostUSD,
        Self.costStopThresholdUSD
      )))
    }
  }

  private func resumeConnectWaiters(throwing error: Error? = nil) {
    let waiters = connectWaiters
    connectWaiters = []
    for waiter in waiters {
      if let error {
        waiter.resume(throwing: error)
      } else {
        waiter.resume()
      }
    }
  }

  private func handleFunctionCall(name: String?, callID: String?, arguments: String?) async throws {
    guard name == "submit_review_turn",
          let callID,
          !handledFunctionCalls.contains(callID) else {
      return
    }
    handledFunctionCalls.insert(callID)

    // Malformed arguments are a model slip, not a session-fatal error: answer the call with
    // a retry prompt so the conversation continues instead of tearing the socket down.
    let utterance: String
    do {
      utterance = try Self.decodeSubmitReviewTurnArguments(arguments)
        .trimmingCharacters(in: .whitespacesAndNewlines)
    } catch {
      try await sendFunctionOutput(callID: callID, speakExactly: "I did not catch that. Please say it again.", snapshot: nil)
      return
    }
    guard !utterance.isEmpty else {
      try await sendFunctionOutput(callID: callID, speakExactly: "I did not catch that. Please say it again.", snapshot: nil)
      return
    }

    do {
      let output = try await backend.submitText(utterance, asrConfidence: 1)
      eventContinuation.yield(.snapshot(output.snapshot))
      var speakExactly = output.spokenReply
      var snapshot = output.snapshot
      if output.requestsCommit {
        let commit = try await backend.commitStage()
        snapshot = commit.snapshot
        let reviewCount = commit.reviewBookkeepingOperations.count
        let reviewSummary = reviewCount == 0 ? "" : "; marked \(reviewCount) project\(reviewCount == 1 ? "" : "s") reviewed"
        speakExactly = "Committed \(commit.appliedOperations.count) staged change\(commit.appliedOperations.count == 1 ? "" : "s")\(reviewSummary)."
        eventContinuation.yield(.snapshot(snapshot))
      }
      try await sendFunctionOutput(callID: callID, speakExactly: speakExactly, snapshot: snapshot)
    } catch {
      try await sendFunctionOutput(
        callID: callID,
        speakExactly: "\(error.localizedDescription) No changes were staged.",
        snapshot: nil
      )
      eventContinuation.yield(.error(error.localizedDescription))
    }
  }

  private func sendFunctionOutput(callID: String, speakExactly: String, snapshot: ReviewSnapshot?) async throws {
    let payload = RealtimeSubmitReviewTurnOutput(
      speakExactly: speakExactly,
      stage: snapshot?.stage.rawValue,
      stagedOperationCount: snapshot?.stagedOperations.count
    )
    let outputData = try JSONEncoder().encode(payload)
    let output = String(data: outputData, encoding: .utf8) ?? #"{"speak_exactly":"OK."}"#
    try await send(OpenAIRealtimeFunctionCallOutputClientEvent(callID: callID, output: output))
    assistantTranscript = ""
    suppressResponseAudio = false
    playbackCompletionGeneration &+= 1
    eventContinuation.yield(.state(.speaking))
    try await send(
      OpenAIRealtimeResponseCreateClientEvent(
        instructions: "Read the function result's speak_exactly field verbatim. Do not add any words.",
        outputModalities: ["audio"],
        toolChoice: "none"
      )
    )
    responseInFlight = true
  }

  private func send<T: Encodable>(_ event: T) async throws {
    guard let task else {
      throw OpenAIRealtimeClientError.unsupportedMessage
    }
    let data = try JSONEncoder().encode(event)
    guard let string = String(data: data, encoding: .utf8) else {
      throw OpenAIRealtimeClientError.invalidEventEncoding
    }
    try await task.send(.string(string))
  }

  private func request(apiKey: String) -> URLRequest {
    var components = URLComponents(string: "wss://api.openai.com/v1/realtime")!
    components.queryItems = [
      URLQueryItem(name: "model", value: profile.spokenBrain.modelID ?? "gpt-realtime-2")
    ]
    var request = URLRequest(url: components.url!)
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    return request
  }

  private func sessionUpdateEvent() -> OpenAIRealtimeSessionUpdateClientEvent {
    OpenAIRealtimeSessionUpdateClientEvent(
      session: OpenAIRealtimeSessionConfiguration(
        model: profile.spokenBrain.modelID ?? "gpt-realtime-2",
        instructions: Self.instructions,
        voice: "marin",
        tools: [Self.submitReviewTurnTool],
        toolChoice: "auto"
      )
    )
  }

  private func requiredCredential(_ name: String) async throws -> String {
    guard let value = try await credentialStore.credential(named: name), !value.isEmpty else {
      throw CredentialStoreError.missingCredential(name)
    }
    return value
  }

  private func data(from message: URLSessionWebSocketTask.Message) throws -> Data {
    switch message {
    case .data(let data):
      return data
    case .string(let string):
      guard let data = string.data(using: .utf8) else {
        throw OpenAIRealtimeClientError.invalidEventEncoding
      }
      return data
    @unknown default:
      throw OpenAIRealtimeClientError.unsupportedMessage
    }
  }

  private static func decodeSubmitReviewTurnArguments(_ arguments: String?) throws -> String {
    guard let arguments,
          let data = arguments.data(using: .utf8) else {
      throw RealtimeReviewSessionError.invalidFunctionArguments
    }
    let payload = try JSONDecoder().decode(SubmitReviewTurnArguments.self, from: data)
    return payload.utterance
  }

  private static let instructions = """
  You are Pith's realtime voice layer for a GTD weekly review.
  Listen to the user's audio directly. When the user gives a review answer, decision, correction, navigation request, or commit answer, call submit_review_turn exactly once with the words you heard.
  Do not stage or commit anything yourself. The local Pith backend owns the ledger, validation, and commit gate.
  After the client returns a function result, read the speak_exactly field verbatim.
  Keep speech calm and brief.
  """

  private static let submitReviewTurnTool = OpenAIRealtimeFunctionTool(
    name: "submit_review_turn",
    description: "Submit the user's exact review-turn words to the local Pith backend.",
    parameters: .object([
      "type": .string("object"),
      "additionalProperties": .bool(false),
      "required": .array([.string("utterance")]),
      "properties": .object([
        "utterance": .object([
          "type": .string("string"),
          "description": .string("The exact words the user said for this Pith review turn.")
        ])
      ])
    ])
  )
}

extension URLSession {
  /// Dedicated session for long-lived Realtime WebSockets. `.llmDefault` is tuned for HTTP
  /// turns — its `timeoutIntervalForResource` (300s) hard-kills ANY task, including a live
  /// WebSocket, after 5 minutes, and its 120s request timeout kills quiet stretches (mic off,
  /// user reading). A weekly review needs the socket to survive for an hour-plus of mixed
  /// activity and silence.
  public static let openAIRealtime: URLSession = {
    let configuration = URLSessionConfiguration.default
    configuration.timeoutIntervalForRequest = 60 * 60 * 2
    configuration.timeoutIntervalForResource = 60 * 60 * 4
    return URLSession(configuration: configuration)
  }()
}

public enum RealtimeReviewSessionError: Error, LocalizedError, Equatable {
  case invalidFunctionArguments

  public var errorDescription: String? {
    switch self {
    case .invalidFunctionArguments:
      "Realtime function call did not include valid review-turn arguments."
    }
  }
}

private struct SubmitReviewTurnArguments: Decodable {
  var utterance: String
}

private struct RealtimeSubmitReviewTurnOutput: Encodable {
  var speakExactly: String
  var stage: String?
  var stagedOperationCount: Int?

  private enum CodingKeys: String, CodingKey {
    case speakExactly = "speak_exactly"
    case stage
    case stagedOperationCount = "staged_operation_count"
  }
}
