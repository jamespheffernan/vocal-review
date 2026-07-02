import Foundation
import PithCore

enum SubmitTurnJSONSchema {
  static let openRouterEditExtractionSchema: JSONValue = .object([
    "type": .string("object"),
    "additionalProperties": .bool(false),
    "required": .array([
      .string("operations"),
      .string("flowSignal"),
      .string("clarifyingQuestion")
    ]),
    "properties": .object([
      "operations": .object([
        "type": .string("array"),
        "items": openRouterOperationSchema()
      ]),
      "flowSignal": .object([
        "type": .string("string"),
        "enum": .array(FlowSignal.allCases.map { .string($0.rawValue) })
      ]),
      "clarifyingQuestion": .object([
        "type": .string("string"),
        "description": .string("Clarifying question to ask, or an empty string when no question is needed.")
      ])
    ])
  ])

  static func openRouterEditExtractionSchema(for context: TurnContextEnvelope) -> JSONValue {
    let targetRefs = Array(context.knownRefs).sorted()
    let pendingTargetRefs = pendingConfirmationRefs(for: context)
    let destinationRefs = Array(context.knownDestinationRefs).sorted()
    let tagValues = context.availableTags.map(\.path).sorted()
    let operationKinds = operationKinds(for: context)
    return .object([
      "type": .string("object"),
      "additionalProperties": .bool(false),
      "required": .array([
        .string("operations"),
        .string("flowSignal"),
        .string("clarifyingQuestion")
      ]),
      "properties": .object([
        "operations": .object([
          "type": .string("array"),
          "items": openRouterOperationSchema(
            targetRefs: targetRefs,
            pendingTargetRefs: pendingTargetRefs,
            destinationRefs: destinationRefs,
            tagValues: tagValues,
            operationKinds: operationKinds
          )
        ]),
        "flowSignal": .object([
          "type": .string("string"),
          "enum": .array(FlowSignal.allCases.map { .string($0.rawValue) })
        ]),
        "clarifyingQuestion": .object([
          "type": .string("string"),
          "description": .string("Clarifying question to ask, or an empty string when no question is needed.")
        ])
      ])
    ])
  }

  static let editExtractionSchema: JSONValue = .object([
    "type": .string("object"),
    "additionalProperties": .bool(false),
    "required": .array([
      .string("operations"),
      .string("flowSignal"),
      .string("clarifyingQuestion")
    ]),
    "properties": .object([
      "operations": .object([
        "type": .string("array"),
        "items": operationSchema
      ]),
      "flowSignal": .object([
        "type": .string("string"),
        "enum": .array(FlowSignal.allCases.map { .string($0.rawValue) })
      ]),
      "clarifyingQuestion": .object(["type": .array([.string("string"), .string("null")])])
    ])
  ])

  static let schema: JSONValue = .object([
    "type": .string("object"),
    "additionalProperties": .bool(false),
    "required": .array([
      .string("operations"),
      .string("flowSignal"),
      .string("spokenReply"),
      .string("clarifyingQuestion")
    ]),
    "properties": .object([
      "operations": .object([
        "type": .string("array"),
        "items": operationSchema
      ]),
      "flowSignal": .object([
        "type": .string("string"),
        "enum": .array(FlowSignal.allCases.map { .string($0.rawValue) })
      ]),
      "spokenReply": .object(["type": .string("string")]),
      "clarifyingQuestion": .object(["type": .array([.string("string"), .string("null")])])
    ])
  ])

