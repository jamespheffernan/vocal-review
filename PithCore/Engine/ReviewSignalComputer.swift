import Foundation

public enum ReviewSignalComputer {
  public static func signals(for session: ReviewSession) -> [ReviewSignal] {
    let projects = session.focusObjects.compactMap(\.project)
    guard !projects.isEmpty else { return [] }

    var signals: [ReviewSignal] = []
    signals.append(contentsOf: aggregateSignals(for: projects))
    signals.append(contentsOf: duplicateSignals(for: projects))
    signals.append(contentsOf: sharedContextSignals(for: projects))
    signals.append(contentsOf: sharedWaitingSignals(for: projects))
    signals.append(contentsOf: recurringActionSignals(for: projects))
    signals.append(contentsOf: twoMinuteActionSignals(for: projects))
    return signals
  }

  private static func aggregateSignals(for projects: [ProjectSnapshot]) -> [ReviewSignal] {
    let activeCount = projects.filter { $0.status == .active }.count
    let stalled = projects.filter(\.stalled)
    let waiting = projects.filter { project in
      project.tasks.contains { task in
        task.tags.contains { normalized($0).hasPrefix("waiting") }
      }
    }
    var parts = ["\(activeCount) active project\(activeCount == 1 ? "" : "s")"]
    if !stalled.isEmpty {
      parts.append("\(stalled.count) stalled")
    }
    if !waiting.isEmpty {
      parts.append("\(waiting.count) waiting")
    }
    return [
      ReviewSignal(
        kind: .aggregate,
        text: "Review shape: \(parts.joined(separator: ", ")).",
        projectRefs: projects.map(\.id)
      )
    ]
  }

  private static func duplicateSignals(for projects: [ProjectSnapshot]) -> [ReviewSignal] {
    let grouped = Dictionary(grouping: projects, by: { normalized($0.name) })
    return grouped.values.compactMap { matches in
      guard matches.count > 1 else { return nil }
      let names = matches.map(\.name).joined(separator: ", ")
      return ReviewSignal(
        kind: .duplicate,
        text: "Possible duplicate projects: \(names).",
        projectRefs: matches.map(\.id)
      )
    }
  }

  private static func sharedContextSignals(for projects: [ProjectSnapshot]) -> [ReviewSignal] {
    let excluded = Set(["waiting", "home", "work", "admin", "kitchenlux"])
    var projectsByTag: [String: Set<String>] = [:]
    for project in projects {
      for tag in project.tasks.flatMap(\.tags) {
        let key = normalized(tag)
        guard !excluded.contains(key), !key.hasPrefix("waiting") else { continue }
        projectsByTag[tag, default: []].insert(project.name)
      }
    }
    return projectsByTag.compactMap { tag, names in
      guard names.count >= 2 else { return nil }
      let sortedNames = names.sorted()
      return ReviewSignal(
        kind: .sharedContext,
        text: "\(sortedNames.count) projects have \(tag) actions: \(sortedNames.joined(separator: ", ")).",
        projectRefs: projects.filter { sortedNames.contains($0.name) }.map(\.id)
      )
    }
  }

  private static func sharedWaitingSignals(for projects: [ProjectSnapshot]) -> [ReviewSignal] {
    var projectsByWaitingTag: [String: Set<String>] = [:]
    for project in projects {
      for tag in project.tasks.flatMap(\.tags) where normalized(tag).hasPrefix("waiting") {
        projectsByWaitingTag[tag, default: []].insert(project.name)
      }
    }
    return projectsByWaitingTag.compactMap { tag, names in
      guard names.count >= 2 else { return nil }
      let sortedNames = names.sorted()
      return ReviewSignal(
        kind: .sharedWaitingOn,
        text: "\(sortedNames.count) projects are waiting under \(tag): \(sortedNames.joined(separator: ", ")).",
        projectRefs: projects.filter { sortedNames.contains($0.name) }.map(\.id)
      )
    }
  }

  private static func recurringActionSignals(for projects: [ProjectSnapshot]) -> [ReviewSignal] {
    projects.flatMap { project in
      project.tasks.compactMap { task -> ReviewSignal? in
        guard task.isRecurring else { return nil }
        if let instanceDate = task.recurrenceInstanceDate, daysSince(instanceDate) >= 7 {
          return ReviewSignal(
            kind: .recurringActionFreshness,
            text: "Recurring action \"\(task.name)\" in \(project.name) has an old active instance; review it like any other stuck action.",
            projectRefs: [project.id]
          )
        }
        return ReviewSignal(
          kind: .recurringActionFreshness,
          text: "Recurring action \"\(task.name)\" in \(project.name) has an old template; do not call it stale unless the active instance is old.",
          projectRefs: [project.id]
        )
      }
    }
  }

  private static func twoMinuteActionSignals(for projects: [ProjectSnapshot]) -> [ReviewSignal] {
    projects.flatMap { project in
      project.tasks.compactMap { task -> ReviewSignal? in
        guard isLikelyTwoMinuteAction(task.name) else { return nil }
        return ReviewSignal(
          kind: .twoMinuteAction,
          text: "\"\(task.name)\" in \(project.name) looks like a two-minute action; ask whether to do it now, delegate it, or delete it.",
          projectRefs: [project.id]
        )
      }
    }
  }

  private static func isLikelyTwoMinuteAction(_ title: String) -> Bool {
    let normalizedTitle = normalized(title)
    let words = normalizedTitle.split(separator: " ")
    guard words.count <= 8 else { return false }
    let vaguePrefixes = [
      "figure out ",
      "research ",
      "look into ",
      "plan ",
      "decide ",
      "work on ",
      "finish ",
      "complete "
    ]
    guard !vaguePrefixes.contains(where: { normalizedTitle.hasPrefix($0) }) else {
      return false
    }
    let quickPrefixes = [
      "ask ",
      "call ",
      "email ",
      "message ",
      "text ",
      "reply ",
      "send ",
      "pay ",
      "print ",
      "scan ",
      "upload ",
      "pack ",
      "put ",
      "take ",
      "book ",
      "order "
    ]
    return quickPrefixes.contains { normalizedTitle.hasPrefix($0) }
  }

  private static func daysSince(_ date: Date) -> Int {
    Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
  }

  private static func normalized(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  }
}
