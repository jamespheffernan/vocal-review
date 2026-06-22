import SwiftUI
import PithCore

struct StagedRailView: View {
  let operations: [StagedOperation]
  var availableTags: [OmniFocusTagSnapshot] = []
  var routingDestinations: [LLMRoutingDestinationContext] = []
  let onRetract: (String) -> Void
  var onEdit: (String, StagedOperationEdit) -> Void = { _, _ in }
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
                  availableTags: availableTags,
                  routingDestinations: routingDestinations,
                  onRetract: onRetract,
                  onEdit: onEdit,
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
  var availableTags: [OmniFocusTagSnapshot] = []
  var routingDestinations: [LLMRoutingDestinationContext] = []
  let onRetract: (String) -> Void
  var onEdit: (String, StagedOperationEdit) -> Void = { _, _ in }
  var onRetry: () -> Void = {}

  @State private var isEditingTitle = false
  @State private var titleDraft = ""
  @State private var showDatePopover = false
  @State private var dateDraft = Date()
  @FocusState private var titleFieldFocused: Bool

  private var isEditable: Bool {
    operation.state == .staged || operation.state == .pendingConfirmation
  }

  var body: some View {
    let treatment = RowTreatment(operation.kind, operation.state)

    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .top, spacing: Theme.Space.s3) {
        IconChip(kind: operation.kind, state: operation.state)

        VStack(alignment: .leading, spacing: 4) {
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

          headline(treatment)

          if let was = operation.ledgerWasTitle {
            Text("was \(was)")
              .font(.system(size: 12.5))
              .foregroundStyle(Theme.faint)
              .lineLimit(1)
          }

          tagsRow

          contextRow

          if operation.state == .pendingConfirmation {
            Text("Confirmation required")
              .font(.system(size: 11.5, weight: .semibold))
              .foregroundStyle(Theme.warn)
              .padding(.top, 2)
          }
        }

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

  // MARK: Headline — click to type a correction

  private var canEditTitle: Bool { isEditable && operation.supportsTitleEdit }

  @ViewBuilder
  private func headline(_ treatment: RowTreatment) -> some View {
    if isEditingTitle {
      TextField("Title", text: $titleDraft, axis: .vertical)
        .textFieldStyle(.plain)
        .font(.system(size: 15, weight: .medium))
        .foregroundStyle(Theme.ink)
        .focused($titleFieldFocused)
        .onSubmit(commitTitle)
        .onExitCommand { isEditingTitle = false }
        .padding(.vertical, 3)
        .padding(.horizontal, 7)
        .background(Theme.elevated, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Theme.accent.opacity(0.7), lineWidth: 1))
    } else {
      Text(operation.ledgerHeadline)
        .font(.system(size: 15, weight: .medium))
        .foregroundStyle(treatment.headline)
        .strikethrough(operation.state == .retracted)
        .lineLimit(3)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .onTapGesture { beginTitleEdit() }
        .help(canEditTitle ? "Click to edit" : "")
    }
  }

  private func beginTitleEdit() {
    guard canEditTitle else { return }
    titleDraft = operation.ledgerHeadline
    isEditingTitle = true
    titleFieldFocused = true
  }

  private func commitTitle() {
    isEditingTitle = false
    let trimmed = titleDraft.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, trimmed != operation.ledgerHeadline else { return }
    onEdit(operation.ref, .title(trimmed))
  }

  // MARK: Tags — click to pick from the OmniFocus tag list

  private var currentTags: [String] { operation.appliedTags ?? operation.targetTags ?? [] }

  private var supportsTagEdit: Bool {
    isEditable && operation.supportsTagEdit && !availableTags.isEmpty
  }

  @ViewBuilder
  private var tagsRow: some View {
    if supportsTagEdit {
      Menu {
        tagMenuContent
      } label: {
        tagsLabel
      }
      .menuStyle(.borderlessButton)
      .menuIndicator(.hidden)
      .fixedSize()
      .padding(.top, 1)
    } else if !operation.ledgerTagChips.isEmpty {
      FlowLayout(spacing: 5) {
        ForEach(operation.ledgerTagChips, id: \.self) { TagChip(text: $0) }
      }
      .padding(.top, 1)
    }
  }

