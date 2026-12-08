import SwiftUI

/// The anti-pattern: the parent reads a derived property (`messages.count`)
/// directly in its own `body`, so this whole view re-renders on every new
/// message — even though only the list needed to change.
///
/// The orange banner explains the trap; the count below is the read that
/// triggers it. Tap "New message" and watch the whole card blink
/// (`changePulse`) and the console (`_printChanges()`). The read belongs in the
/// leaf (`MessageList`), not here.
struct BrokenChatThreadView: View {
    @State private var model = ChatModel()

    var body: some View {
        let _ = Self._printChanges()

        VStack(spacing: 0) {
            explanationBanner

            // ← the granularity collapse: `messages.count` is read here, in the
            // parent body — not inside any child view.
            Text("\(model.messages.count) messages")
                .font(.callout.weight(.semibold).monospacedDigit())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.bottom, 10)

            StatusBar(model: model)

            Divider()

            MessageList(model: model)

            Divider()

            ChatControls(model: model)
                .padding(.vertical, 12)
        }
        .changePulse("ChatThreadView")
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Reading messages.count in the parent body makes this whole view re-render on every new message. The read belongs in the leaf.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}
