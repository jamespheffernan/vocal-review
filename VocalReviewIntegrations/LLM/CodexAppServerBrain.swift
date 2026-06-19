import Foundation
import VocalReviewCore

public struct CodexAppServerBrain: LLMBrain {
  public struct Configuration: Sendable {
    public var codexExecutableURL: URL
    public var model: String
    public var cwd: String
    public var timeout: Duration
    public var instructions: String

    public init(
      codexExecutableURL: URL = Self.defaultCodexExecutableURL,
      model: String = "gpt-5.5",
      cwd: String = ProcessInfo.processInfo.environment["VOCAL_REVIEW_CODEX_CWD"] ?? FileManager.default.currentDirectoryPath,
      timeout: Duration = .seconds(45),
      instructions: String = SubmitTurnPrompt.defaultInstructions
    ) {
      self.codexExecutableURL = codexExecutableURL
      self.model = model
      self.cwd = cwd
      self.timeout = timeout
      self.instructions = instructions
    }

    public static var defaultCodexExecutableURL: URL {
      let candidates = [
        "/opt/homebrew/bin/codex",
        "/usr/local/bin/codex",
        "/usr/bin/codex"
      ]
      if let path = candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) }) {
        return URL(fileURLWithPath: path)
      }
      return URL(fileURLWithPath: "/opt/homebrew/bin/codex")
    }
  }

  private let session: CodexAppServerSession

  public init(configuration: Configuration = .init()) {
    session = CodexAppServerSession(configuration: configuration)
  }

  public func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    try await session.submitTurn(context)
  }
}

public enum CodexAppServerBrainError: Error, LocalizedError, Equatable {
  case codexExecutableMissing(String)
  case invalidOutputText
  case invalidResponse(String)
  case appServerError(String)
  case turnFailed(String)
  case timedOut

  public var errorDescription: String? {
    switch self {
    case .codexExecutableMissing(let path):
      "Codex executable is missing at \(path)."
    case .invalidOutputText:
      "Codex App Server returned output that was not valid submit_turn JSON."
    case .invalidResponse(let detail):
      "Codex App Server returned an invalid response: \(detail)"
    case .appServerError(let message):
      "Codex App Server error: \(message)"
    case .turnFailed(let message):
      "Codex App Server turn failed: \(message)"
    case .timedOut:
      "Codex App Server turn timed out."
    }
  }
}

private actor CodexAppServerSession {
  private let configuration: CodexAppServerBrain.Configuration
  private var runtime: CodexAppServerRuntime?
  private var threadID: String?

  init(configuration: CodexAppServerBrain.Configuration) {
    self.configuration = configuration
  }

  func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    let timeoutTask = Task { [configuration] in
      do {
        try await Task.sleep(for: configuration.timeout)
        await self.resetRuntime(error: CodexAppServerBrainError.timedOut)
      } catch is CancellationError {
        return
      } catch {
        return
      }
    }
    do {
      let runtime = try await self.ensureRuntime()
      let threadID = try await self.ensureThreadID(runtime: runtime)
      let resultText = try await runtime.startTurn(threadID: threadID, context: context)
      timeoutTask.cancel()
      return try SubmitTurnResultTextDecoder.decode(resultText)
    } catch {
      timeoutTask.cancel()
      await resetRuntime(error: error)
      throw error
    }
  }

  private func ensureRuntime() async throws -> CodexAppServerRuntime {
    if let runtime, await runtime.isRunning {
      return runtime
    }

    let runtime = CodexAppServerRuntime(configuration: configuration)
    try await runtime.start()
    self.runtime = runtime
    threadID = nil
    try await runtime.initialize()
    return runtime
  }

  private func ensureThreadID(runtime: CodexAppServerRuntime) async throws -> String {
    if let threadID {
      return threadID
    }
    let threadID = try await runtime.startThread()
    self.threadID = threadID
    return threadID
  }

  private func resetRuntime(error: Error = CodexAppServerBrainError.turnFailed("Codex App Server stopped.")) async {
    if let runtime {
      await runtime.stop(error: error)
    }
    runtime = nil
    threadID = nil
  }
}