  private static let operationSchema: JSONValue = .object([
    "type": .string("object"),
    "additionalProperties": .bool(false),
    "required": .array([
      .string("op"),
      .string("targetRef"),
      .string("destinationRef"),
      .string("title"),
      .string("text"),
      .string("date"),
      .string("status"),
      .string("tags"),
      .string("needsConfirmation"),
      .string("confidence")
    ]),
    "properties": .object([
      "op": .object([
        "type": .string("string"),
        "enum": .array(OperationKind.allCases.map { .string($0.rawValue) })
      ]),
      "targetRef": .object(["type": .array([.string("string"), .string("null")])]),
      "destinationRef": .object(["type": .array([.string("string"), .string("null")])]),
      "title": .object(["type": .array([.string("string"), .string("null")])]),
      "text": .object(["type": .array([.string("string"), .string("null")])]),
      "date": .object(["type": .array([.string("string"), .string("null")]), "format": .string("date-time")]),
      "status": .object([
        "type": .array([.string("string"), .string("null")]),
        "enum": .array(ProjectStatus.allCases.map { .string($0.rawValue) } + [.null])
      ]),
      "tags": .object([
        "type": .string("array"),
        "items": .object(["type": .string("string")])
      ]),
      "needsConfirmation": .object(["type": .string("boolean"), "description": .string("True ONLY for a destructive/irreversible move (drop, move-to-someday, activate-someday, set-project dropped/onHold/done) that is genuinely ambiguous or where the user was tentative. False when the user gave a clear explicit directive naming the action (e.g. 'drop this one'). Always false for non-destructive ops.")]),
      "confidence": .object(["type": .string("number"), "minimum": .number(0), "maximum": .number(1)])
    ])
  ])

  private static func openRouterOperationSchema(
    targetRefs: [String]? = nil,
    pendingTargetRefs: [String] = [],
    destinationRefs: [String]? = nil,
    tagValues: [String]? = nil,
    operationKinds: [OperationKind] = OperationKind.allCases
  ) -> JSONValue {
    guard !pendingTargetRefs.isEmpty else {
      return openRouterOperationObjectSchema(
        targetRefs: targetRefs,
        destinationRefs: destinationRefs,
        tagValues: tagValues,
        operationKinds: operationKinds
      )
    }

    let regularOperationKinds = operationKinds.filter {
      $0 != .confirmPending && $0 != .declinePending
    }
    return .object([
      "type": .string("object"),
      "oneOf": .array([
        openRouterOperationObjectSchema(
          targetRefs: targetRefs,
          destinationRefs: destinationRefs,
          tagValues: tagValues,
          operationKinds: regularOperationKinds
        ),
        openRouterPendingConfirmationOperationSchema(pendingTargetRefs: pendingTargetRefs)
      ])
    ])
  }

  private static func openRouterPendingConfirmationOperationSchema(
    pendingTargetRefs: [String]
  ) -> JSONValue {
    openRouterOperationObjectSchema(
      targetRefs: pendingTargetRefs,
      includesEmptyTargetRef: false,
      destinationRefs: [],
      tagValues: [],
      operationKinds: [.confirmPending, .declinePending]
    )
  }

  private static func openRouterOperationObjectSchema(
    targetRefs: [String]? = nil,
    includesEmptyTargetRef: Bool = true,
    destinationRefs: [String]? = nil,
    tagValues: [String]? = nil,
    operationKinds: [OperationKind] = OperationKind.allCases
  ) -> JSONValue {
    .object([
      "type": .string("object"),
      "additionalProperties": .bool(false),
      "required": .array([
        .string("op"),
        .string("targetRef"),
        .string("destinationRef"),
        .string("title"),
        .string("text"),
        .string("date"),
        .string("status"),
        .string("tags"),
        .string("needsConfirmation"),
        .string("confidence")
      ]),
      "properties": .object([
        "op": .object([
          "type": .string("string"),
          "enum": .array(operationKinds.map { .string($0.rawValue) })
        ]),
        "targetRef": stringSchema(
          description: "Known target ref, or an empty string when absent.",
          enumValues: targetRefs.map { includesEmptyTargetRef ? enumWithEmpty($0) : $0 }
        ),
        "destinationRef": stringSchema(
          description: "Known destination ref, or an empty string when absent.",
          enumValues: destinationRefs.map { enumWithEmpty($0) }
        ),
        "title": .object([
          "type": .string("string"),
          "description": .string("Title text, or an empty string when absent.")
        ]),
        "text": .object([
          "type": .string("string"),
          "description": .string("Note or body text, or an empty string when absent.")
        ]),
        "date": .object([
          "type": .string("string"),
          "description": .string("ISO-8601 date string, or an empty string when absent.")
        ]),
        "status": .object([
          "type": .string("string"),
          "enum": .array(ProjectStatus.allCases.map { .string($0.rawValue) } + [.string("")]),
          "description": .string("Project status, or an empty string when absent.")
        ]),
        "tags": tagArraySchema(enumValues: tagValues),
        "needsConfirmation": .object(["type": .string("boolean"), "description": .string("True ONLY for a destructive/irreversible move (drop, move-to-someday, activate-someday, set-project dropped/onHold/done) that is genuinely ambiguous or where the user was tentative. False when the user gave a clear explicit directive naming the action (e.g. 'drop this one'). Always false for non-destructive ops.")]),
        "confidence": .object([
          "type": .string("number"),
          "minimum": .number(0),
          "maximum": .number(1),
          "description": .string("Parse certainty for this operation before STT confidence is applied.")
        ])
      ])
    ])
  }

