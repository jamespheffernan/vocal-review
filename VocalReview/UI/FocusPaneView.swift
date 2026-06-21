import SwiftUI
import VocalReviewCore

struct FocusPaneView: View {
  let snapshot: ReviewSnapshot
  let onRetract: (String) -> Void
  var dataSourceStatus: DataSourceStatus = .real

  @State private var editableNotes = ""
  @State private var lastSyncedExcerpt = ""
  @State private var closeAppeared = false
  @State private var skeletonPulse = false
  /// Ref of the staged edit whose object should briefly pulse in the focus pane,
  /// so the user sees an edit land while hearing the coach's read-back.
  @State private var echoTrailRef: String?

  private var inboxEyebrow: String {
    guard snapshot.progress.total > 0 else { return "Get Clear · Inbox" }
    let remaining = max(0, snapshot.progress.total - snapshot.progress.index + 1)
    return "Get Clear · Inbox · \(remaining) to clear"
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        if let project = snapshot.focus.project {
          projectDossier(project)
        } else if snapshot.stage == .close {
          closeSection
        } else if let task = snapshot.focus.tasks.first {
          inboxDossier(task)
        } else if dataSourceStatus == .pending {
          loadingState
        } else if dataSourceStatus == .blocked {
          blockedState
        } else {
          emptyState
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.top, 23)
      .padding(.horizontal, 32)
      .padding(.bottom, 112)
    }
    .background(Theme.content)
    .onAppear { syncEditableNotes() }
    .onChange(of: snapshot.focus.project?.id) { _, _ in syncEditableNotes(force: true) }
    .onChange(of: snapshot.focus.obsidianExcerpt) { _, _ in syncEditableNotes() }
    .onChange(of: snapshot.stagedOperations) { _, _ in pulseLatestFocusEdit() }
  }

  /// When a staged edit affecting the current focus lands, pulse its object so
  /// the user sees the edit while hearing the read-back. Auto-clears after the
  /// highlight finishes.
  private func pulseLatestFocusEdit() {
    guard let latest = latestFocusRelevantOperation() else { return }
    withAnimation(.easeOut(duration: 0.9)) {
      echoTrailRef = latest.ref
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
      if echoTrailRef == latest.ref {
        withAnimation(.easeOut(duration: 0.3)) { echoTrailRef = nil }
      }
    }
  }

  /// The most recent staged op that targets the current project or one of its
  /// visible tasks — the change the focus pane actually reflects.
  private func latestFocusRelevantOperation() -> StagedOperation? {
    guard let project = snapshot.focus.project else { return nil }
    let tasks = snapshot.focus.tasks
    return snapshot.stagedOperations.reversed().first { op in
      op.isActive && (op.matches(project) || tasks.contains { op.matches($0) })
    }
  }

  private func projectDossier(_ project: LLMProjectContext) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("\(snapshot.stage.displayName) · Project \(snapshot.progress.index) of \(snapshot.progress.total)")
        .font(.system(size: 11, weight: .semibold))
        .tracking(0.3)
        .monospacedDigit()
        .foregroundStyle(Theme.ink2)

      HStack(alignment: .firstTextBaseline, spacing: 12) {
        Text(projectDisplayName(for: project))
          .font(Theme.Fonts.title)
          .foregroundStyle(Theme.ink)
          .lineLimit(2)
          .fixedSize(horizontal: false, vertical: true)

        if snapshot.focus.tasks.contains(where: \.flagged) {
          Badge("Flagged", systemImage: "flag.fill")
        }

        let displayedStatus = projectDisplayStatus(for: project)
        if displayedStatus != .active {
          Badge(displayedStatus.displayName, systemImage: "pause.circle")
        }
      }
      .padding(.top, 5)

      metaFacts(for: project)
        .padding(.top, 9)

      reviewReason(for: project)
        .padding(.top, 10)

      Rectangle()
        .fill(Theme.hairline)
        .frame(height: 0.5)
        .padding(.top, 18)

      HStack(alignment: .top, spacing: 0) {
        workColumn(project)
          .frame(maxWidth: .infinity, alignment: .topLeading)
          .padding(.trailing, 24)

        contextColumn(project)
          .frame(maxWidth: 390, alignment: .topLeading)
          .padding(.leading, 24)
          .overlay(alignment: .leading) {
            Rectangle()
              .fill(Theme.hairline)
              .frame(width: 0.5)
          }
      }
      .padding(.top, 19)
    }
    .animation(.spring(response: 0.45, dampingFraction: 0.9), value: snapshot.focus.project?.id)
  }

  private func inboxDossier(_ task: LLMTaskContext) -> some View {
    VStack(alignment: .leading, spacing: 18) {
      Text(inboxEyebrow)
        .font(.system(size: 11, weight: .semibold))
        .tracking(0.3)
        .monospacedDigit()
        .foregroundStyle(Theme.ink2)

      Text("OmniFocus Inbox")
        .font(Theme.Fonts.title)
        .foregroundStyle(Theme.ink)

      NextActionHero(
        title: task.name,
        label: "Inbox item",
        badge: task.flagged ? "Flagged" : nil,
        tags: task.tags,
        dueDate: task.dueDate,
        stagedRef: nil,
        isPending: false,
        isEchoing: false,
        onRetract: onRetract
      )
    }
  }

  private var closeSection: some View {
    let edits = snapshot.stagedOperations.count
    return VStack(alignment: .leading, spacing: 16) {
      Image(systemName: "checkmark.seal.fill")
        .font(.system(size: 40))
        .foregroundStyle(Theme.accent)

      Text("Review complete")
        .font(Theme.Fonts.display)
        .foregroundStyle(Theme.ink)

      HStack(alignment: .top, spacing: 28) {
        closeStat(value: "\(snapshot.progress.reviewed)", label: "projects reviewed")
        if edits > 0 {
          closeStat(value: "\(edits)", label: edits == 1 ? "edit written" : "edits written")
        }
      }
      .padding(.top, 2)

      Text("Everything you confirmed has synced to OmniFocus and Obsidian.")
        .font(.system(size: 14))
        .foregroundStyle(Theme.ink2)
    }
    .scaleEffect(closeAppeared ? 1 : 0.96, anchor: .topLeading)
    .opacity(closeAppeared ? 1 : 0)
    .onAppear {
      withAnimation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.05)) {
        closeAppeared = true
      }
    }
  }

  private func closeStat(value: String, label: String) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(value)
        .font(.system(size: 30, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .foregroundStyle(Theme.accentText)
      Text(label)
        .font(.system(size: 12))
        .foregroundStyle(Theme.faint)
    }
  }

  private var loadingState: some View {
    VStack(alignment: .leading, spacing: 16) {
      Text("Loading your review")
        .font(Theme.Fonts.title)
        .foregroundStyle(Theme.ink)
      ForEach(0..<3, id: \.self) { _ in
        RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
          .fill(Theme.inset)
          .frame(height: 56)
          .opacity(skeletonPulse ? 0.45 : 0.9)
      }
      Text("Reading OmniFocus and Obsidian…")
        .font(.system(size: 13))
        .foregroundStyle(Theme.faint)
    }
    .onAppear {
      withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
        skeletonPulse = true
      }
    }
  }

  private var emptyState: some View {
    VStack(alignment: .leading, spacing: 10) {
      Image(systemName: "checkmark.circle")
        .font(.system(size: 36))
        .foregroundStyle(Theme.accent)
      Text("Nothing to review")
        .font(Theme.Fonts.title)
        .foregroundStyle(Theme.ink)
      Text("No active projects need attention right now.")
        .font(.system(size: 14))
        .foregroundStyle(Theme.ink2)
    }
  }

  private var blockedState: some View {
    VStack(alignment: .leading, spacing: 10) {
      Image(systemName: "exclamationmark.triangle")
        .font(.system(size: 36))
        .foregroundStyle(Theme.statusRed)
      Text("Couldn't load your data")
        .font(Theme.Fonts.title)
        .foregroundStyle(Theme.ink)
      Text("The review didn't start because your OmniFocus data wasn't available. See the message below.")
        .font(.system(size: 14))
        .foregroundStyle(Theme.ink2)
        .fixedSize(horizontal: false, vertical: true)
    }
  }

  private func workColumn(_ project: LLMProjectContext) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      sectionHeader("Next action")
      NextActionHero(
        title: nextActionTitle(for: project),
        label: nextActionLabel(for: project),
        badge: nextActionBadge(for: project),
        tags: nextActionTags(for: project),
        dueDate: nextActionDueDate(for: project),
        stagedRef: nextActionStagedRef(for: project),
        isPending: nextActionIsPending(for: project),
        isEchoing: isEchoing(nextActionStagedRef(for: project)),
        onRetract: onRetract
      )
      .padding(.top, 11)

      sectionGap

      sectionHeader("Open actions")
      VStack(spacing: 0) {
        let openTasks = openActionTasks(for: project)
        if openTasks.isEmpty {
          Text("No open actions after the staged edits.")
            .font(.system(size: 13.5))
            .foregroundStyle(Theme.faint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        } else {
          ForEach(openTasks, id: \.ref) { task in
            let edit = latestCurrentTaskEditOperation(for: task)
            ActionRow(
              title: updatedTitle(for: task),
              tags: updatedTags(for: task),
              dueDate: updatedDueDate(for: task),
              flagged: task.flagged,
              isCompleted: false,
              completionDate: nil,
              isPending: edit?.state == .pendingConfirmation,
              isEchoing: isEchoing(edit?.ref)
            )
          }
        }
      }
      .padding(.top, 10)

      sectionGap

      sectionHeader("Earlier")
      VStack(spacing: 0) {
        let completed = completedActionRows(for: project)
        if completed.isEmpty {
          Text("Nothing completed recently.")
            .font(.system(size: 13.5))
            .foregroundStyle(Theme.faint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        } else {
          ForEach(completed) { row in
            ActionRow(
              title: row.title,
              tags: [],
              dueDate: nil,
              flagged: false,
              isCompleted: true,
              completionDate: row.date,
              completedThisSession: row.thisSession
            )
          }
        }
      }
      .padding(.top, 10)
    }
  }

  private func contextColumn(_ project: LLMProjectContext) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      sectionHeader("Purpose", trailing: "Obsidian")
      VStack(alignment: .leading, spacing: 0) {
        Text(purposeText)
          .font(.system(size: 14.5, weight: .medium))
          .foregroundStyle(Theme.ink)
          .lineSpacing(3)
          .fixedSize(horizontal: false, vertical: true)
      }
      .padding(.leading, 13)
      .overlay(alignment: .leading) {
        Rectangle()
          .fill(Theme.accentSoft)
          .frame(width: 2)
      }
      .padding(.top, 11)

      sectionGap

      sectionHeader("Notes", leadingAccessory: "editable", trailing: "Obsidian")

      TextEditor(text: $editableNotes)
        .font(.system(size: 13))
        .foregroundStyle(Theme.ink2)
        .scrollContentBackground(.hidden)
        .background(Theme.content)
        .frame(minHeight: 170)
        .padding(10)
        .overlay {
          RoundedRectangle(cornerRadius: 8, style: .continuous)
            .strokeBorder(Theme.hairline, lineWidth: 0.5)
        }
        .padding(.top, 10)

      if let appended = latestNoteAppend(for: project) {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
          Text(appended.ledgerValue)
            .font(.system(size: 12.5, weight: .medium))
            .foregroundStyle(Theme.accentText)
            .fixedSize(horizontal: false, vertical: true)
          Text("added")
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .padding(.top, 8)
      }
    }
  }

  private func metaFacts(for project: LLMProjectContext) -> some View {
    FlowFacts {
      if let folder = project.folder, !folder.isEmpty {
        MetaFact(folder)
      }
      if let status = latestProjectStatusOperation(for: project)?.status {
        MetaFact("Staged status \(status.displayName)")
      }
      if let dueDate = latestProjectDateOperation(for: project, kind: .setDueDate)?.date {
        MetaFact("Staged due \(dueDate.shortMonthDay)")
      }
      if let deferDate = latestProjectDateOperation(for: project, kind: .setDeferDate)?.date {
        MetaFact("Staged defer \(deferDate.shortMonthDay)")
      }
      MetaFact("Opened \(project.added?.shortMonthYear ?? "unknown")")
      MetaFact("Last touched \(project.modified?.relativeDescription ?? "unknown")")
      MetaFact("Reviewed \(project.lastReviewed?.shortMonthDay ?? "never")")
    }
  }

  private func reviewReason(for project: LLMProjectContext) -> some View {
    Text(reviewReasonText(for: project))
      .font(.system(size: 13))
      .foregroundStyle(Theme.ink2)
      .lineSpacing(4)
      .fixedSize(horizontal: false, vertical: true)
  }

  private func reviewReasonText(for project: LLMProjectContext) -> AttributedString {
    var lead = AttributedString("Up for review")
    lead.foregroundColor = Theme.ink2
    lead.font = .system(size: 13, weight: .semibold)

    let reason: String
    if project.stalled {
      reason = " — it has not moved recently and needs an exact next action."
    } else if snapshot.focus.tasks.isEmpty {
      reason = " — it has no visible next action."
    } else {
      reason = " — confirm the next action and fix only what is inaccurate."
    }

    return lead + AttributedString(reason)
  }

  private func sectionHeader(
    _ title: String,
    leadingAccessory: String? = nil,
    trailing: String? = nil
  ) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 9) {
      SectionLabel(title)
      if let leadingAccessory {
        Text(leadingAccessory)
          .font(.system(size: 11, weight: .medium))
          .foregroundStyle(Theme.accentText)
      }
      Spacer(minLength: 8)
      if let trailing {
        Text(trailing.uppercased())
          .font(.system(size: 10, weight: .semibold))
          .tracking(0.5)
          .foregroundStyle(Theme.faint)
      }
    }
  }

  private var sectionGap: some View {
    Spacer()
      .frame(height: 24)
  }

  private var purposeText: String {
    let extracted = extractSection("Purpose", from: snapshot.focus.obsidianExcerpt)
      ?? extractSection("Vision", from: snapshot.focus.obsidianExcerpt)
    if let extracted, !extracted.isEmpty {
      return extracted
    }
    return firstBodyLine(from: snapshot.focus.obsidianExcerpt)
      ?? "No purpose captured yet. The coach can define one during this review."
  }

  private func syncEditableNotes(force: Bool = false) {
    let excerpt = snapshot.focus.obsidianExcerpt ?? ""
    // Snapshots refresh after every turn; only adopt the new excerpt when the
    // user hasn't typed into the notes field, so in-progress edits survive.
    // Moving to a different project always resets.
    if force || editableNotes == lastSyncedExcerpt {
      editableNotes = excerpt
    }
    lastSyncedExcerpt = excerpt
  }

  private func latestNextActionOperation(for project: LLMProjectContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { operation in
      (operation.kind == .createNextAction || operation.kind == .addWaitingFor)
        && operation.matches(project)
    }
  }

  private func latestProjectTitleOperation(for project: LLMProjectContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == .updateProjectTitle && $0.matches(project) }
  }

  private func latestProjectStatusOperation(for project: LLMProjectContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == .setProjectStatus && $0.matches(project) }
  }

  private func latestProjectDateOperation(for project: LLMProjectContext, kind: OperationKind) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == kind && $0.matches(project) }
  }

  private func projectDisplayName(for project: LLMProjectContext) -> String {
    latestProjectTitleOperation(for: project)?.summary ?? project.name
  }

  private func projectDisplayStatus(for project: LLMProjectContext) -> ProjectStatus {
    latestProjectStatusOperation(for: project)?.status ?? project.status
  }

  private func latestNoteAppend(for project: LLMProjectContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == .addNote && $0.matches(project) }
  }

  private func nextActionTitle(for project: LLMProjectContext) -> String {
    if let staged = latestNextActionOperation(for: project) {
      return staged.ledgerValue
    }
    if let first = snapshot.focus.tasks.first, let updated = latestCurrentTaskTitleOperation(for: first) {
      return updated.summary
    }
    return snapshot.focus.tasks.first?.name ?? "No next action defined."
  }

  private func nextActionLabel(for project: LLMProjectContext) -> String {
    if latestNextActionOperation(for: project) != nil {
      return "Staged next action"
    }
    if let first = snapshot.focus.tasks.first, latestCurrentTaskEditOperation(for: first) != nil {
      return "Updated current action"
    }
    return "Now"
  }

  private func nextActionBadge(for project: LLMProjectContext) -> String? {
    if let staged = latestNextActionOperation(for: project) {
      return staged.state == .pendingConfirmation ? "Needs confirmation" : "Just added"
    }
    if let first = snapshot.focus.tasks.first, let staged = latestCurrentTaskEditOperation(for: first) {
      return staged.state == .pendingConfirmation ? "Needs confirmation" : "Staged"
    }
    guard let first = snapshot.focus.tasks.first else { return nil }
    if first.flagged { return "Flagged" }
    if first.name.split(separator: " ").count < 2 { return "Not a physical action" }
    return nil
  }

  private func nextActionTags(for project: LLMProjectContext) -> [String] {
    if let staged = latestNextActionOperation(for: project), let tags = staged.appliedTags, !tags.isEmpty {
      return tags
    }
    if let first = snapshot.focus.tasks.first, let tags = latestCurrentTaskTagOperation(for: first)?.appliedTags, !tags.isEmpty {
      return tags
    }
    return snapshot.focus.tasks.first?.tags ?? []
  }

  private func nextActionDueDate(for project: LLMProjectContext) -> Date? {
    if let nextDate = latestNextActionOperation(for: project)?.date {
      return nextDate
    }
    if let first = snapshot.focus.tasks.first, let stagedDate = latestCurrentTaskDueDateOperation(for: first)?.date {
      return stagedDate
    }
    return snapshot.focus.tasks.first?.dueDate
  }

  private func nextActionIsPending(for project: LLMProjectContext) -> Bool {
    if let staged = latestNextActionOperation(for: project) {
      return staged.state == .pendingConfirmation
    }
    if let first = snapshot.focus.tasks.first, let staged = latestCurrentTaskEditOperation(for: first) {
      return staged.state == .pendingConfirmation
    }
    return false
  }

  /// True while the given staged edit's object should pulse (echo-trail).
  private func isEchoing(_ ref: String?) -> Bool {
    guard let ref, let echoTrailRef else { return false }
    return ref == echoTrailRef
  }

  private func nextActionStagedRef(for project: LLMProjectContext) -> String? {
    if let ref = latestNextActionOperation(for: project)?.ref {
      return ref
    }
    if let first = snapshot.focus.tasks.first {
      return latestCurrentTaskEditOperation(for: first)?.ref
    }
    return nil
  }

  private func openActionTasks(for project: LLMProjectContext) -> [LLMTaskContext] {
    let completedIDs = Set(stagedCompletionOperations(for: project).compactMap(\.targetID))
    let firstRef = snapshot.focus.tasks.first?.ref
    return snapshot.focus.tasks.filter { task in
      !completedIDs.contains(task.id) && task.ref != firstRef
    }
  }

  private func stagedCompletionOperations(for project: LLMProjectContext) -> [StagedOperation] {
    snapshot.stagedOperations.filter { operation in
      (operation.kind == .markTaskDone || operation.kind == .dropTask) && operation.matches(project)
    }
  }

  private func completedActionRows(for project: LLMProjectContext) -> [CompletedActionRowModel] {
    let stagedRows = stagedCompletionOperations(for: project).map {
      CompletedActionRowModel(id: $0.ref, title: $0.targetName ?? $0.summary, date: $0.createdAt, thisSession: true)
    }
    let completedRows = snapshot.focus.recentlyCompletedTasks.map {
      CompletedActionRowModel(id: $0.ref, title: $0.name, date: $0.completionDate, thisSession: false)
    }
    return stagedRows + completedRows
  }

  private func updatedTitle(for task: LLMTaskContext) -> String {
    snapshot.stagedOperations.reversed().first {
      $0.kind == .updateTaskTitle && $0.matches(task)
    }?.summary ?? task.name
  }

  private func updatedTags(for task: LLMTaskContext) -> [String] {
    snapshot.stagedOperations.reversed().first {
      $0.kind == .applyTags && $0.matches(task)
    }?.appliedTags ?? task.tags
  }

  private func updatedDueDate(for task: LLMTaskContext) -> Date? {
    snapshot.stagedOperations.reversed().first {
      $0.kind == .setDueDate && $0.matches(task)
    }?.date ?? task.dueDate
  }

  private func latestCurrentTaskEditOperation(for task: LLMTaskContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first {
      ($0.kind == .updateTaskTitle || $0.kind == .applyTags || $0.kind == .setDueDate || $0.kind == .setDeferDate)
        && $0.matches(task)
    }
  }

  private func latestCurrentTaskTitleOperation(for task: LLMTaskContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == .updateTaskTitle && $0.matches(task) }
  }

  private func latestCurrentTaskTagOperation(for task: LLMTaskContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == .applyTags && $0.matches(task) }
  }

  private func latestCurrentTaskDueDateOperation(for task: LLMTaskContext) -> StagedOperation? {
    snapshot.stagedOperations.reversed().first { $0.kind == .setDueDate && $0.matches(task) }
  }
}

