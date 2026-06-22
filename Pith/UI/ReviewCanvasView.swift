import AppKit
import SwiftUI
import PithCore
import PithIntegrations

struct ReviewCanvasView: View {
  @Bindable var model: ReviewCanvasModel
  @Environment(\.openSettings) private var openSettings
  @FocusState private var inputFocused: Bool
  @AppStorage("vr.appearance") private var appearance: AppearanceMode = .system
  @State private var showTextEntry = false
  @State private var showTranscript = false

  var body: some View {
    VStack(spacing: 0) {
      toolbar
      ZStack(alignment: .bottom) {
        HStack(spacing: 0) {
          FocusPaneView(snapshot: model.snapshot, onRetract: model.retract, dataSourceStatus: model.dataSourceStatus)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

          Rectangle()
            .fill(Theme.hairline)
            .frame(width: 0.5)

          StagedRailView(
            operations: model.snapshot.stagedOperations,
            availableTags: model.snapshot.availableTags,
            routingDestinations: model.snapshot.routingDestinations,
            onRetract: model.retract,
            onEdit: model.editStaged,
            onUndoAll: model.undoAllEdits,
            onRetry: model.commitStage
          )
          .frame(width: Theme.railWidth)
          .frame(maxHeight: .infinity)
        }

        voiceOverlay
          .padding(.trailing, Theme.railWidth)
          .padding(.bottom, 22)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .background(Theme.content)
    .tint(Theme.accent)
    .preferredColorScheme(appearance.colorScheme)
    .task {
      if !model.canUseVoice { inputFocused = true }
      await model.startSessionIfNeeded()
      if !model.canUseVoice { inputFocused = true }
    }
    .onChange(of: model.micState) { _, state in
      if (!model.canUseVoice || showTextEntry), state == .idle || state == .listening {
        inputFocused = true
      }
    }
  }

  // MARK: Toolbar

  private var toolbar: some View {
    HStack(spacing: 12) {
      HStack(alignment: .firstTextBaseline, spacing: 9) {
        Text("Pith")
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(Theme.ink)
        Text(toolbarProgressLabel)
          .font(.system(size: 12))
          .monospacedDigit()
          .foregroundStyle(Theme.ink2)
          .lineLimit(1)
      }

      progressBar

      VStack(alignment: .leading, spacing: 2) {
        Text(model.runtimeProfileSummary)
          .font(.system(size: 10, weight: .semibold))
          .foregroundStyle(Theme.faint)
          .lineLimit(1)
          .truncationMode(.middle)
        Text(model.dataSourceLabel)
          .font(.system(size: 10))
          .foregroundStyle(model.dataSourceStatus == .blocked ? Theme.statusRed : Theme.faint)
          .lineLimit(1)
          .truncationMode(.middle)
      }
      .frame(maxWidth: 240, alignment: .leading)

      Spacer(minLength: 12)

      if let summary = model.lastCommitSummary {
        Text(summary)
          .font(.system(size: 12))
          .foregroundStyle(Theme.ink2)
          .lineLimit(1)
          .truncationMode(.tail)
          .layoutPriority(-1)
      }

      Button {
        model.openAuditLog()
      } label: {
        Label("Open audit", systemImage: "doc.text.magnifyingglass")
      }
      .buttonStyle(.bordered)
      .controlSize(.small)
      .disabled(model.auditURL == nil)
      .help("Open audit transcript")

      Button {
        model.undoLatestEdit()
      } label: {
        Label("Undo", systemImage: "arrow.uturn.backward")
      }
      .buttonStyle(.bordered)
      .controlSize(.small)
      .disabled(model.snapshot.stagedOperations.isEmpty)

      Button {
        appearance = appearance.next
      } label: {
        Image(systemName: appearance.symbol)
      }
      .buttonStyle(.bordered)
      .controlSize(.small)
      .help("Appearance: \(appearance.label)")
      .accessibilityLabel("Appearance: \(appearance.label)")

      Button {
        openSettings()
      } label: {
        Image(systemName: "slider.horizontal.3")
      }
      .buttonStyle(.bordered)
      .controlSize(.small)
      .help("Settings")
      .accessibilityLabel("Settings")

      Button {
        model.commitStage()
      } label: {
        if model.isCommitting {
          HStack(spacing: 6) {
            ProgressView().controlSize(.small)
            Text("Writing…")
          }
        } else {
          Text("Finish review")
        }
      }
      .buttonStyle(.borderedProminent)
      .controlSize(.small)
      .disabled(!model.canFinishReview || model.isCommitting)
    }
    .padding(.horizontal, 16)
    .frame(height: 50)
    .background(Theme.bar)
    .overlay(alignment: .bottom) {
      Rectangle()
        .fill(Theme.hairline)
        .frame(height: 0.5)
      }
  }

  private var progressBar: some View {
    HStack(spacing: 3) {
      ForEach(0..<progressSegmentCount, id: \.self) { index in
        Capsule()
          .fill(index < filledProgressSegments ? Theme.accent : Theme.track)
          .frame(width: 16, height: 3)
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Review progress")
    .accessibilityValue(toolbarProgressLabel)
  }

  private var progressSegmentCount: Int {
    max(1, min(model.snapshot.progress.total, 8))
  }

  private var filledProgressSegments: Int {
    min(progressSegmentCount, max(model.snapshot.progress.index, model.snapshot.progress.reviewed))
  }

  private var toolbarProgressLabel: String {
    guard model.snapshot.progress.total > 0 else { return "\(model.snapshot.stage.displayName) · no items" }
    if model.snapshot.stage == .close {
      return "Complete · \(model.snapshot.progress.reviewed) of \(model.snapshot.progress.total)"
    }
    return "\(model.snapshot.stage.displayName) · \(model.snapshot.progress.index) of \(model.snapshot.progress.total)"
  }

  // MARK: Voice

  private var voiceOverlay: some View {
    VStack(spacing: 8) {
      if showTranscript {
        TranscriptRibbonView(turns: model.snapshot.transcript, micState: model.micState, preferredHeight: 220)
          .frame(maxWidth: 620)
          .background(Theme.hud, in: RoundedRectangle(cornerRadius: Theme.radiusLarge, style: .continuous))
          .overlay {
            RoundedRectangle(cornerRadius: Theme.radiusLarge, style: .continuous)
              .strokeBorder(Theme.hairline, lineWidth: 0.5)
          }
          .shadow(color: Color.black.opacity(0.14), radius: 22, x: 0, y: 10)
          .padding(.horizontal, 16)
          .transition(.move(edge: .bottom).combined(with: .opacity))
      }

      if let error = model.errorMessage {
        Text(error)
          .font(.system(size: 12))
          .foregroundStyle(Theme.statusRed)
          .lineLimit(2)
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
          .background(Theme.hud, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
          .overlay {
            RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
              .strokeBorder(Theme.statusRed.opacity(0.3), lineWidth: 0.5)
          }
      }

      commitResultBanner

      if shouldShowReplyHUD {
        expandedVoiceHUD
      } else {
        voicePill
      }

      Button {
        withAnimation(.easeOut(duration: 0.2)) { showTranscript.toggle() }
      } label: {
        Label(showTranscript ? "Hide conversation" : "Show conversation", systemImage: "text.bubble")
          .font(.system(size: 11, weight: .medium))
      }
      .buttonStyle(.plain)
      .foregroundStyle(Theme.faint)
      .opacity(model.snapshot.transcript.isEmpty ? 0 : 1)
    }
    .frame(maxWidth: .infinity, alignment: .center)
    .animation(.easeOut(duration: 0.22), value: model.commitPhase)
  }

  @ViewBuilder
  private var commitResultBanner: some View {
    switch model.commitPhase {
    case let .succeeded(applied, reviewed):
      commitBanner(
        icon: "checkmark.seal.fill",
        tint: Theme.accent,
        fill: Theme.accentTint,
        text: "Wrote \(applied) change\(applied == 1 ? "" : "s")\(reviewed > 0 ? " · \(reviewed) reviewed" : "") to OmniFocus & Obsidian."
      )
    case let .partial(applied, failed):
      commitBanner(
        icon: "exclamationmark.triangle.fill",
        tint: Theme.warn,
        fill: Theme.warnTint,
        text: "Wrote \(applied), but \(failed) didn't save. Check the ledger and retry."
      )
    case let .failed(message):
      commitBanner(
        icon: "xmark.octagon.fill",
        tint: Theme.statusRed,
        fill: Theme.statusRed.opacity(0.1),
        text: "Nothing was written — \(message)"
      )
    case .idle, .committing:
      EmptyView()
    }
  }

  private func commitBanner(icon: String, tint: Color, fill: Color, text: String) -> some View {
    HStack(spacing: 10) {
      Image(systemName: icon)
        .font(.system(size: 14))
        .foregroundStyle(tint)
      Text(text)
        .font(.system(size: 12.5, weight: .medium))
        .foregroundStyle(Theme.ink)
        .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 8)
      Button {
        model.dismissCommitResult()
      } label: {
        Image(systemName: "xmark")
          .font(.system(size: 11, weight: .semibold))
          .foregroundStyle(Theme.ink2)
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Dismiss")
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 10)
    .frame(maxWidth: 620)
    .background(fill, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
        .strokeBorder(tint.opacity(0.3), lineWidth: 0.5)
    }
    .padding(.horizontal, 16)
    .transition(.move(edge: .bottom).combined(with: .opacity))
  }

  private var voicePill: some View {
    HStack(spacing: 12) {
      micButton(diameter: 44)

      Text(coachCaption)
        .font(.system(size: 14))
        .foregroundStyle(Theme.ink2)
        .lineLimit(1)
        .truncationMode(.tail)
        .frame(maxWidth: 520, alignment: .leading)

      MicStateView(state: model.micState)

      Text(model.microphonePermissionStatus.voicePillLabel)
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(model.microphonePermissionStatus == .denied ? Theme.statusRed : Theme.faint)
        .lineLimit(1)
    }
    .padding(.leading, 7)
    .padding(.trailing, 16)
    .frame(height: 56)
    .background(Theme.hud, in: Capsule())
    .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 0.5))
    .shadow(color: Color.black.opacity(0.12), radius: 18, x: 0, y: 8)
  }

  private func micButton(diameter: CGFloat) -> some View {
    Button {
      model.toggleVoiceTurn()
    } label: {
      Image(systemName: micGlyph)
        .font(.system(size: diameter * 0.42, weight: .semibold))
        .foregroundStyle(Theme.onAccent)
        .frame(width: diameter, height: diameter)
        .background(micFill, in: Circle())
        .shadow(color: micFill.opacity(model.micState == .listening ? 0.5 : 0), radius: 10)
    }
    .buttonStyle(.plain)
    .disabled(!model.canToggleVoiceTurn)
    .accessibilityLabel(micAccessibilityLabel)
  }

  private var micGlyph: String {
    if model.microphonePermissionStatus == .denied { return "mic.slash.fill" }
    switch model.micState {
    case .listening, .speaking: return "stop.fill"
    default: return "mic.fill"
    }
  }

  private var micFill: Color {
    model.micState == .listening ? Theme.statusRed : Theme.accent
  }

  private var micAccessibilityLabel: String {
    switch model.micState {
    case .listening: return "Stop listening"
    case .speaking: return "Interrupt coach"
    default: return "Start listening"
    }
  }

  private var expandedVoiceHUD: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(alignment: .top, spacing: 11) {
        Text("Coach")
          .font(.system(size: 10, weight: .bold))
          .tracking(0.6)
          .foregroundStyle(Theme.accentText)
          .padding(.horizontal, 8)
          .padding(.vertical, 5)
          .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: Theme.radiusChip, style: .continuous))
          .padding(.top, 3)

        Text(model.latestCoachLine)
          .font(Theme.Fonts.coach)
          .foregroundStyle(Theme.ink)
          .lineSpacing(2)
          .fixedSize(horizontal: false, vertical: true)
          .frame(maxWidth: 470, alignment: .leading)
          .accessibilityLabel("Coach said: \(model.latestCoachLine)")

        Spacer(minLength: 8)

        if model.canUseVoice {
          Button {
            model.repeatLastSpokenLine()
          } label: {
            Image(systemName: "arrow.clockwise")
              .font(.system(size: 13, weight: .semibold))
              .foregroundStyle(Theme.ink2)
              .padding(.top, 4)
          }
          .buttonStyle(.plain)
          .help("Repeat that")
          .accessibilityLabel("Repeat coach line")
        }
      }

      inputRegion
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 18)
    .frame(maxWidth: 620, alignment: .leading)
    .background(Theme.hud, in: RoundedRectangle(cornerRadius: Theme.radiusLarge, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: Theme.radiusLarge, style: .continuous)
        .strokeBorder(Theme.hairline, lineWidth: 0.5)
    }
    .shadow(color: Color.black.opacity(0.14), radius: 22, x: 0, y: 10)
    .padding(.horizontal, 16)
  }

  @ViewBuilder
  private var inputRegion: some View {
    if !model.canUseVoice {
      textEntryRow
    } else if model.microphonePermissionStatus == .denied {
      permissionBanner(
        text: "Microphone access is off. Turn it on to talk, or type instead.",
        actionTitle: "Open System Settings",
        action: openMicSettings
      )
      textEntryRow
    } else if model.microphonePermissionStatus == .notDetermined {
      permissionBanner(
        text: "Enable the microphone to talk through your review.",
        actionTitle: "Enable microphone",
        action: model.promptMicrophonePermission
      )
      textEntryRow
    } else if model.microphonePermissionStatus == .unavailable {
      permissionBanner(text: "Voice is unavailable in this mode — type your reply.", actionTitle: nil, action: {})
      textEntryRow
    } else {
      voiceControlRow
      if showTextEntry {
        textEntryRow
      } else {
        Button {
          showTextEntry = true
          inputFocused = true
        } label: {
          Label("Type instead", systemImage: "keyboard")
            .font(.system(size: 12, weight: .medium))
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.ink2)
      }
    }
  }

  private var voiceControlRow: some View {
    HStack(spacing: 14) {
      micButton(diameter: 56)

      VStack(alignment: .leading, spacing: 7) {
        WaveformBars(mode: waveMode)
        Text(voiceStatusLine)
          .font(.system(size: 12, weight: .medium))
          .foregroundStyle(model.micState == .listening ? Theme.statusRed : Theme.faint)
      }

      Spacer(minLength: 0)
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 12)
    .background(Theme.accentTint, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
  }

  private var textEntryRow: some View {
    HStack(spacing: 11) {
      Image(systemName: "keyboard")
        .font(.system(size: 13))
        .foregroundStyle(Theme.faint)

      TextField("Type your reply", text: $model.draftText)
        .textFieldStyle(.plain)
        .font(.system(size: 14.5))
        .foregroundStyle(Theme.ink)
        .focused($inputFocused)
        .onSubmit(model.submitDraft)
        .disabled(!model.canSubmitDraft)
        .accessibilityLabel("Reply")

      sendButton
    }
    .padding(.horizontal, 13)
    .padding(.vertical, 10)
    .background(Theme.inset, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
        .strokeBorder(Theme.hairline, lineWidth: 0.5)
    }
  }

  private var sendButton: some View {
    Button {
      model.submitDraft()
    } label: {
      Group {
        if model.micState == .thinking {
          ProgressView().controlSize(.small)
        } else {
          Image(systemName: "arrow.up.circle.fill")
            .font(.system(size: 22))
            .foregroundStyle(canSend ? Theme.accent : Theme.faint)
        }
      }
      .frame(width: 24, height: 24)
    }
    .buttonStyle(.plain)
    .disabled(!canSend)
    .accessibilityLabel("Send reply")
  }

  private var canSend: Bool {
    model.canSubmitDraft && !model.draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  private func permissionBanner(text: String, actionTitle: String?, action: @escaping () -> Void) -> some View {
    HStack(spacing: 10) {
      Image(systemName: "mic.slash.fill")
        .font(.system(size: 13))
        .foregroundStyle(Theme.warn)
      Text(text)
        .font(.system(size: 12.5))
        .foregroundStyle(Theme.ink2)
        .fixedSize(horizontal: false, vertical: true)
      Spacer(minLength: 8)
      if let actionTitle {
        Button(actionTitle, action: action)
          .buttonStyle(.bordered)
          .controlSize(.small)
      }
    }
    .padding(.horizontal, 13)
    .padding(.vertical, 10)
    .background(Theme.warnTint, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
        .strokeBorder(Theme.warn.opacity(0.3), lineWidth: 0.5)
    }
  }

  private func openMicSettings() {
    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
      NSWorkspace.shared.open(url)
    }
  }

  private var waveMode: WaveformBars.Mode {
    switch model.micState {
    case .listening: .listening
    case .transcribing, .thinking, .speaking: .processing
    case .idle: .idle
    }
  }

  private var coachCaption: String {
    "Coach: \(model.latestCoachLine)"
  }

  private var voiceStatusLine: String {
    switch model.micState {
    case .listening: "Listening…"
    case .transcribing: "Transcribing your reply…"
    case .thinking: "Thinking through your reply…"
    case .speaking: "Coach is speaking — tap to interrupt"
    case .idle: model.microphonePermissionStatus.voicePillLabel
    }
  }

  private var shouldShowReplyHUD: Bool {
    !model.canUseVoice || model.micState.isExpandedVoiceHUD
  }
}

