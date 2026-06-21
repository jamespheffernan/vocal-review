import Foundation

public struct OpenRouterModelCatalog: Sendable {
  public var endpoint: URL
  public var session: URLSession

  public init(
    endpoint: URL = URL(string: "https://openrouter.ai/api/v1/models")!,
    session: URLSession = .llmDefault
  ) {
    self.endpoint = endpoint
    self.session = session
  }

  public func fetch(apiKey: String? = nil) async throws -> OpenRouterModelCatalogSnapshot {
    var request = URLRequest(url: endpoint)
    if let apiKey, !apiKey.isEmpty {
      request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    }
    let (data, response) = try await session.data(for: request)
    guard let httpResponse = response as? HTTPURLResponse else {
      throw OpenRouterModelCatalogError.invalidHTTPResponse
    }
    guard (200..<300).contains(httpResponse.statusCode) else {
      throw OpenRouterModelCatalogError.apiError(
        statusCode: httpResponse.statusCode,
        body: String(data: data, encoding: .utf8) ?? ""
      )
    }
    return try JSONDecoder().decode(OpenRouterModelCatalogSnapshot.self, from: data)
  }
}

public struct OpenRouterModelCatalogSnapshot: Decodable, Equatable, Sendable {
  public var data: [OpenRouterModelMetadata]

  public init(data: [OpenRouterModelMetadata]) {
    self.data = data
  }

  public func model(id: String) -> OpenRouterModelMetadata? {
    data.first { $0.id == id }
  }
}

public struct OpenRouterModelMetadata: Decodable, Equatable, Sendable {
  public var id: String
  public var name: String?
  public var supportedParameters: [String]
  public var pricing: OpenRouterModelPricing?
  public var reasoning: OpenRouterModelReasoning?

  public var supportedParameterSet: Set<String> {
    Set(supportedParameters)
  }

  public init(
    id: String,
    name: String? = nil,
    supportedParameters: [String],
    pricing: OpenRouterModelPricing? = nil,
    reasoning: OpenRouterModelReasoning? = nil
  ) {
    self.id = id
    self.name = name
    self.supportedParameters = supportedParameters
    self.pricing = pricing
    self.reasoning = reasoning
  }

  private enum CodingKeys: String, CodingKey {
    case id
    case name
    case supportedParameters = "supported_parameters"
    case pricing
    case reasoning
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    id = try container.decode(String.self, forKey: .id)
    name = try container.decodeIfPresent(String.self, forKey: .name)
    supportedParameters = try container.decodeIfPresent([String].self, forKey: .supportedParameters) ?? []
    pricing = try container.decodeIfPresent(OpenRouterModelPricing.self, forKey: .pricing)
    reasoning = try container.decodeIfPresent(OpenRouterModelReasoning.self, forKey: .reasoning)
  }
}

public struct OpenRouterModelReasoning: Decodable, Equatable, Sendable {
  public var mandatory: Bool?
  public var defaultEnabled: Bool?
  public var supportedEfforts: [String]
  public var defaultEffort: String?

  public var supportedEffortSet: Set<String> {
    Set(supportedEfforts)
  }

  public init(
    mandatory: Bool? = nil,
    defaultEnabled: Bool? = nil,
    supportedEfforts: [String] = [],
    defaultEffort: String? = nil
  ) {
    self.mandatory = mandatory
    self.defaultEnabled = defaultEnabled
    self.supportedEfforts = supportedEfforts
    self.defaultEffort = defaultEffort
  }

  private enum CodingKeys: String, CodingKey {
    case mandatory
    case defaultEnabled = "default_enabled"
    case supportedEfforts = "supported_efforts"
    case defaultEffort = "default_effort"
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    mandatory = try container.decodeIfPresent(Bool.self, forKey: .mandatory)
    defaultEnabled = try container.decodeIfPresent(Bool.self, forKey: .defaultEnabled)
    supportedEfforts = try container.decodeIfPresent([String].self, forKey: .supportedEfforts) ?? []
    defaultEffort = try container.decodeIfPresent(String.self, forKey: .defaultEffort)
  }
}

public struct OpenRouterModelPricing: Decodable, Equatable, Sendable {
  public var prompt: String?
  public var completion: String?

  public init(prompt: String? = nil, completion: String? = nil) {
    self.prompt = prompt
    self.completion = completion
  }
}

public enum OpenRouterModelCatalogError: Error, Equatable, LocalizedError {
  case invalidHTTPResponse
  case apiError(statusCode: Int, body: String)

  public var errorDescription: String? {
    switch self {
    case .invalidHTTPResponse:
      "OpenRouter model catalog returned a non-HTTP response."
    case .apiError(let statusCode, let body):
      "OpenRouter model catalog error \(statusCode): \(body)"
    }
  }
}
