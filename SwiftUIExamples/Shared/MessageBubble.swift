import SwiftUI

/// One chat bubble, shared by the chat demos: incoming on the left (gray),
/// outgoing on the right (tint).
struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if !message.isIncoming { Spacer(minLength: 48) }

            Text(message.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    message.isIncoming
                        ? Color(.secondarySystemBackground)
                        : Color.accentColor,
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
                .foregroundStyle(message.isIncoming ? Color.primary : Color.white)

            if message.isIncoming { Spacer(minLength: 48) }
        }
    }
}
