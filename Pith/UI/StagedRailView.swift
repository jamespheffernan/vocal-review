import SwiftUI
import PithCore

struct StagedRailView: View {
  let operations: [StagedOperation]
  let onRetract: (String) -> Void
  let onUndoAll: () -> Void
  var onRetry: () -> Void = {}

  @State private var expandedClusters: Set<String> = []

  private var pendingCount: Int {
    operations.filter { $0.state == .pendingConfirmation }.count
  }

  private var failedCount: Int {
    operations.filter { $0.state == .failed }.count
  }

  private var mostRecentID: UUID? {
    operations.max(by: { $0.createdAt < $1.createdAt })?.id
  }

  private var items: [LedgerItem] {
    LedgerItem.build(from: Array(operations.reversed()))
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      header

      Text("Confirm each is right — this is exactly what will be written.")
        .font(Theme.Fonts.footnote)
        .foregroundStyle(Theme.faint)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, Theme.Space.s2)
        .padding(.bottom, Theme.Space.s3)

      if operations.isEmpty {
        Text("No edits yet.")
          .font(Theme.Fonts.body)
          .foregroundStyle(Theme.faint)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.top, Theme.Space.s1)
      } else {
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(items) { item in
              switch item {
              case let .single(operation):
                LedgerRow(
                  operation: operation,
                  isFresh: operation.id == mostRecentID,
                  onRetract: onRetract,
                  onRetry: onRetry
                )
              case let .cluster(id, kind, ops):
                LedgerCluster(
                  kind: kind,
                  operations: ops,
                  isExpanded: expandedClusters.contains(id),
                  isFresh: ops.contains { $0.id == mostRecentID },
                  onToggle: { toggle(id) },
                  onRetract: onRetract
                )
              }
            }
          }
        }
      }

      Spacer(minLength: Theme.Space.s3)

      Text("Edits apply to the page as you talk and sync to OmniFocus & Obsidian when you finish the review. Undo anything until then.")
        .font(.system(size: 11))
        .foregroundStyle(Theme.faint)
        .lineSpacing(3)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, Theme.Space.s3)
        .overlay(alignment: .top) {
          Rectangle()
            .fill(Theme.hairline2)
            .frame(height: 0.5)
        }
    }
    .padding(.horizontal, Theme.Space.s4 + 2)
    .padding(.vertical, Theme.Space.s5)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Theme.ledger)
  }

  private var header: some View {
    HStack(alignment: .firstTextBaseline, spacing: Theme.Space.s2) {
      SectionLabel("Edits this review")

      if pendingCount > 0 {
        StatusPill(text: "\(pendingCount) to confirm", tint: Theme.warn, fill: Theme.warnSoft)
      }
      if failedCount > 0 {
        StatusPill(text: "\(failedCount) failed", tint: Theme.statusRed, fill: Theme.statusRed.opacity(0.12))
      }

      Spacer(minLength: Theme.Space.s2)

      Button("Undo all", action: onUndoAll)
        .buttonStyle(.borderless)
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(operations.isEmpty ? Theme.faint : Theme.accentText)
        .disabled(operations.isEmpty)
    }
  }

  private func toggle(_ id: String) {
    if expandedClusters.contains(id) {
      expandedClusters.remove(id)
    } else {
      expandedClusters.insert(id)
    }
  }
}

// MARK: - Items (single rows or collapsed same-kind clusters)

private enum LedgerItem: Identifiable {
  case single(StagedOperation)
  case cluster(id: String, kind: OperationKind, ops: [StagedOperation])

  var id: String {
    switch self {
    case let .single(op): op.id.uuidString
    case let .cluster(id, _, _): "cluster-\(id)"
    }
  }

  /// Collapse runs of 3+ consecutive same-kind bulk ops into a single cluster.
  static func build(from newestFirst: [StagedOperation]) -> [LedgerItem] {
    var result: [LedgerItem] = []
    var index = 0
    while index < newestFirst.count {
      let kind = newestFirst[index].kind
      var end = index + 1
      while end < newestFirst.count, newestFirst[end].kind == kind { end += 1 }
      let run = Array(newestFirst[index..<end])
      if run.count >= 3, kind.isClusterable {
        result.append(.cluster(id: run[0].id.uuidString, kind: kind, ops: run))
      } else {
        result.append(contentsOf: run.map { .single($0) })
      }
      index = end
    }
    return result
  }
}

// MARK: - Single row

