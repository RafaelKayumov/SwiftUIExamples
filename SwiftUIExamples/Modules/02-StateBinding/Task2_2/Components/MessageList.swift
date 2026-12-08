import SwiftUI

/// The message list. `messages` is read inside the `ScrollView`'s `@ViewBuilder`
/// closure, so `@Observable` registers the dependency on the `ScrollView` — not
/// on this `MessageList` body. The ScrollView re-renders when a message is added
/// and stays silent when typing toggles or the unread count changes.
struct MessageList: View {
    let model: ChatModel

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                let _ = Self._printChanges()

                VStack(spacing: 8) {
                    ForEach(model.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                }
                .padding(12)
            }
            .onChange(of: model.messages.count) { _, _ in
                guard let last = model.messages.last else { return }
                withAnimation(.easeOut(duration: 0.25)) {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
            .changePulse("Messages List")
        }
        .frame(height: 300)
        .frame(maxWidth: .infinity)
    }
}

/// One chat bubble: incoming on the left (gray), outgoing on the right (tint).
private struct MessageBubble: View {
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