  private static func stringSchema(description: String, enumValues: [String]?) -> JSONValue {
    var values: [String: JSONValue] = [
      "type": .string("string"),
      "description": .string(description)
    ]
    if let enumValues {
      values["enum"] = .array(enumValues.map { .string($0) })
    }
    return .object(values)
  }

  private static func tagArraySchema(enumValues: [String]?) -> JSONValue {
    var values: [String: JSONValue] = [
      "type": .string("array")
    ]
    if let enumValues {
      if enumValues.isEmpty {
        values["maxItems"] = .number(0)
        values["items"] = .object(["type": .string("string")])
      } else {
        values["items"] = .object([
          "type": .string("string"),
          "enum": .array(enumValues.map { .string($0) })
        ])
      }
    } else {
      values["items"] = .object(["type": .string("string")])
    }
    return .object(values)
  }

  private static func enumWithEmpty(_ values: [String]) -> [String] {
    var deduplicated: [String] = [""]
    for value in values where !value.isEmpty && !deduplicated.contains(value) {
      deduplicated.append(value)
    }
    return deduplicated
  }

  private static func operationKinds(for context: TurnContextEnvelope) -> [OperationKind] {
    let hasPendingConfirmations = !pendingConfirmationRefs(for: context).isEmpty
    return OperationKind.allCases.filter { operation in
      if operation == .confirmPending || operation == .declinePending {
        return hasPendingConfirmations
      }
      return true
    }
  }

  private static func pendingConfirmationRefs(for context: TurnContextEnvelope) -> [String] {
    context.ledgerPendingConfirmations
      .map(\.ref)
      .sorted()
  }
}

public enum JSONValue: Encodable, Sendable {
  case string(String)
  case number(Double)
  case bool(Bool)
  case array([JSONValue])
  case object([String: JSONValue])
  case null

  public func encode(to encoder: Encoder) throws {
    switch self {
    case .string(let value):
      var container = encoder.singleValueContainer()
      try container.encode(value)
    case .number(let value):
      var container = encoder.singleValueContainer()
      try container.encode(value)
    case .bool(let value):
      var container = encoder.singleValueContainer()
      try container.encode(value)
    case .array(let values):
      var container = encoder.unkeyedContainer()
      for value in values {
        try container.encode(value)
      }
    case .object(let values):
      var container = encoder.container(keyedBy: DynamicCodingKey.self)
      for (key, value) in values {
        try container.encode(value, forKey: DynamicCodingKey(stringValue: key))
      }
    case .null:
      var container = encoder.singleValueContainer()
      try container.encodeNil()
    }
  }
}

struct DynamicCodingKey: CodingKey {
  var stringValue: String
  var intValue: Int?

  init(stringValue: String) {
    self.stringValue = stringValue
  }

  init(intValue: Int) {
    stringValue = "\(intValue)"
    self.intValue = intValue
  }
}

extension JSONEncoder {
  static var pith: JSONEncoder {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    return encoder
  }
}

extension JSONDecoder {
  static var pith: JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { decoder in
      let container = try decoder.singleValueContainer()
      let value = try container.decode(String.self)
      let fractionalFormatter = ISO8601DateFormatter()
      fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
      if let date = fractionalFormatter.date(from: value) {
        return date
      }
      if let date = ISO8601DateFormatter().date(from: value) {
        return date
      }
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid ISO-8601 date: \(value)")
    }
    return decoder
  }
}

enum SubmitTurnResultTextDecoder {
  static func decode(_ text: String) throws -> SubmitTurnResult {
    var seen = Set<String>()
    for candidate in candidates(from: text) {
      if let result = decodeCandidate(candidate, seen: &seen) {
        return result
      }
    }
    throw SubmitTurnResultTextDecodingError.invalidSubmitTurnJSON
  }