private struct LedgerRow: View {
  let operation: StagedOperation
  let isFresh: Bool
  let onRetract: (String) -> Void
  var onRetry: () -> Void = {}

  var body: some View {
    let treatment = RowTreatment(operation.state, isMinor: operation.kind.isMinorLedgerRow)

    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .top, spacing: Theme.Space.s3) {
        IconChip(symbol: operation.kind.ledgerSymbol, state: operation.state, isMinor: operation.kind.isMinorLedgerRow)

        VStack(alignment: .leading, spacing: 3) {
          HStack(spacing: Theme.Space.s2) {
            Text(operation.kind.ledgerLabel.uppercased())
              .font(.system(size: 11, weight: .bold))
              .tracking(0.5)
              .foregroundStyle(treatment.eyebrow)
            if let badge = treatment.badge {
              Text(badge.uppercased())
                .font(.system(size: 9, weight: .bold))
                .tracking(0.6)
                .foregroundStyle(treatment.badgeInk)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(treatment.badgeFill, in: RoundedRectangle(cornerRadius: Theme.radiusChip, style: .continuous))
            }
          }

          Text(operation.ledgerHeadline)
            .font(.system(size: 13.5, weight: .medium))
            .foregroundStyle(treatment.headline)
            .strikethrough(operation.state == .retracted)
            .lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)

          if let was = operation.ledgerWasTitle {
            Text("was \(was)")
              .font(.system(size: 11.5))
              .foregroundStyle(Theme.faint)
              .lineLimit(1)
          }

          if !operation.ledgerContextParts.isEmpty {
            FlowLayout(spacing: Theme.Space.s2 - 1) {
              ForEach(operation.ledgerContextParts, id: \.self) { part in
                Text(part)
                  .font(.system(size: 11.5, weight: part.hasPrefix("#") ? .semibold : .regular))
                  .foregroundStyle(part.hasPrefix("#") ? Theme.accentText : Theme.faint)
                  .monospacedDigit()
              }
            }
          }

          if operation.state == .pendingConfirmation {
            Text("Confirmation required")
              .font(.system(size: 11, weight: .semibold))
              .foregroundStyle(Theme.warn)
              .padding(.top, 2)
          }
        }
        .accessibilityElement(children: .combine)

        Spacer(minLength: Theme.Space.s1)

        trailingControl(treatment)
      }
    }
    .padding(.vertical, Theme.Space.s3)
    .padding(.horizontal, treatment.fill == nil ? 0 : Theme.Space.s2 + 2)
    .background {
      if let fill = treatment.fill {
        RoundedRectangle(cornerRadius: Theme.radius, style: .continuous).fill(fill)
      }
    }
    .overlay(alignment: .leading) {
      if let bar = treatment.bar {
        RoundedRectangle(cornerRadius: 1.5)
          .fill(bar)
          .frame(width: 3)
          .padding(.vertical, Theme.Space.s2)
      }
    }
    .overlay {
      if let border = treatment.border {
        RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
          .strokeBorder(border, lineWidth: 0.5)
      }
    }
    .overlay(alignment: .bottom) {
      if treatment.fill == nil {
        Rectangle().fill(Theme.hairline2).frame(height: 0.5)
      }
    }
    .opacity(operation.state == .retracted ? 0.55 : 1)
  }

  @ViewBuilder
  private func trailingControl(_ treatment: RowTreatment) -> some View {
    switch operation.state {
    case .applying:
      ProgressView().controlSize(.small)
    case .applied:
      Image(systemName: "checkmark.circle.fill")
        .font(.system(size: 13))
        .foregroundStyle(Theme.accent)
        .accessibilityLabel("Synced")
    case .failed:
      Button(action: onRetry) {
        Text("Retry").font(.system(size: 11, weight: .semibold))
      }
      .buttonStyle(.borderless)
      .foregroundStyle(Theme.statusRed)
      .accessibilityLabel("Retry this edit")
    default:
      Button {
        onRetract(operation.ref)
      } label: {
        Image(systemName: "arrow.uturn.backward")
          .font(.system(size: 11, weight: .semibold))
          .foregroundStyle(Theme.ink2)
      }
      .buttonStyle(.borderless)
      .help("Undo this edit")
      .accessibilityLabel("Undo this edit")
    }
  }
}

// MARK: - Collapsed cluster

