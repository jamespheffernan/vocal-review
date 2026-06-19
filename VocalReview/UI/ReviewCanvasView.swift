import SwiftUI
import VocalReviewCore
import VocalReviewIntegrations

struct ReviewCanvasView: View {
  @Bindable var model: ReviewCanvasModel
  @Environment(\.openSettings) private var openSettings
  @FocusState private var inputFocused: Bool
  @AppStorage("vr.appearance") private var appearance: AppearanceMode = .system

  var body: some View {
    VStack(spacing: 0) {
      toolbar
      ZStack(alignment: .bottom) {
        HStack(spacing: 0) {
          FocusPaneView(snapshot: model.snapshot, onRetract: model.retract)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

          Rectangle()
            .fill(Theme.hairline)
            .frame(width: 0.5)

          StagedRailView(
            operations: model.snapshot.stagedOperations,
            onRetract: model.retract,
            onUndoAll: model.undoAllEdits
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
      inputFocused = true
      await model.startSessionIfNeeded()
      inputFocused = true
    }
    .onChange(of: model.micState) { _, state in
      if state == .idle || state == .listening {
        inputFocused = true
      }
    }
  }

  // MARK: Toolbar

  private var toolbar: some View {
    HStack(spacing: 12) {
      HStack(alignment: .firstTextBaseline, spacing: 9) {
        Text("Vocal Review")
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(Theme.ink)
        Text(toolbarProgressLabel)
          .font(.system(size: 12))
          .foregroundStyle(Theme.ink2)
          .lineLimit(1)
      }

      progressBar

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

      Button("Finish review", action: model.commitStage)
        .buttonStyle(.borderedProminent)
        .controlSize(.small)
        .disabled(!model.canFinishReview)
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
          .fill(index < filledProgressSegments ? Theme.accent : Theme.hairline)
          .frame(width: 16, height: 3)
      }
    }
    .accessibilityLabel("Review progress")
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
      if let error = model.errorMessage {
        Text(error)
          .font(.system(size: 12))
          .foregroundStyle(Theme.statusRed)
          .lineLimit(2)
          .padding(.horizontal, 14)
          .padding(.vertical, 8)
          .background(Theme.hud, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
          .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
              .strokeBorder(Theme.hairline, lineWidth: 0.5)
          }
      }

      if model.micState.isExpandedVoiceHUD {
        expandedVoiceHUD
      } else {
        voicePill
      }
    }
    .frame(maxWidth: .infinity, alignment: .center)
  }

  private var voicePill: some View {
    HStack(spacing: 12) {
      Button {
        model.toggleVoiceTurn()
      } label: {
        Image(systemName: model.microphonePermissionStatus == .denied ? "mic.slash.fill" : "mic.fill")
          .font(.system(size: 14, weight: .semibold))
          .foregroundStyle(Theme.onAccent)
          .frame(width: 37, height: 37)
          .background(Theme.accent, in: Circle())
      }
      .buttonStyle(.plain)
      .disabled(!model.canToggleVoiceTurn)
      .accessibilityLabel(model.micState == .listening ? "Stop listening" : "Start listening")

      Text(coachCaption)
        .font(.system(size: 13))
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
    .padding(.leading, 6)
    .padding(.trailing, 16)
    .frame(height: 48)
    .background(Theme.hud, in: Capsule())
    .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 0.5))
    .shadow(color: Color.black.opacity(0.16), radius: 28, x: 0, y: 16)
  }