private actor CodexAppServerRuntime {
  private let configuration: CodexAppServerBrain.Configuration
  private var process: Process?
  private var inputHandle: FileHandle?
  private var stdoutBuffer = Data()
  private var nextRequestID = 1
  private var pendingRequests: [Int: CheckedContinuation<Data, Error>] = [:]
  private var completionContinuation: CheckedContinuation<String, Error>?
  private var bufferedCompletion: Result<String, Error>?
  private var stdoutTask: Task<Void, Never>?
  private var finalText = ""
  private var lastError: String?

  init(configuration: CodexAppServerBrain.Configuration) {
    self.configuration = configuration
  }

  var isRunning: Bool {
    process?.isRunning == true && inputHandle != nil
  }

  func start() throws {
    let path = configuration.codexExecutableURL.path
    guard FileManager.default.isExecutableFile(atPath: path) else {
      throw CodexAppServerBrainError.codexExecutableMissing(path)
    }

    let process = Process()
    process.executableURL = configuration.codexExecutableURL
    process.arguments = ["app-server", "--listen", "stdio://"]
    process.environment = ProcessInfo.processInfo.environment

    let input = Pipe()
    let output = Pipe()
    let error = Pipe()
    process.standardInput = input
    process.standardOutput = output
    process.standardError = error

    // Yielding into an AsyncStream keeps the chunks ordered; spawning a Task per
    // chunk would let later chunks overtake earlier ones and corrupt the
    // newline-delimited JSON-RPC stream.
    let (stdoutChunks, stdoutContinuation) = AsyncStream.makeStream(of: Data.self)
    output.fileHandleForReading.readabilityHandler = { handle in
      let data = handle.availableData
      guard !data.isEmpty else { return }
      stdoutContinuation.yield(data)
    }
    stdoutTask = Task { [weak self] in
      for await chunk in stdoutChunks {
        await self?.receiveStdout(chunk)
      }
    }
    error.fileHandleForReading.readabilityHandler = { handle in
      _ = handle.availableData
    }

    try process.run()
    self.process = process
    self.inputHandle = input.fileHandleForWriting
  }

  func stop(error stopError: Error = CodexAppServerBrainError.turnFailed("Codex App Server stopped.")) {
    if let output = process?.standardOutput as? Pipe {
      output.fileHandleForReading.readabilityHandler = nil
    }
    if let error = process?.standardError as? Pipe {
      error.fileHandleForReading.readabilityHandler = nil
    }
    stdoutTask?.cancel()
    stdoutTask = nil
    bufferedCompletion = nil
    let turnContinuation = completionContinuation
    completionContinuation = nil
    turnContinuation?.resume(throwing: stopError)
    let requestContinuations = pendingRequests.values
    pendingRequests.removeAll()
    for continuation in requestContinuations {
      continuation.resume(throwing: stopError)
    }
    inputHandle?.closeFile()
    if process?.isRunning == true {
      process?.terminate()
    }
    process = nil
    inputHandle = nil
  }

  func initialize() async throws {
    _ = try await request(method: "initialize", params: .object([
      "clientInfo": .object([
        "name": .string("vocal-review"),
        "title": .string("Vocal Review"),
        "version": .string("0.1.0")
      ]),
      "capabilities": .object([
        "experimentalApi": .bool(true),
        "requestAttestation": .bool(false),
        "optOutNotificationMethods": .array([])
      ])
    ]))
  }

  func startThread() async throws -> String {
    let data = try await request(method: "thread/start", params: .object([
      "model": .string(configuration.model),
      "cwd": .string(configuration.cwd),
      "approvalPolicy": .string("never"),
      "approvalsReviewer": .string("user"),
      "sandbox": .string("read-only"),
      "baseInstructions": .string(configuration.instructions),
      "developerInstructions": .string("""
      You are the Vocal Review submit_turn backend. Return only JSON that matches the requested output schema. Do not call tools. Do not edit files. Do not claim staged changes are saved.
      """),
      "personality": .string("none"),
      "ephemeral": .bool(true),
      "serviceName": .string("vocal-review")
    ]))
    let response = try JSONDecoder.vocalReview.decode(ThreadStartResponse.self, from: data)
    return response.thread.id
  }

  func startTurn(threadID: String, context: TurnContextEnvelope) async throws -> String {
    let contextData = try JSONEncoder.vocalReview.encode(context)
    let contextJSON = String(data: contextData, encoding: .utf8) ?? "{}"
    finalText = ""
    lastError = nil
    bufferedCompletion = nil

    _ = try await request(method: "turn/start", params: .object([
      "threadId": .string(threadID),
      "input": .array([
        .object([
          "type": .string("text"),
          "text": .string("submit_turn context JSON:\n\(contextJSON)"),
          "text_elements": .array([])
        ])
      ]),
      "approvalPolicy": .string("never"),
      "approvalsReviewer": .string("user"),
      "sandboxPolicy": .object([
        "type": .string("readOnly"),
        "networkAccess": .bool(false)
      ]),
      "model": .string(configuration.model),
      "effort": .string("low"),
      "personality": .string("none"),
      "outputSchema": SubmitTurnJSONSchema.schema
    ]))

    return try await withCheckedThrowingContinuation { continuation in
      // turn/completed can land between the turn/start response and this point;
      // resume from the buffered result instead of waiting forever.
      if let buffered = bufferedCompletion {
        bufferedCompletion = nil
        continuation.resume(with: buffered)
      } else {
        completionContinuation = continuation
      }
    }
  }

  private func request(method: String, params: JSONValue) async throws -> Data {
    let requestID = nextRequestID
    nextRequestID += 1

    let envelope: JSONValue = .object([
      "jsonrpc": .string("2.0"),
      "id": .number(Double(requestID)),
      "method": .string(method),
      "params": params
    ])
    var data = try JSONEncoder.vocalReview.encode(envelope)
    data.append(0x0A)

    return try await withCheckedThrowingContinuation { continuation in
      pendingRequests[requestID] = continuation
      inputHandle?.write(data)
    }
  }

  private func receiveStdout(_ data: Data) {
    stdoutBuffer.append(data)
    let newline = Data([0x0A])
    while let range = stdoutBuffer.range(of: newline) {
      let line = stdoutBuffer[..<range.lowerBound]
      stdoutBuffer.removeSubrange(...range.lowerBound)
      handleLine(Data(line))
    }
  }

  private func handleLine(_ data: Data) {
    guard !data.isEmpty else { return }
    guard
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else {
      return
    }

    if let requestID = (object["id"] as? NSNumber)?.intValue {
      resolveRequest(id: requestID, object: object)
      return
    }

    guard let method = object["method"] as? String else { return }
    let params = object["params"] as? [String: Any]
    switch method {
    case "item/agentMessage/delta":
      if let delta = params?["delta"] as? String {
        finalText += delta
      }
    case "item/completed":
      if
        let item = params?["item"] as? [String: Any],
        item["type"] as? String == "agentMessage",
        item["phase"] as? String == "final_answer",
        let text = item["text"] as? String
      {
        finalText = text
      }
    case "error":
      if let error = params?["error"] as? [String: Any], let message = error["message"] as? String {
        lastError = message
      }
    case "turn/completed":
      let turn = params?["turn"] as? [String: Any]
      let status = turn?["status"] as? String
      let result: Result<String, Error> = status == "completed"
        ? .success(finalText)
        : .failure(CodexAppServerBrainError.turnFailed(lastError ?? status ?? "unknown"))
      if let continuation = completionContinuation {
        completionContinuation = nil
        continuation.resume(with: result)
      } else {
        bufferedCompletion = result
      }
    default:
      break
    }
  }

  private func resolveRequest(id: Int, object: [String: Any]) {
    guard let continuation = pendingRequests.removeValue(forKey: id) else { return }
    if let error = object["error"] {
      continuation.resume(throwing: CodexAppServerBrainError.appServerError("\(error)"))
      return
    }
    let result = object["result"] ?? [:]
    guard JSONSerialization.isValidJSONObject(result),
          let data = try? JSONSerialization.data(withJSONObject: result)
    else {
      continuation.resume(throwing: CodexAppServerBrainError.invalidResponse("\(result)"))
      return
    }
    continuation.resume(returning: data)
  }
}

private struct ThreadStartResponse: Decodable {
  var thread: ThreadReference
}

private struct ThreadReference: Decodable {
  var id: String
}