private struct WaveformBars: View {
  enum Mode { case idle, listening, processing }
  let mode: Mode
  private let heights: [CGFloat] = [10, 18, 24, 13, 28, 20, 12, 30, 16, 25, 14, 22, 31, 17, 27, 11, 19, 29, 15, 24, 12, 21]

  var body: some View {
    let animating = mode != .idle
    let tint: Color = mode == .listening ? Theme.statusRed : Theme.accent
    let minScale: CGFloat = mode == .listening ? 0.42 : 0.62
    let basePeriod: Double = mode == .listening ? 0.6 : 1.0

    HStack(alignment: .center, spacing: 3) {
      ForEach(Array(heights.enumerated()), id: \.offset) { index, height in
        RoundedRectangle(cornerRadius: 2, style: .continuous)
          .fill(tint.opacity(mode == .processing ? 0.7 : 1))
          .frame(width: 3, height: height)
          .scaleEffect(y: animating && pulse ? minScale : 1, anchor: .center)
          .animation(
            animating
              ? .easeInOut(duration: basePeriod + Double(index % 5) * 0.08)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 0.025)
              : .easeOut(duration: 0.15),
            value: pulse
          )
      }
    }
    .frame(height: 30)
    .onAppear { pulse = animating }
    .onChange(of: mode) { _, newMode in
      pulse = (newMode != .idle)
    }
  }

  @State private var pulse = false
}

#Preview {
  ReviewCanvasView(model: .preview())
    .frame(width: 1180, height: 760)
}

enum AppearanceMode: String {
  case system
  case light
  case dark

  var colorScheme: ColorScheme? {
    switch self {
    case .system: nil
    case .light: .light
    case .dark: .dark
    }
  }

  var symbol: String {
    switch self {
    case .system: "circle.lefthalf.filled"
    case .light: "sun.max"
    case .dark: "moon"
    }
  }

  var label: String {
    switch self {
    case .system: "System"
    case .light: "Light"
    case .dark: "Dark"
    }
  }

  var next: AppearanceMode {
    switch self {
    case .system: .light
    case .light: .dark
    case .dark: .system
    }
  }
}

private extension MicState {
  var isExpandedVoiceHUD: Bool {
    switch self {
    case .idle:
      false
    case .listening, .transcribing, .thinking, .speaking:
      true
    }
  }
}

private extension MicrophonePermissionStatus {
  var voicePillLabel: String {
    switch self {
    case .authorized:
      "Mic ready"
    case .notDetermined:
      "Mic permission needed"
    case .denied:
      "Mic denied"
    case .unavailable:
      "Voice unavailable"
    }
  }
}