  private var expandedVoiceHUD: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .top, spacing: 11) {
        Text("Coach")
          .font(.system(size: 10, weight: .bold))
          .foregroundStyle(Theme.accentText)
          .padding(.horizontal, 8)
          .padding(.vertical, 5)
          .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
          .padding(.top, 2)

        Text(model.latestCoachLine)
          .font(.system(size: 18, weight: .medium, design: .rounded))
          .foregroundStyle(Theme.ink)
          .lineSpacing(2)
          .fixedSize(horizontal: false, vertical: true)
      }

      HStack(spacing: 13) {
        WaveformBars(
          tint: model.micState == .listening ? Theme.statusRed : Theme.accent,
          isAnimating: model.micState == .listening
        )

        TextField("Reply", text: $model.draftText)
          .textFieldStyle(.plain)
          .font(.system(size: 14.5))
          .foregroundStyle(Theme.ink2)
          .focused($inputFocused)
          .onSubmit(model.submitDraft)
          .disabled(!model.canSubmitDraft)

        HStack(spacing: 7) {
          Circle()
            .fill(model.micState == .listening ? Theme.statusRed : Theme.accent)
            .frame(width: 8, height: 8)
            .shadow(color: (model.micState == .listening ? Theme.statusRed : Theme.accent).opacity(0.7), radius: 5)
          Text(model.micState.label)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(model.micState == .listening ? Theme.statusRed : Theme.accentText)
        }
      }
      .padding(.horizontal, 13)
      .padding(.vertical, 10)
      .background(Theme.accentTint, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

      HStack(spacing: 9) {
        Button {
          model.toggleVoiceTurn()
        } label: {
          Image(systemName: model.micState == .listening ? "stop.fill" : "mic.fill")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Theme.accentText)
            .frame(width: 24, height: 24)
            .background(Theme.accentSoft, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!model.canToggleVoiceTurn)
        .accessibilityLabel(model.micState == .listening ? "Stop listening" : "Start listening")

        Text(voiceStatusLine)
          .font(.system(size: 12))
          .foregroundStyle(Theme.faint)

        Spacer()

        Button {
          model.submitDraft()
        } label: {
          Image(systemName: "arrow.up.circle.fill")
            .font(.system(size: 20))
            .foregroundStyle(Theme.accentText)
        }
        .buttonStyle(.plain)
        .disabled(!model.canSubmitDraft || model.draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        .accessibilityLabel("Send reply")
      }
    }
    .padding(.horizontal, 20)
    .padding(.vertical, 16)
    .frame(maxWidth: 640, alignment: .leading)
    .background(Theme.hud, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .strokeBorder(Theme.hairline, lineWidth: 0.5)
    }
    .shadow(color: Color.black.opacity(0.20), radius: 34, x: 0, y: 18)
    .padding(.horizontal, 16)
  }

  private var coachCaption: String {
    "Coach: \(model.latestCoachLine)"
  }

  private var voiceStatusLine: String {
    switch model.micState {
    case .listening:
      "Listening to your reply."
    case .transcribing:
      "Transcribing your reply."
    case .thinking:
      model.microphonePermissionStatus.voicePillLabel
    case .speaking:
      model.microphonePermissionStatus.voicePillLabel
    case .idle:
      model.microphonePermissionStatus.voicePillLabel
    }
  }
}

private struct WaveformBars: View {
  let tint: Color
  let isAnimating: Bool
  private let heights: [CGFloat] = [10, 18, 24, 13, 28, 20, 12, 30, 16, 25, 14, 22, 31, 17, 27, 11, 19, 29, 15, 24, 12, 21]

  var body: some View {
    HStack(alignment: .center, spacing: 3) {
      ForEach(Array(heights.enumerated()), id: \.offset) { index, height in
        RoundedRectangle(cornerRadius: 2, style: .continuous)
          .fill(tint)
          .frame(width: 3, height: height)
          .scaleEffect(y: isAnimating && pulse ? 0.42 : 1, anchor: .center)
          .animation(
            isAnimating
              ? .easeInOut(duration: 0.7 + Double(index % 5) * 0.08)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 0.025)
              : .easeOut(duration: 0.15),
            value: pulse
          )
      }
    }
    .frame(height: 32)
    .onAppear { pulse = isAnimating }
    .onChange(of: isAnimating) { _, isAnimating in
      pulse = isAnimating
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
