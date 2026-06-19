import Foundation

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

public struct AppleEventOmniRunner: OmniFocusScriptRunner {
  private static let queue = AppleEventOmniQueue()

  public init() {}

  public func evaluateJavaScript(_ source: String) async throws -> String {
    let escaped = source
      .replacingOccurrences(of: "\\", with: "\\\\")
      .replacingOccurrences(of: "\"", with: "\\\"")
    let appleScript = """
    with timeout of 20 seconds
    tell application "OmniFocus"
      tell default document
        evaluate javascript "\(escaped)"
      end tell
    end tell
    end timeout
    """
    return try await Self.queue.execute(appleScript)
  }

  public func executeAppleScript(_ source: String) async throws -> String {
    try await Self.queue.execute(source)
  }
}

public enum AppleEventRunnerError: Error, Equatable, LocalizedError {
  case couldNotCreateScript
  case executionFailed(String)

  public var errorDescription: String? {
    switch self {
    case .couldNotCreateScript:
      return "Could not create the OmniFocus AppleScript."
    case let .executionFailed(details):
      return "OmniFocus Apple Events failed: \(details)"
    }
  }
}
