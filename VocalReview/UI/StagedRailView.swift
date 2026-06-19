import SwiftUI
import VocalReviewCore

struct StagedRailView: View {
  let operations: [StagedOperation]
  let onRetract: (String) -> Void
  let onUndoAll: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .firstTextBaseline) {
        SectionLabel("Edits this review")
        Spacer()
        Button("Undo all", action: onUndoAll)
          .buttonStyle(.borderless)
          .font(.system(size: 12, weight: .semibold))
          .foregroundStyle(operations.isEmpty ? Theme.faint : Theme.accentText)
          .disabled(operations.isEmpty)
      }

      Text("Confirm each is right - this is exactly what will be written.")
        .font(.system(size: 12))
        .foregroundStyle(Theme.faint)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 6)
        .padding(.bottom, 13)

      if operations.isEmpty {
        Text("No edits yet.")
          .font(.system(size: 13))
          .foregroundStyle(Theme.faint)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.top, 4)
      } else {
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(Array(operations.reversed().enumerated()), id: \.element.id) { index, operation in
              LedgerRow(
                operation: operation,
                isFresh: index == 0,
                onRetract: onRetract
              )
            }
          }
        }
      }

      Spacer(minLength: 12)

      Text("Edits apply to the page as you talk and sync to OmniFocus & Obsidian when you finish the review. Undo anything until then.")
        .font(.system(size: 11))
        .foregroundStyle(Theme.faint)
        .lineSpacing(2)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)
        .overlay(alignment: .top) {
          Rectangle()
            .fill(Theme.hairline2)
            .frame(height: 0.5)
        }
    }
    .padding(.horizontal, 18)
    .padding(.vertical, 20)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Theme.ledger)
  }
}

private struct LedgerRow: View {
  let operation: StagedOperation
  let isFresh: Bool
  let onRetract: (String) -> Void

  var body: some View {
    HStack(alignment: .top, spacing: 11) {
      Text(operation.kind.ledgerIcon)
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(operation.kind.isMinorLedgerRow ? Theme.ink2 : Theme.accentText)
        .frame(width: 22, height: 22)
        .background(
          operation.kind.isMinorLedgerRow ? Theme.inset : Theme.accentSoft,
          in: RoundedRectangle(cornerRadius: 7, style: .continuous)
        )

      VStack(alignment: .leading, spacing: 4) {
        Text(operation.kind.ledgerLabel.uppercased())
          .font(.system(size: 11, weight: .bold))
          .foregroundStyle(operation.kind.isMinorLedgerRow ? Theme.faint : Theme.accentText)

        Text(operation.ledgerValue)
          .font(.system(size: 13.5, weight: .medium))
          .foregroundStyle(Theme.ink)
          .lineLimit(3)
          .fixedSize(horizontal: false, vertical: true)

        if !operation.ledgerSublineParts.isEmpty {
          FlowLayout(spacing: 7) {
            ForEach(operation.ledgerSublineParts, id: \.self) { part in
              Text(part)
                .font(.system(size: 11.5, weight: part.hasPrefix("#") ? .semibold : .regular))
                .foregroundStyle(part.hasPrefix("#") ? Theme.accentText : Theme.faint)
            }
          }
        }

        if operation.state == .pendingConfirmation {
          Text("Confirmation required")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Theme.statusRed)
            .padding(.top, 2)
        }
      }

      Spacer(minLength: 4)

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
    .padding(.vertical, 12)
    .padding(.horizontal, isFresh ? 10 : 0)
    .background(isFresh ? Theme.accentTint : Color.clear, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
    .overlay(alignment: .bottom) {
      if !isFresh {
        Rectangle()
          .fill(Theme.hairline2)
          .frame(height: 0.5)
      }
    }
    .transition(.move(edge: .top).combined(with: .opacity))
    .animation(.easeOut(duration: 0.22), value: isFresh)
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

private extension StagedOperation {
  var ledgerValue: String {
    text ?? summary
  }

  var ledgerSublineParts: [String] {
    var parts: [String] = []
    if let firstTag = appliedTags?.first {
      parts.append("#\(firstTag)")
    }
    if let date {
      switch kind {
      case .setDueDate:
        parts.append("due \(date.ledgerDate)")
      case .setDeferDate:
        parts.append("defer \(date.ledgerDate)")
      default:
        parts.append(date.ledgerDate)
      }
    }
    if let targetName, !targetName.isEmpty {
      let sink = kind == .archiveReference || kind == .addNote || kind == .moveToSomeday ? "Obsidian" : targetName
      parts.append("-> \(sink)")
    } else if let targetRef, !targetRef.isEmpty {
      parts.append("-> \(targetRef)")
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
    case .retract: "Retracted"
    }
  }

  var ledgerIcon: String {
    switch self {
    case .createNextAction, .captureInbox, .createProject, .processInboxItem, .addWaitingFor: "plus"
    case .markTaskDone, .markProjectReviewed, .resolveWaitingFor: "check"
    case .dropTask, .moveToSomeday: "xmark"
    case .applyTags: "tag"
    case .setDueDate, .setDeferDate: "cal"
    case .archiveReference, .addNote: "note"
    case .updateTaskTitle, .updateProjectTitle, .setProjectStatus, .activateSomeday: "edit"
    case .retract: "undo"
    }
  }

  var isMinorLedgerRow: Bool {
    switch self {
    case .addNote, .markProjectReviewed, .retract:
      true
    default:
      false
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
