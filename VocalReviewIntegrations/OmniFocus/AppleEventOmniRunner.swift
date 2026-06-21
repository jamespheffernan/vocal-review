import Foundation
import Darwin

public protocol OmniFocusScriptRunner: Sendable {
  func evaluateJavaScript(_ source: String) async throws -> String
  func executeAppleScript(_ source: String) async throws -> String
}

private actor AppleEventOmniQueue {
  func execute(_ source: String) throws -> String {
    var error: NSDictionary?
    guard let script = NSAppleScript(source: source) else {
      throw AppleEventRunnerError.couldNotCreateScript
    }
    let descriptor = script.executeAndReturnError(&error)
    if let error {
      throw AppleEventRunnerError.executionFailed(String(describing: error))
    }
    return descriptor.stringValue ?? ""
  }
}

private actor AppleEventOmniSubprocessQueue {
  func execute(_ source: String, timeoutSeconds: TimeInterval) throws -> String {
    let process = Process()
    let standardInput = Pipe()
    let standardOutput = Pipe()
    let standardError = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
    process.arguments = ["-"]
    process.standardInput = standardInput
    process.standardOutput = standardOutput
    process.standardError = standardError

    try process.run()
    guard let data = source.data(using: .utf8) else {
      throw AppleEventRunnerError.couldNotEncodeScript
    }
    standardInput.fileHandleForWriting.write(data)
    try? standardInput.fileHandleForWriting.close()

    let deadline = Date().addingTimeInterval(max(1, timeoutSeconds))
    while process.isRunning {
      if Date() >= deadline {
        process.terminate()
        Thread.sleep(forTimeInterval: 0.2)
        if process.isRunning {
          kill(process.processIdentifier, SIGKILL)
        }
        throw AppleEventRunnerError.timedOut(timeoutSeconds)
      }
      Thread.sleep(forTimeInterval: 0.05)
    }

    let outputData = standardOutput.fileHandleForReading.readDataToEndOfFile()
    let errorData = standardError.fileHandleForReading.readDataToEndOfFile()
    let output = String(data: outputData, encoding: .utf8) ?? ""
    let error = String(data: errorData, encoding: .utf8) ?? ""
    guard process.terminationStatus == 0 else {
      let details = error.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        ? output.trimmingCharacters(in: .whitespacesAndNewlines)
        : error.trimmingCharacters(in: .whitespacesAndNewlines)
      throw AppleEventRunnerError.executionFailed(details)
    }
    return output.trimmingCharacters(in: .newlines)
  }
}

public enum AppleEventOmniExecutionMode: Sendable {
  case inProcess
  case subprocess
}

public struct AppleEventOmniRunner: OmniFocusScriptRunner {
  private static let inProcessQueue = AppleEventOmniQueue()
  private static let subprocessQueue = AppleEventOmniSubprocessQueue()
  private let executionMode: AppleEventOmniExecutionMode
  private let timeoutSeconds: TimeInterval

  public init(
    executionMode: AppleEventOmniExecutionMode = .inProcess,
    timeoutSeconds: TimeInterval = 20
  ) {
    self.executionMode = executionMode
    self.timeoutSeconds = max(1, timeoutSeconds)
  }

  public func evaluateJavaScript(_ source: String) async throws -> String {
    let escaped = source
      .replacingOccurrences(of: "\\", with: "\\\\")
      .replacingOccurrences(of: "\"", with: "\\\"")
    let appleScript = """
    with timeout of \(Int(timeoutSeconds)) seconds
    tell application "OmniFocus"
      tell default document
        evaluate javascript "\(escaped)"
      end tell
    end tell
    end timeout
    """
    return try await execute(appleScript)
  }

  public func executeAppleScript(_ source: String) async throws -> String {
    try await execute(source)
  }

  private func execute(_ source: String) async throws -> String {
    switch executionMode {
    case .inProcess:
      try await Self.inProcessQueue.execute(source)
    case .subprocess:
      try await Self.subprocessQueue.execute(source, timeoutSeconds: timeoutSeconds)
    }
  }
}

public enum AppleEventRunnerError: Error, Equatable, LocalizedError {
  case couldNotCreateScript
  case couldNotEncodeScript
  case executionFailed(String)
  case timedOut(TimeInterval)

  public var errorDescription: String? {
    switch self {
    case .couldNotCreateScript:
      return "Could not create the OmniFocus AppleScript."
    case .couldNotEncodeScript:
      return "Could not encode the OmniFocus AppleScript."
    case let .executionFailed(details):
      return "OmniFocus Apple Events failed: \(details)"
    case .timedOut(let timeoutSeconds):
      return "OmniFocus Apple Events timed out after \(Int(timeoutSeconds)) seconds."
    }
  }
}
