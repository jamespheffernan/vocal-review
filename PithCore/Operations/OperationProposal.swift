import Foundation

public struct OperationProposal: Codable, Equatable, Sendable {
  public var op: OperationKind
  public var targetRef: String?
  public var destinationRef: String?
  public var title: String?
  public var text: String?
  public var date: Date?
  public var status: ProjectStatus?
  public var tags: [String]?
  public var needsConfirmation: Bool
  public var confidence: Double

  public init(
    op: OperationKind,
    targetRef: String? = nil,
    destinationRef: String? = nil,
    title: String? = nil,
    text: String? = nil,
    date: Date? = nil,
    status: ProjectStatus? = nil,
    tags: [String]? = nil,
    needsConfirmation: Bool = false,
    confidence: Double = 1.0
  ) {
    self.op = op
    self.targetRef = targetRef
    self.destinationRef = destinationRef
    self.title = title
    self.text = text
    self.date = date
    self.status = status
    self.tags = tags
    self.needsConfirmation = needsConfirmation
    self.confidence = Self.clampedConfidence(confidence)
  }

  enum CodingKeys: String, CodingKey {
    case op
    case targetRef
    case destinationRef
    case title
    case text
    case date
    case status
    case tags
    case needsConfirmation
    case confidence
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    op = try container.decode(OperationKind.self, forKey: .op)
    targetRef = try container.decodeOptionalStringOrBlank(forKey: .targetRef)
    destinationRef = try container.decodeOptionalStringOrBlank(forKey: .destinationRef)
    title = try container.decodeOptionalStringOrBlank(forKey: .title)
    text = try container.decodeOptionalStringOrBlank(forKey: .text)
    date = try container.decodeOptionalDateOrBlank(forKey: .date)
    status = try container.decodeOptionalProjectStatusOrBlank(forKey: .status)
    tags = try container.decodeIfPresent([String].self, forKey: .tags)
    needsConfirmation = try container.decodeIfPresent(Bool.self, forKey: .needsConfirmation) ?? false
    confidence = Self.clampedConfidence(try container.decodeIfPresent(Double.self, forKey: .confidence) ?? 1.0)
  }

  private static func clampedConfidence(_ value: Double) -> Double {
    min(max(value, 0), 1)
  }
}

private extension KeyedDecodingContainer where K == OperationProposal.CodingKeys {
  func decodeOptionalStringOrBlank(forKey key: K) throws -> String? {
    guard contains(key), try !decodeNil(forKey: key) else { return nil }
    let value = try decode(String.self, forKey: key).trimmingCharacters(in: .whitespacesAndNewlines)
    return value.isEmpty ? nil : value
  }

  func decodeOptionalProjectStatusOrBlank(forKey key: K) throws -> ProjectStatus? {
    guard let value = try decodeOptionalStringOrBlank(forKey: key) else { return nil }
    guard let status = ProjectStatus(rawValue: value) else {
      throw DecodingError.dataCorruptedError(
        forKey: key,
        in: self,
        debugDescription: "Invalid project status: \(value)"
      )
    }
    return status
  }

  func decodeOptionalDateOrBlank(forKey key: K) throws -> Date? {
    guard contains(key), try !decodeNil(forKey: key) else { return nil }
    if let value = try? decode(String.self, forKey: key).trimmingCharacters(in: .whitespacesAndNewlines) {
      guard !value.isEmpty else { return nil }
      let fractionalFormatter = ISO8601DateFormatter()
      fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
      if let date = fractionalFormatter.date(from: value) {
        return date
      }
      if let date = ISO8601DateFormatter().date(from: value) {
        return date
      }
      return nil
    }
    return try decode(Date.self, forKey: key)
  }
}
