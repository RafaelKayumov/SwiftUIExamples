import SwiftUI

/// Reads only `isTyping` and `unreadCount`, so it re-renders only when one of
/// those changes — never when a new message arrives.
struct StatusBar: View {
    let model: ChatModel

    var body: some View {
        let _ = Self._printChanges()

        HStack(spacing: 8) {
            Circle()
                .fill(model.isTyping ? Color.orange : Color.green)
                .frame(width: 8, height: 8)

            Text(model.isTyping ? "typing…" : "online")

            Spacer()

            if model.unreadCount > 0 {
                Text("\(model.unreadCount) unread")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor, in: Capsule())
            } else {
                Text("No unread")
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .changePulse("StatusBar")
    }
}
