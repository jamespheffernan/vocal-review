import SwiftUI

enum MicState: String, Equatable {
  case idle
  case listening
  case transcribing
  case thinking
  case speaking

  var label: String {
    switch self {
    case .idle: "Idle"
    case .listening: "Listening"
    case .transcribing: "Transcribing"
    case .thinking: "Thinking"
    case .speaking: "Speaking"
    }
  }

  var symbol: String {
    switch self {
    case .idle: "mic.slash"
    case .listening: "mic.fill"
    case .transcribing: "waveform.badge.magnifyingglass"
    case .thinking: "ellipsis"
    case .speaking: "waveform"
    }
  }

  var tint: Color {
    switch self {
    case .idle: Theme.faint
    case .listening: Theme.statusRed
    case .transcribing, .thinking, .speaking: Theme.accent
    }
  }

  var isActive: Bool { self != .idle }
}

struct MicStateView: View {
  let state: MicState

  var body: some View {
    HStack(spacing: 7) {
      Circle()
        .fill(state.tint)
        .frame(width: 7, height: 7)
        .opacity(state == .listening ? pulse : 1)
        .shadow(color: state.isActive ? state.tint.opacity(0.6) : .clear, radius: 3)
      Image(systemName: state.symbol)
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(state.tint)
      Text(state.label)
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(state.isActive ? Theme.ink : Theme.faint)
    }
    .padding(.horizontal, 11)
    .padding(.vertical, 6)
    .background(
      (state == .listening ? Theme.statusRed.opacity(0.10) : Theme.inset),
      in: Capsule()
    )
    .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 0.5))
    .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulseToggle)
    .onAppear { pulseToggle = true }
    .accessibilityLabel("Microphone state: \(state.label)")
  }

  @State private var pulseToggle = false
  private var pulse: Double { pulseToggle ? 0.4 : 1.0 }
}
