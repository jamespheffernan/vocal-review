import Foundation

public struct TranscriptTurn: Codable, Equatable, Identifiable, Sendable {
  public var id: UUID
  public var date: Date
  public var userUtterance: String
  public var asrConfidence: Double
  public var assistantReply: String
  public var flowSignal: FlowSignal
  public var stagedRefs: [String]

  public init(
    id: UUID = UUID(),
    date: Date = Date(),
    userUtterance: String,
    asrConfidence: Double,
    assistantReply: String,
    flowSignal: FlowSignal,
    stagedRefs: [String]
  ) {
    self.id = id
    self.date = date
    self.userUtterance = userUtterance
    self.asrConfidence = asrConfidence
    self.assistantReply = assistantReply
    self.flowSignal = flowSignal
    self.stagedRefs = stagedRefs
  }
}