private struct NextActionHero: View {
  let title: String
  let label: String
  let badge: String?
  let tags: [String]
  let dueDate: Date?
  let stagedRef: String?
  /// The shown value is a low-confidence (mis-heard) staged value — render warm.
  var isPending: Bool = false
  /// Briefly pulse the card as a staged edit lands (echo-trail).
  var isEchoing: Bool = false
  let onRetract: (String) -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(spacing: 9) {
        Text(label.uppercased())
          .font(.system(size: 11, weight: .bold))
          .tracking(0.5)
          .foregroundStyle(isPending ? Theme.warn : Theme.accentText)
        if let badge {
          Text(badge.uppercased())
            .font(.system(size: 9, weight: .bold))
            .tracking(0.6)
            .foregroundStyle(isPending ? Theme.warn : Theme.onAccent)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(
              isPending ? Theme.warnSoft : Theme.accent,
              in: RoundedRectangle(cornerRadius: 6, style: .continuous)
            )
        }
      }

      Text(title)
        .font(Theme.Fonts.heroAction)
        .foregroundStyle(Theme.ink)
        .lineSpacing(0)
        .fixedSize(horizontal: false, vertical: true)
        .warmUnderline(isPending)
        .padding(.top, 8)

      HStack(spacing: 9) {
        ForEach(tags.prefix(2), id: \.self) { tag in
          Text("#\(tag)")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(isPending ? Theme.warn : Theme.accentText)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
              isPending ? Theme.warnSoft : Theme.accentSoft,
              in: RoundedRectangle(cornerRadius: 6, style: .continuous)
            )
        }
        if let dueDate {
          Text("due \(dueDate.shortMonthDay)")
            .font(.system(size: 12.5))
            .foregroundStyle(isPending ? Theme.warn : Theme.ink2)
            .warmUnderline(isPending)
        }
        Spacer(minLength: 8)
        if let stagedRef {
          Button("Undo") {
            onRetract(stagedRef)
          }
          .buttonStyle(.borderless)
          .font(.system(size: 12, weight: .medium))
          .foregroundStyle(Theme.ink2)
        }
      }
      .padding(.top, 12)
    }
    .padding(.top, 12)
    .padding(.bottom, 14)
    .padding(.leading, 18)
    .padding(.trailing, 18)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      (isPending ? Theme.warnTint : Theme.accentTint),
      in: RoundedRectangle(cornerRadius: 10, style: .continuous)
    )
    .overlay(alignment: .leading) {
      Rectangle()
        .fill(isPending ? Theme.warn : Theme.accent)
        .frame(width: 3)
    }
    .overlay {
      RoundedRectangle(cornerRadius: 10, style: .continuous)
        .strokeBorder(isPending ? Theme.warn.opacity(0.4) : Theme.accentSoft, lineWidth: 0.5)
    }
    .echoTrailHighlight(isEchoing)
  }
}