  private static func decodeCandidate(_ candidate: String, seen: inout Set<String>) -> SubmitTurnResult? {
    let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, !seen.contains(trimmed) else { return nil }
    seen.insert(trimmed)
    guard let data = trimmed.data(using: .utf8) else { return nil }
    if let result = try? JSONDecoder.pith.decode(SubmitTurnResult.self, from: data) {
      return result
    }
    if let nestedJSONString = try? JSONDecoder.pith.decode(String.self, from: data) {
      return decodeCandidate(nestedJSONString, seen: &seen)
    }
    return nil
  }

  static func candidates(from text: String) -> [String] {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    var candidates = [trimmed]
    candidates.append(contentsOf: fencedCodeBlocks(in: trimmed))
    candidates.append(contentsOf: balancedJSONObjectStrings(in: trimmed))
    return deduplicated(candidates)
  }

  private static func fencedCodeBlocks(in text: String) -> [String] {
    var blocks: [String] = []
    var searchStart = text.startIndex
    while let open = text.range(of: "```", range: searchStart..<text.endIndex) {
      let contentStart = open.upperBound
      guard let close = text.range(of: "```", range: contentStart..<text.endIndex) else {
        break
      }
      let raw = String(text[contentStart..<close.lowerBound])
      blocks.append(stripFenceLanguage(from: raw))
      searchStart = close.upperBound
    }
    return blocks
  }

  private static func stripFenceLanguage(from raw: String) -> String {
    var trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let firstNewline = trimmed.firstIndex(where: { $0.isNewline }) else {
      return trimmed
    }
    let firstLine = trimmed[..<firstNewline]
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
    if firstLine == "json" {
      trimmed = String(trimmed[trimmed.index(after: firstNewline)...])
        .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    return trimmed
  }

  private static func balancedJSONObjectStrings(in text: String) -> [String] {
    var objects: [String] = []
    var objectStart: String.Index?
    var depth = 0
    var inString = false
    var escaping = false
    var index = text.startIndex

    while index < text.endIndex {
      let character = text[index]
      if inString {
        if escaping {
          escaping = false
        } else if character == "\\" {
          escaping = true
        } else if character == "\"" {
          inString = false
        }
      } else if character == "\"" {
        inString = true
      } else if character == "{" {
        if depth == 0 {
          objectStart = index
        }
        depth += 1
      } else if character == "}" {
        if depth > 0 {
          depth -= 1
          if depth == 0, let start = objectStart {
            objects.append(String(text[start...index]))
            objectStart = nil
          }
        }
      }
      index = text.index(after: index)
    }

    return objects
  }

  private static func deduplicated(_ values: [String]) -> [String] {
    var seen = Set<String>()
    var result: [String] = []
    for value in values {
      let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !trimmed.isEmpty, !seen.contains(trimmed) else { continue }
      seen.insert(trimmed)
      result.append(trimmed)
    }
    return result
  }
}

enum EditExtractionResultTextDecoder {
  static func decode(_ text: String) throws -> EditExtractionResult {
    var seen = Set<String>()
    for candidate in SubmitTurnResultTextDecoder.candidates(from: text) {
      if let result = decodeCandidate(candidate, seen: &seen) {
        return result
      }
    }
    throw SubmitTurnResultTextDecodingError.invalidSubmitTurnJSON
  }

  private static func decodeCandidate(_ candidate: String, seen: inout Set<String>) -> EditExtractionResult? {
    let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, !seen.contains(trimmed) else { return nil }
    seen.insert(trimmed)
    guard let data = trimmed.data(using: .utf8) else { return nil }
    if let result = try? JSONDecoder.pith.decode(EditExtractionResult.self, from: data) {
      return result
    }
    if let nestedJSONString = try? JSONDecoder.pith.decode(String.self, from: data) {
      return decodeCandidate(nestedJSONString, seen: &seen)
    }
    return nil
  }
}

public enum SubmitTurnResultTextDecodingError: Error, LocalizedError, Equatable {
  case invalidSubmitTurnJSON

  public var errorDescription: String? {
    "Coach response was not valid submit_turn JSON."
  }
}
