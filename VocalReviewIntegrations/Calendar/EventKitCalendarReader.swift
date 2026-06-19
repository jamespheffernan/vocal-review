import EventKit
import Foundation
import VocalReviewCore

public struct EventKitCalendarReader: Sendable {
  public init() {}

  public func requestFullAccess() async throws -> Bool {
    let store = EKEventStore()
    if #available(macOS 14.0, *) {
      return try await store.requestFullAccessToEvents()
    } else {
      return try await store.requestAccess(to: .event)
    }
  }

  public func loadEvents(from startDate: Date, to endDate: Date) async throws -> [CalendarEventSnapshot] {
    let store = EKEventStore()
    let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
    return store.events(matching: predicate).map { event in
      CalendarEventSnapshot(
        id: event.eventIdentifier,
        title: event.title ?? "Untitled event",
        startDate: event.startDate,
        endDate: event.endDate,
        calendarTitle: event.calendar.title,
        location: event.location
      )
    }
  }
}
