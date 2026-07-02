import Foundation
import Security

public protocol CredentialStore: Sendable {
  func credential(named name: String) async throws -> String?
}

public enum CredentialNormalizer {
  public static func normalized(_ value: String?) -> String? {
    guard let value else { return nil }
    var normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalized.localizedCaseInsensitiveContains("authorization:") {
      normalized = normalized.replacingOccurrences(
        of: "Authorization:",
        with: "",
        options: [.caseInsensitive]
      )
      .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    if normalized.lowercased().hasPrefix("bearer ") {
      normalized = String(normalized.dropFirst("bearer ".count))
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return normalized.isEmpty ? nil : normalized
  }
}

public struct EnvironmentCredentialStore: CredentialStore {
  private let environment: [String: String]

  public init(environment: [String: String] = ProcessInfo.processInfo.environment) {
    self.environment = environment
  }

  public func credential(named name: String) async throws -> String? {
    CredentialNormalizer.normalized(environment[name])
  }
}

public struct DotEnvCredentialStore: CredentialStore {
  public var fileURLs: [URL]

  public init(fileURLs: [URL] = DotEnvCredentialStore.defaultFileURLs()) {
    self.fileURLs = fileURLs
  }

  public static func defaultFileURLs(
    currentDirectoryPath: String = FileManager.default.currentDirectoryPath
  ) -> [URL] {
    let currentDirectoryURL = URL(fileURLWithPath: currentDirectoryPath)
    return [
      currentDirectoryURL.appendingPathComponent(".env"),
      currentDirectoryURL.appendingPathComponent(".env.local")
    ]
  }

  public func credential(named name: String) async throws -> String? {
    for fileURL in fileURLs {
      guard FileManager.default.fileExists(atPath: fileURL.path) else { continue }
      let contents = try String(contentsOf: fileURL, encoding: .utf8)
      if let credential = credential(named: name, in: contents) {
        return credential
      }
    }
    return nil
  }

  public func credential(named name: String, in contents: String) -> String? {
    for rawLine in contents.components(separatedBy: .newlines) {
      var line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
      if line.hasPrefix("export ") {
        line = String(line.dropFirst("export ".count)).trimmingCharacters(in: .whitespacesAndNewlines)
      }
      guard !line.isEmpty, !line.hasPrefix("#") else { continue }
      let parts = line.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
      guard parts.count == 2,
            parts[0].trimmingCharacters(in: .whitespacesAndNewlines) == name else {
        continue
      }
      return CredentialNormalizer.normalized(String(parts[1]).strippingDotEnvQuotes())
    }
    return nil
  }
}

public struct AppCredentialStore: CredentialStore {
  private let environmentStore: EnvironmentCredentialStore
  private let keychainStore: KeychainCredentialStore
  private let dotEnvStore: DotEnvCredentialStore

  public init(
    environmentStore: EnvironmentCredentialStore = EnvironmentCredentialStore(),
    keychainStore: KeychainCredentialStore = KeychainCredentialStore(),
    dotEnvStore: DotEnvCredentialStore = DotEnvCredentialStore()
  ) {
    self.environmentStore = environmentStore
    self.keychainStore = keychainStore
    self.dotEnvStore = dotEnvStore
  }

  public func credential(named name: String) async throws -> String? {
    if let environmentCredential = try await environmentStore.credential(named: name) {
      return environmentCredential
    }
    if let keychainCredential = try await keychainStore.credential(named: name) {
      return keychainCredential
    }
    return try await dotEnvStore.credential(named: name)
  }
}

public struct DictionaryCredentialStore: CredentialStore {
  private let values: [String: String]

  public init(values: [String: String]) {
    self.values = values
  }

  public func credential(named name: String) async throws -> String? {
    CredentialNormalizer.normalized(values[name])
  }
}

private extension String {
  func strippingDotEnvQuotes() -> String {
    var value = trimmingCharacters(in: .whitespacesAndNewlines)
    if value.count >= 2,
       let first = value.first,
       let last = value.last,
       (first == "\"" && last == "\"") || (first == "'" && last == "'") {
      value = String(value.dropFirst().dropLast())
    }
    return value
  }
}

public struct KeychainCredentialStore: CredentialStore {
  public static let defaultService = "com.jamesheffernan.Pith"

  private let service: String

  public init(service: String = KeychainCredentialStore.defaultService) {
    self.service = service
  }

  public func credential(named name: String) async throws -> String? {
    var query = baseQuery(named: name)
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne

    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    if status == errSecItemNotFound {
      return nil
    }
    guard status == errSecSuccess else {
      throw CredentialStoreError.keychainReadFailed(status)
    }
    guard let data = item as? Data else {
      throw CredentialStoreError.invalidKeychainData
    }
    return CredentialNormalizer.normalized(String(data: data, encoding: .utf8))
  }

  public func saveCredential(_ credential: String, named name: String) throws {
    guard let credential = CredentialNormalizer.normalized(credential) else {
      throw CredentialStoreError.emptyCredential
    }
    let data = Data(credential.utf8)
    let query = baseQuery(named: name)
    let attributes = [kSecValueData as String: data]
    let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

    if updateStatus == errSecSuccess {
      return
    }
    if updateStatus != errSecItemNotFound {
      throw CredentialStoreError.keychainWriteFailed(updateStatus)
    }

    var addQuery = query
    addQuery[kSecValueData as String] = data
    let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
    guard addStatus == errSecSuccess else {
      throw CredentialStoreError.keychainWriteFailed(addStatus)
    }
  }

  public func deleteCredential(named name: String) throws {
    let status = SecItemDelete(baseQuery(named: name) as CFDictionary)
    guard status == errSecSuccess || status == errSecItemNotFound else {
      throw CredentialStoreError.keychainWriteFailed(status)
    }
  }

  private func baseQuery(named name: String) -> [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: service,
      kSecAttrAccount as String: name
    ]
  }
}

public enum CredentialStoreError: Error, Equatable, LocalizedError {
  case emptyCredential
  case keychainReadFailed(OSStatus)
  case keychainWriteFailed(OSStatus)
  case invalidKeychainData
  case missingCredential(String)

  public var errorDescription: String? {
    switch self {
    case .emptyCredential:
      "Credential value is empty."
    case .keychainReadFailed(let status):
      "Keychain read failed with status \(status)."
    case .keychainWriteFailed(let status):
      "Keychain write failed with status \(status)."
    case .invalidKeychainData:
      "Keychain returned a value that was not UTF-8 text."
    case .missingCredential(let name):
      "\(name) is not set for the selected Pith profile."
    }
  }
}