private struct LedgerCluster: View {
  let kind: OperationKind
  let operations: [StagedOperation]
  let isExpanded: Bool
  let isFresh: Bool
  let onToggle: () -> Void
  let onRetract: (String) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Button(action: onToggle) {
        HStack(alignment: .center, spacing: Theme.Space.s3) {
          IconChip(symbol: kind.ledgerSymbol, state: .staged, isMinor: kind.isMinorLedgerRow)

          VStack(alignment: .leading, spacing: 3) {
            Text(kind.ledgerLabel.uppercased())
              .font(.system(size: 11, weight: .bold))
              .tracking(0.5)
              .foregroundStyle(kind.isMinorLedgerRow ? Theme.faint : Theme.accentText)
            Text("\(operations.count) items")
              .font(.system(size: 13.5, weight: .medium))
              .foregroundStyle(Theme.ink)
              .monospacedDigit()
          }

          Spacer(minLength: Theme.Space.s1)

          Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Theme.faint)
        }
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .padding(.vertical, Theme.Space.s3)

      if isExpanded {
        VStack(alignment: .leading, spacing: 0) {
          ForEach(operations) { op in
            HStack(alignment: .top, spacing: Theme.Space.s2) {
              Text(op.ledgerHeadline)
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.ink2)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
              Spacer(minLength: Theme.Space.s1)
              Button {
                onRetract(op.ref)
              } label: {
                Image(systemName: "arrow.uturn.backward")
                  .font(.system(size: 10, weight: .semibold))
                  .foregroundStyle(Theme.ink2)
              }
              .buttonStyle(.borderless)
              .accessibilityLabel("Undo this edit")
            }
            .padding(.vertical, Theme.Space.s2 - 2)
          }
        }
        .padding(.leading, 22 + Theme.Space.s3)
        .padding(.bottom, Theme.Space.s2)
      }
    }
    .overlay(alignment: .bottom) {
      Rectangle().fill(Theme.hairline2).frame(height: 0.5)
    }
  }
}

// MARK: - Shared bits

private struct IconChip: View {
  let symbol: String
  let state: StagedOperationState
  let isMinor: Bool

  var body: some View {
    let tint: Color = state == .failed ? Theme.statusRed
      : state == .pendingConfirmation ? Theme.warn
      : isMinor ? Theme.ink2 : Theme.accentText
    let fill: Color = state == .failed ? Theme.statusRed.opacity(0.12)
      : state == .pendingConfirmation ? Theme.warnSoft
      : isMinor ? Theme.inset : Theme.accentSoft

    Image(systemName: symbol)
      .font(.system(size: 11, weight: .semibold))
      .foregroundStyle(tint)
      .frame(width: 22, height: 22)
      .background(fill, in: RoundedRectangle(cornerRadius: Theme.radiusChip, style: .continuous))
  }
}

private struct StatusPill: View {
  let text: String
  let tint: Color
  let fill: Color
  var body: some View {
    Text(text)
      .font(.system(size: 10, weight: .bold))
      .tracking(0.3)
      .foregroundStyle(tint)
      .monospacedDigit()
      .padding(.horizontal, Theme.Space.s2 - 2)
      .padding(.vertical, 2)
      .background(fill, in: Capsule())
  }
}

/// Per-state visual treatment for a ledger row.
private struct RowTreatment {
  var eyebrow: Color
  var headline: Color
  var fill: Color?
  var bar: Color?
  var border: Color?
  var badge: String?
  var badgeInk: Color = Theme.onAccent
  var badgeFill: Color = Theme.accent

  init(_ state: StagedOperationState, isMinor: Bool) {
    let eyebrowBase = isMinor ? Theme.faint : Theme.accentText
    switch state {
    case .staged, .retracted:
      eyebrow = eyebrowBase; headline = Theme.ink
    case .pendingConfirmation:
      eyebrow = Theme.warn; headline = Theme.ink
      fill = Theme.warnTint; bar = Theme.warn
    case .applying:
      eyebrow = eyebrowBase; headline = Theme.ink2
    case .applied:
      eyebrow = eyebrowBase; headline = Theme.ink2
      badge = "Synced"; badgeInk = Theme.onAccent; badgeFill = Theme.accent
    case .failed:
      eyebrow = Theme.statusRed; headline = Theme.ink
      fill = Theme.statusRed.opacity(0.08); bar = Theme.statusRed; border = Theme.statusRed.opacity(0.35)
      badge = "Not written"; badgeInk = .white; badgeFill = Theme.statusRed
    }
  }
}

