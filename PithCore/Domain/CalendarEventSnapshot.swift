import Foundation

public struct CalendarEventSnapshot: Codable, Equatable, Identifiable, Sendable {
  public var id: String
  public var title: String
  public var startDate: Date
  public var endDate: Date
  public var calendarTitle: String
  public var location: String?

  public init(
    id: String,
    title: String,
    startDate: Date,
    endDate: Date,
    calendarTitle: String,
    location: String?
  ) {
    self.id = id
    self.title = title
    self.startDate = startDate
    self.endDate = endDate
    self.calendarTitle = calendarTitle
    self.location = location
  }
}