private struct ActionRow: View {
  let title: String
  let tags: [String]
  let dueDate: Date?
  let flagged: Bool
  let isCompleted: Bool
  let completionDate: Date?
  var completedThisSession: Bool = false
  /// The shown value is a low-confidence (mis-heard) staged value — render warm.
  var isPending: Bool = false
  /// Briefly pulse the row as a staged edit lands (echo-trail).
  var isEchoing: Bool = false

  var body: some View {
    HStack(alignment: .center, spacing: 11) {
      RoundedRectangle(cornerRadius: 5, style: .continuous)
        .strokeBorder(isCompleted ? Color.clear : (flagged ? Theme.accent : Theme.faint), lineWidth: isCompleted ? 0 : 1.5)
        .background(
          RoundedRectangle(cornerRadius: 5, style: .continuous)
            .fill(isCompleted ? (completedThisSession ? Theme.accent : Theme.hairline) : (flagged ? Theme.accentSoft : Color.clear))
        )
        .overlay {
          if isCompleted {
            Image(systemName: "checkmark")
              .font(.system(size: 8, weight: .bold))
              .foregroundStyle(completedThisSession ? Theme.onAccent : Theme.content)
          }
        }
        .frame(width: 15, height: 15)

      Text(title)
        .font(.system(size: 13.5))
        .foregroundStyle(isPending && !isCompleted ? Theme.warn : (isCompleted ? (completedThisSession ? Theme.ink2 : Theme.done) : Theme.ink))
        .strikethrough(isCompleted, color: completedThisSession ? Theme.ink2 : Theme.done)
        .warmUnderline(isPending && !isCompleted)
        .lineLimit(2)
        .fixedSize(horizontal: false, vertical: true)

      Spacer(minLength: 8)

      HStack(spacing: 9) {
        if flagged && !isCompleted {
          Text("Flagged")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Theme.accentText)
        } else if let firstTag = tags.first, !isCompleted {
          Text(tagLabel(firstTag))
            .font(.system(size: 11, weight: firstTag.localizedCaseInsensitiveContains("waiting") ? .medium : .semibold))
            .foregroundStyle(firstTag.localizedCaseInsensitiveContains("waiting") ? Theme.ink2 : Theme.accentText)
            .padding(.horizontal, 9)
            .padding(.vertical, 2)
            .background(
              firstTag.localizedCaseInsensitiveContains("waiting") ? Theme.inset : Theme.accentSoft,
              in: RoundedRectangle(cornerRadius: 6, style: .continuous)
            )
        }
        if let dueDate, !isCompleted {
          Text(dueDate.shortMonthDay)
            .font(.system(size: 11))
            .foregroundStyle(Theme.faint)
        }
        if isCompleted, completedThisSession {
          Text("this review")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Theme.accentText)
        } else if let completionDate, isCompleted {
          Text(completionDate.shortMonthDay)
            .font(.system(size: 11))
            .foregroundStyle(Theme.faint)
        }
      }
    }
    .padding(.vertical, 8)
    .overlay(alignment: .bottom) {
      Rectangle()
        .fill(Theme.hairline2)
        .frame(height: 0.5)
    }
    .echoTrailHighlight(isEchoing)
  }

  private func tagLabel(_ tag: String) -> String {
    tag.localizedCaseInsensitiveContains("waiting") ? "Waiting · \(tag)" : "#\(tag)"
  }
}