  private var tagsLabel: some View {
    HStack(spacing: 5) {
      let chips = operation.ledgerTagChips
      if chips.isEmpty {
        Label("Add tag", systemImage: "tag")
          .font(.system(size: 11.5, weight: .medium))
          .foregroundStyle(Theme.accentText)
      } else {
        ForEach(chips, id: \.self) { TagChip(text: $0) }
        Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold)).foregroundStyle(Theme.faint)
      }
    }
  }

  @ViewBuilder
  private var tagMenuContent: some View {
    let groups = Dictionary(grouping: availableTags) { tag in
      tag.path.components(separatedBy: " : ").first ?? tag.path
    }
    ForEach(groups.keys.sorted(), id: \.self) { group in
      let tags = (groups[group] ?? []).sorted { $0.path < $1.path }
      if tags.count == 1, let only = tags.first {
        tagToggleButton(only)
      } else {
        Menu(group) {
          ForEach(tags) { tagToggleButton($0) }
        }
      }
    }
    if !currentTags.isEmpty {
      Divider()
      Button("Clear tags", role: .destructive) { onEdit(operation.ref, .tags([])) }
    }
  }

  private func tagToggleButton(_ tag: OmniFocusTagSnapshot) -> some View {
    Button {
      var set = currentTags
      if let index = set.firstIndex(of: tag.path) { set.remove(at: index) } else { set.append(tag.path) }
      onEdit(operation.ref, .tags(set))
    } label: {
      if currentTags.contains(tag.path) {
        Label(tag.path, systemImage: "checkmark")
      } else {
        Text(tag.path)
      }
    }
  }

  // MARK: Date / destination / status — editable chips

  private var supportsStatusEdit: Bool { isEditable && operation.kind == .setProjectStatus }
  private var supportsDateEdit: Bool { isEditable && (operation.kind == .setDueDate || operation.kind == .setDeferDate) }
  private var supportsDestinationEdit: Bool {
    isEditable && operation.destinationName != nil && operation.supportsDestinationEdit && !routingDestinations.isEmpty
  }

  @ViewBuilder
  private var contextRow: some View {
    if isEditable, supportsStatusEdit || supportsDateEdit || supportsDestinationEdit {
      FlowLayout(spacing: Theme.Space.s2) {
        if supportsStatusEdit { statusChip }
        if supportsDateEdit { dateChip }
        if supportsDestinationEdit { destinationChip }
      }
    } else if !operation.ledgerContextParts.isEmpty {
      FlowLayout(spacing: Theme.Space.s2) {
        ForEach(operation.ledgerContextParts, id: \.self) { part in
          Text(part).font(.system(size: 12.5)).foregroundStyle(Theme.ink2).monospacedDigit()
        }
      }
    }
  }

  private var statusChip: some View {
    Menu {
      ForEach(ProjectStatus.allCases, id: \.self) { status in
        Button {
          onEdit(operation.ref, .projectStatus(status))
        } label: {
          if operation.status == status { Label(status.displayName, systemImage: "checkmark") } else { Text(status.displayName) }
        }
      }
    } label: {
      EditableChip(text: operation.status?.displayName ?? "Status", icon: "circle.dashed")
    }
    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
  }

  private var destinationChip: some View {
    Menu {
      ForEach(routingDestinations, id: \.id) { destination in
        Button {
          onEdit(operation.ref, .destination(id: destination.id))
        } label: {
          if operation.destinationID == destination.id { Label(destination.name, systemImage: "checkmark") } else { Text(destination.name) }
        }
      }
    } label: {
      EditableChip(text: "→ \(operation.destinationName ?? "Destination")", icon: nil)
    }
    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
  }

  private var dateChip: some View {
    Button {
      dateDraft = operation.date ?? Date()
      showDatePopover = true
    } label: {
      EditableChip(text: dateChipLabel, icon: "calendar")
    }
    .buttonStyle(.plain)
    .popover(isPresented: $showDatePopover, arrowEdge: .bottom) {
      VStack(spacing: 10) {
        DatePicker("", selection: $dateDraft, displayedComponents: .date)
          .datePickerStyle(.graphical).labelsHidden().frame(width: 260)
        HStack {
          Button("Clear") { commitDate(nil) }.foregroundStyle(Theme.statusRed)
          Spacer()
          Button("Set") { commitDate(dateDraft) }.keyboardShortcut(.defaultAction)
        }
      }
      .padding(14)
    }
  }

  private var dateChipLabel: String {
    guard let date = operation.date else {
      return operation.kind == .setDeferDate ? "Set defer date" : "Set due date"
    }
    let prefix = operation.kind == .setDeferDate ? "defer" : "due"
    return "\(prefix) \(date.ledgerDate)"
  }

  private func commitDate(_ date: Date?) {
    showDatePopover = false
    onEdit(operation.ref, operation.kind == .setDeferDate ? .deferDate(date) : .dueDate(date))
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
          IconChip(kind: kind, state: .staged)

          VStack(alignment: .leading, spacing: 3) {
            Text(kind.ledgerLabel.uppercased())
              .font(.system(size: 11, weight: .bold))
              .tracking(0.5)
              .foregroundStyle(kind.ledgerTint)
            Text("\(operations.count) items")
              .font(.system(size: 15, weight: .medium))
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
  let kind: OperationKind
  let state: StagedOperationState

  var body: some View {
    // Kind drives the hue (add green / drop red / complete blue / edit neutral); the
    // safety-critical states still override so "needs confirmation" and "failed" stay obvious.
    let tint: Color = state == .failed ? Theme.statusRed
      : state == .pendingConfirmation ? Theme.warn
      : kind.ledgerTint
    let fill: Color = state == .failed ? Theme.statusRed.opacity(0.12)
      : state == .pendingConfirmation ? Theme.warnSoft
      : kind.ledgerTintSoft

    Image(systemName: kind.ledgerSymbol)
      .font(.system(size: 12, weight: .semibold))
      .foregroundStyle(tint)
      .frame(width: 24, height: 24)
      .background(fill, in: RoundedRectangle(cornerRadius: Theme.radiusChip, style: .continuous))
  }
}

/// A single OmniFocus tag, shown as a neutral chip so the context tag on every action is visible.
private struct TagChip: View {
  let text: String
  var body: some View {
    HStack(spacing: 3) {
      Image(systemName: "tag.fill").font(.system(size: 8, weight: .semibold))
      Text(text).font(.system(size: 11.5, weight: .medium))
    }
    .foregroundStyle(Theme.ink2)
    .padding(.horizontal, 7)
    .padding(.vertical, 2)
    .background(Theme.inset, in: Capsule())
    .overlay(Capsule().strokeBorder(Theme.hairline2, lineWidth: 0.5))
  }
}

/// An editable context value (date / destination / status) — a chip with a pencil affordance.
private struct EditableChip: View {
  let text: String
  var icon: String?

  var body: some View {
    HStack(spacing: 3) {
      if let icon { Image(systemName: icon).font(.system(size: 9, weight: .semibold)) }
      Text(text).font(.system(size: 12.5, weight: .medium)).monospacedDigit()
      Image(systemName: "pencil").font(.system(size: 8, weight: .semibold)).opacity(0.55)
    }
    .foregroundStyle(Theme.ink2)
    .padding(.horizontal, 7)
    .padding(.vertical, 2)
    .background(Theme.inset, in: Capsule())
    .overlay(Capsule().strokeBorder(Theme.hairline2, lineWidth: 0.5))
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

  init(_ kind: OperationKind, _ state: StagedOperationState) {
    // Every row carries its kind hue on the eyebrow + left bar so the ledger is scannable by intent.
    let kindTint = kind.ledgerTint
    switch state {
    case .staged, .retracted:
      eyebrow = kindTint; headline = Theme.ink; bar = kindTint
    case .pendingConfirmation:
      eyebrow = Theme.warn; headline = Theme.ink
      fill = Theme.warnTint; bar = Theme.warn
    case .applying:
      eyebrow = kindTint; headline = Theme.ink2; bar = kindTint
    case .applied:
      eyebrow = kindTint; headline = Theme.ink2; bar = kindTint
      badge = "Synced"; badgeInk = Theme.onAccent; badgeFill = Theme.accent
    case .failed:
      eyebrow = Theme.statusRed; headline = Theme.ink
      fill = Theme.statusRed.opacity(0.08); bar = Theme.statusRed; border = Theme.statusRed.opacity(0.35)
      badge = "Not written"; badgeInk = .white; badgeFill = Theme.statusRed
    }
  }
}

/// A real wrapping flow: chips/parts spill onto the next line instead of overflowing the rail.
private struct FlowLayout: Layout {
  var spacing: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let maxWidth = proposal.width ?? .greatestFiniteMagnitude
    var x: CGFloat = 0
    var y: CGFloat = 0
    var rowHeight: CGFloat = 0
    var widestRow: CGFloat = 0
    for subview in subviews {
      let size = subview.sizeThatFits(.unspecified)
      if x > 0, x + size.width > maxWidth {
        widestRow = max(widestRow, x - spacing)
        x = 0
        y += rowHeight + spacing
        rowHeight = 0
      }
      x += size.width + spacing
      rowHeight = max(rowHeight, size.height)
    }
    widestRow = max(widestRow, x - spacing)
    let width = maxWidth == .greatestFiniteMagnitude ? widestRow : maxWidth
    return CGSize(width: max(width, 0), height: y + rowHeight)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    var x = bounds.minX
    var y = bounds.minY
    var rowHeight: CGFloat = 0
    for subview in subviews {
      let size = subview.sizeThatFits(.unspecified)
      if x > bounds.minX, x + size.width > bounds.maxX {
        x = bounds.minX
        y += rowHeight + spacing
        rowHeight = 0
      }
      subview.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
      x += size.width + spacing
      rowHeight = max(rowHeight, size.height)
    }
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

  /// All tags on the action, shown as chips so every action's context tag is visible.
  var ledgerTagChips: [String] {
    let tags = appliedTags ?? targetTags ?? []
    return tags.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
  }

  /// The headline is freshly authored content the user can retitle inline.
  var supportsTitleEdit: Bool {
    switch kind {
    case .createNextAction, .createProject, .processInboxItem, .captureInbox,
         .updateTaskTitle, .updateProjectTitle, .addWaitingFor:
      return true
    default:
      return false
    }
  }

  var supportsTagEdit: Bool {
    switch kind {
    case .createNextAction, .createProject, .processInboxItem, .captureInbox,
         .updateTaskTitle, .addWaitingFor, .applyTags:
      return true
    default:
      return false
    }
  }

  var supportsDestinationEdit: Bool {
    switch kind {
    case .processInboxItem, .captureInbox, .createNextAction, .createProject, .addWaitingFor:
      return true
    default:
      return false
    }
  }

  var ledgerContextParts: [String] {
    var parts: [String] = []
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

  /// Semantic hue by intent: additions green, removals red, completions blue, edits/dates neutral.
  var ledgerTint: Color {
    switch self {
    case .createNextAction, .createProject, .captureInbox, .processInboxItem,
         .addWaitingFor, .activateSomeday:
      return Theme.accent
    case .dropTask:
      return Theme.statusRed
    case .moveToSomeday:
      return Theme.warn
    case .markTaskDone, .markProjectReviewed, .resolveWaitingFor, .confirmPending:
      return Theme.info
    case .updateTaskTitle, .updateProjectTitle, .setProjectStatus, .setDueDate,
         .setDeferDate, .applyTags, .addNote, .archiveReference:
      return Theme.ink2
    case .declinePending, .retract:
      return Theme.faint
    }
  }

  var ledgerTintSoft: Color {
    switch self {
    case .createNextAction, .createProject, .captureInbox, .processInboxItem,
         .addWaitingFor, .activateSomeday:
      return Theme.accentSoft
    case .dropTask:
      return Theme.statusRed.opacity(0.12)
    case .moveToSomeday:
      return Theme.warnSoft
    case .markTaskDone, .markProjectReviewed, .resolveWaitingFor, .confirmPending:
      return Theme.infoSoft
    default:
      return Theme.inset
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
