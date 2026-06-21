import Foundation

public enum RelativeDateResolver {
  public static func resolving(_ proposal: OperationProposal, in context: TurnContextEnvelope) -> OperationProposal {
    guard proposal.op == .setDeferDate
      || proposal.op == .setDueDate
      || proposal.op == .createNextAction
      || proposal.op == .processInboxItem
    else {
      return proposal
    }

    if proposal.op == .setDueDate, isNotBeforeDatePhrase(context.utterance) {
      var proposal = proposal
      proposal.date = nil
      return proposal
    }

    if proposal.op == .createNextAction || proposal.op == .processInboxItem {
      guard !isNotBeforeDatePhrase(context.utterance) else {
        var proposal = proposal
        proposal.date = nil
        return proposal
      }
    }

    guard let resolved = resolveDate(in: context.utterance, referenceDate: context.reviewDate) else {
      return proposal
    }
    var proposal = proposal
    proposal.date = resolved
    return proposal
  }

  public static func defaultDueDate(in text: String, referenceDate: Date) -> Date? {
    guard !isNotBeforeDatePhrase(text) else { return nil }
    return resolveDate(in: text, referenceDate: referenceDate)
  }

  public static func resolveDate(in text: String, referenceDate: Date, calendar inputCalendar: Calendar = Calendar(identifier: .gregorian)) -> Date? {
    var calendar = inputCalendar
    calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
    let normalized = text.lowercased()

    if containsWord("tomorrow", in: normalized) {
      return calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: referenceDate))
    }

    if normalized.contains("next week") {
      return calendar.date(byAdding: .day, value: 7, to: calendar.startOfDay(for: referenceDate))
    }

    for season in Season.allCases where containsWord(season.name, in: normalized) {
      return nextSeasonStart(season, after: referenceDate, calendar: calendar)
    }

    for weekday in Weekday.allCases where containsWord(weekday.name, in: normalized) {
      return nextWeekday(weekday, after: referenceDate, calendar: calendar)
    }

    return nil
  }

  private static func containsWord(_ word: String, in text: String) -> Bool {
    let escaped = NSRegularExpression.escapedPattern(for: word)
    let pattern = #"(^|[^a-z])"# + escaped + #"([^a-z]|$)"#
    return text.range(of: pattern, options: .regularExpression) != nil
  }

  private static func isNotBeforeDatePhrase(_ text: String) -> Bool {
    let normalized = text.lowercased()
    let phrases = [
      "start ",
      "starts ",
      "starting ",
      "not until",
      "not before",
      "begin ",
      "begins ",
      "beginning ",
      "can't begin before",
      "cant begin before",
      "cannot begin before",
      "defer",
      "deferred",
      "hold until",
      "on hold until",
      "after "
    ]
    return phrases.contains { normalized.contains($0) }
  }

  private static func nextWeekday(_ weekday: Weekday, after referenceDate: Date, calendar: Calendar) -> Date? {
    let start = calendar.startOfDay(for: referenceDate)
    let current = calendar.component(.weekday, from: start)
    let distance = (weekday.calendarValue - current + 7) % 7
    let daysToAdd = distance == 0 ? 7 : distance
    return calendar.date(byAdding: .day, value: daysToAdd, to: start)
  }

  private static func nextSeasonStart(_ season: Season, after referenceDate: Date, calendar: Calendar) -> Date? {
    let year = calendar.component(.year, from: referenceDate)
    let currentYearStart = date(year: year, month: season.month, day: season.day, calendar: calendar)
    if let currentYearStart, currentYearStart > calendar.startOfDay(for: referenceDate) {
      return currentYearStart
    }
    return date(year: year + 1, month: season.month, day: season.day, calendar: calendar)
  }

  private static func date(year: Int, month: Int, day: Int, calendar: Calendar) -> Date? {
    calendar.date(from: DateComponents(calendar: calendar, timeZone: calendar.timeZone, year: year, month: month, day: day))
  }

  private enum Weekday: CaseIterable {
    case sunday
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    var name: String {
      switch self {
      case .sunday: "sunday"
      case .monday: "monday"
      case .tuesday: "tuesday"
      case .wednesday: "wednesday"
      case .thursday: "thursday"
      case .friday: "friday"
      case .saturday: "saturday"
      }
    }

    var calendarValue: Int {
      switch self {
      case .sunday: 1
      case .monday: 2
      case .tuesday: 3
      case .wednesday: 4
      case .thursday: 5
      case .friday: 6
      case .saturday: 7
      }
    }
  }

  private enum Season: CaseIterable {
    case spring
    case summer
    case autumn
    case winter

    var name: String {
      switch self {
      case .spring: "spring"
      case .summer: "summer"
      case .autumn: "autumn"
      case .winter: "winter"
      }
    }

    var month: Int {
      switch self {
      case .spring: 3
      case .summer: 6
      case .autumn: 9
      case .winter: 12
      }
    }

    var day: Int { 1 }
  }
}