private struct FlowLayout<Content: View>: View {
  let spacing: CGFloat
  let content: Content

  init(spacing: CGFloat, @ViewBuilder content: () -> Content) {
    self.spacing = spacing
    self.content = content()
  }

  var body: some View {
    HStack(spacing: spacing) {
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

// MARK: - Operation → ledger presentation

private extension StagedOperation {
  /// The concrete object the user must verify — never the generic verb.
  var ledgerHeadline: String {
    switch kind {
    case .createNextAction, .createProject, .addWaitingFor, .captureInbox,
         .processInboxItem, .activateSomeday, .resolveWaitingFor,
         .updateTaskTitle, .updateProjectTitle, .addNote, .archiveReference:
      return text ?? summary
    case .markTaskDone, .dropTask, .applyTags, .setProjectStatus,
         .markProjectReviewed, .setDueDate, .setDeferDate, .moveToSomeday,
         .confirmPending, .declinePending, .retract:
      return targetName ?? text ?? summary
    }
  }

  /// Old title shown beneath a rename so the change is legible.
  var ledgerWasTitle: String? {
    (kind == .updateTaskTitle || kind == .updateProjectTitle) ? targetName : nil
  }

  var ledgerDestination: String? {
    switch kind {
    case .addNote, .archiveReference, .moveToSomeday:
      return "Obsidian"
    case .createNextAction, .addWaitingFor, .createProject, .processInboxItem:
      return destinationName ?? targetName
    default:
      return nil
    }
  }

  var ledgerContextParts: [String] {
    var parts: [String] = []
    if let firstTag = appliedTags?.first {
      parts.append("#\(firstTag)")
    }
    if kind == .setProjectStatus, let status {
      parts.append(status.displayName)
    }
    if let date {
      switch kind {
      case .setDueDate: parts.append("due \(date.ledgerDate)")
      case .setDeferDate: parts.append("defer \(date.ledgerDate)")
      default: parts.append(date.ledgerDate)
      }
    }
    if let dest = ledgerDestination, dest != ledgerHeadline {
      parts.append("→ \(dest)")
    }
    return parts
  }
}

private extension OperationKind {
  var ledgerLabel: String {
    switch self {
    case .captureInbox: "Inbox item captured"
    case .archiveReference: "Reference archived"
    case .createNextAction: "Next action created"
    case .createProject: "New project staged"
    case .processInboxItem: "Inbox item processed"
    case .markTaskDone: "Marked complete"
    case .dropTask: "Dropped action"
    case .updateTaskTitle: "Action updated"
    case .updateProjectTitle: "Project renamed"
    case .applyTags: "Tags changed"
    case .setProjectStatus: "Status changed"
    case .markProjectReviewed: "Marked reviewed"
    case .setDeferDate: "Defer date set"
    case .setDueDate: "Due date set"
    case .addWaitingFor: "Waiting action created"
    case .resolveWaitingFor: "Waiting resolved"
    case .addNote: "Note appended"
    case .moveToSomeday: "Moved to Someday/Maybe"
    case .activateSomeday: "Activated Someday/Maybe"
    case .confirmPending: "Pending change confirmed"
    case .declinePending: "Pending change declined"
    case .retract: "Retracted"
    }
  }

  var ledgerSymbol: String {
    switch self {
    case .createNextAction, .captureInbox, .createProject, .processInboxItem, .addWaitingFor: "plus"
    case .markTaskDone, .markProjectReviewed, .resolveWaitingFor: "checkmark"
    case .dropTask, .moveToSomeday: "xmark"
    case .applyTags: "tag.fill"
    case .setDueDate, .setDeferDate: "calendar"
    case .archiveReference, .addNote: "note.text"
    case .updateTaskTitle, .updateProjectTitle, .setProjectStatus, .activateSomeday: "pencil"
    case .confirmPending: "checkmark.seal"
    case .declinePending: "xmark.seal"
    case .retract: "arrow.uturn.backward"
    }
  }

  var isMinorLedgerRow: Bool {
    switch self {
    case .addNote, .markProjectReviewed, .retract: true
    default: false
    }
  }

  var isClusterable: Bool {
    switch self {
    case .markTaskDone, .dropTask, .markProjectReviewed, .resolveWaitingFor, .applyTags, .archiveReference: true
    default: false
    }
  }
}

private extension Date {
  var ledgerDate: String {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateStyle = .medium
    formatter.timeStyle = .none
    return formatter.string(from: self)
  }
}