private struct Badge: View {
  let text: String
  let systemImage: String

  init(_ text: String, systemImage: String) {
    self.text = text
    self.systemImage = systemImage
  }

  var body: some View {
    Label(text, systemImage: systemImage)
      .font(.system(size: 11, weight: .semibold))
      .foregroundStyle(Theme.accentText)
      .labelStyle(.titleAndIcon)
  }
}

private struct FlowFacts<Content: View>: View {
  let content: Content

  init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  var body: some View {
    HStack(spacing: 9) {
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct MetaFact: View {
  let text: String

  init(_ text: String) {
    self.text = text
  }

  var body: some View {
    Text(text)
      .font(.system(size: 12))
      .foregroundStyle(Theme.faint)
      .lineLimit(1)
  }
}

private extension View {
  /// Dotted warn-colored underline marking a low-confidence (mis-heard) value,
  /// mirroring the ledger's pending treatment so a mishearing shows on the object.
  @ViewBuilder
  func warmUnderline(_ active: Bool) -> some View {
    if active {
      overlay(alignment: .bottom) {
        Line()
          .stroke(Theme.warn, style: StrokeStyle(lineWidth: 1, dash: [1.5, 2.5]))
          .frame(height: 1)
          .offset(y: 2)
      }
    } else {
      self
    }
  }

  /// Transient accent-tint pulse so the user sees a staged edit land on its
  /// object while hearing the coach's read-back.
  @ViewBuilder
  func echoTrailHighlight(_ active: Bool) -> some View {
    overlay {
      RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
        .fill(Theme.accentSoft)
        .opacity(active ? 0.9 : 0)
        .allowsHitTesting(false)
    }
    .overlay {
      RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
        .strokeBorder(Theme.accent.opacity(active ? 0.9 : 0), lineWidth: 1.5)
        .allowsHitTesting(false)
    }
  }
}

/// A single horizontal hairline used for the warm dotted underline.
private struct Line: Shape {
  func path(in rect: CGRect) -> Path {
    var path = Path()
    path.move(to: CGPoint(x: 0, y: rect.midY))
    path.addLine(to: CGPoint(x: rect.width, y: rect.midY))
    return path
  }
}

private struct CompletedActionRowModel: Identifiable {
  let id: String
  let title: String
  let date: Date?
  var thisSession: Bool = false
}

private extension StagedOperation {
  var ledgerValue: String {
    text ?? summary
  }

  func matches(_ project: LLMProjectContext) -> Bool {
    if let targetID, targetID == project.id { return true }
    if let targetName, targetName == project.name { return true }
    return targetRef == project.ref && targetID == nil
  }

  func matches(_ task: LLMTaskContext) -> Bool {
    if let targetID, targetID == task.id { return true }
    if let targetName, targetName == task.name { return true }
    return targetRef == task.ref && targetID == nil
  }
}

private extension Date {
  var shortMonthDay: String {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateFormat = "MMM d"
    return formatter.string(from: self)
  }

  var shortMonthYear: String {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateFormat = "MMM yyyy"
    return formatter.string(from: self)
  }

  var relativeDescription: String {
    let formatter = RelativeDateTimeFormatter()
    formatter.unitsStyle = .abbreviated
    return formatter.localizedString(for: self, relativeTo: Date())
  }
}

private func extractSection(_ name: String, from markdown: String?) -> String? {
  guard let markdown else { return nil }
  let lines = markdown.components(separatedBy: .newlines)
  guard let start = lines.firstIndex(where: { $0.trimmingCharacters(in: .whitespaces).localizedCaseInsensitiveCompare("## \(name)") == .orderedSame }) else {
    return nil
  }
  let body = lines.dropFirst(start + 1).prefix { !$0.hasPrefix("## ") }
  return body.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
}

private func firstBodyLine(from markdown: String?) -> String? {
  markdown?
    .components(separatedBy: .newlines)
    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    .first { !$0.isEmpty && !$0.hasPrefix("#") && !$0.hasPrefix("---") }
}
