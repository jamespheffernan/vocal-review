import SwiftUI
import VocalReviewCore

struct TranscriptRibbonView: View {
  let turns: [TranscriptTurn]
  let micState: MicState
  var preferredHeight: CGFloat? = nil

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        SectionLabel("Conversation")
        Spacer()
        Text(micState.label)
          .font(.system(size: 11, weight: .medium))
          .foregroundStyle(.tertiary)
      }

      ScrollViewReader { proxy in
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 14) {
            if turns.isEmpty {
              Text(micState == .thinking ? "Starting review…" : "Ready.")
                .font(.system(size: 13))
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 14)
            }
            ForEach(turns) { turn in
              TranscriptTurnBlock(turn: turn)
                .id(turn.id)
            }
          }
          .padding(.trailing, 4)
        }
        .onChange(of: turns.count) { _, _ in
          guard let lastID = turns.last?.id else { return }
          withAnimation(.easeOut(duration: 0.18)) {
            proxy.scrollTo(lastID, anchor: .bottom)
          }
        }
        .onAppear {
          guard let lastID = turns.last?.id else { return }
          proxy.scrollTo(lastID, anchor: .bottom)
        }
      }
    }
    .padding(18)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .frame(height: preferredHeight)
  }
}

private struct TranscriptTurnBlock: View {
  let turn: TranscriptTurn

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      TranscriptMessage(
        speaker: "Coach",
        text: turn.assistantReply,
        color: Theme.accent
      )
      if !turn.userUtterance.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        TranscriptMessage(
          speaker: "You",
          text: turn.userUtterance,
          color: .secondary
        )
      }
    }
  }
}

private struct TranscriptMessage: View {
  let speaker: String
  let text: String
  let color: Color

  var body: some View {
    VStack(alignment: .leading, spacing: 3) {
      Text(speaker.uppercased())
        .font(.system(size: 10, weight: .semibold))
        .tracking(0.5)
        .foregroundStyle(color)
      Text(text)
        .font(.system(size: 13))
        .foregroundStyle(speaker == "Coach" ? .primary : .secondary)
        .textSelection(.enabled)
        .fixedSize(horizontal: false, vertical: true)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
