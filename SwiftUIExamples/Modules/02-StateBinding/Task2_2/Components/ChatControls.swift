import SwiftUI

/// Debug controls that mutate the model. "New message" appends a message and
/// bumps `unreadCount`; "Typing" toggles `isTyping`; "Mark read" resets
/// `unreadCount` — each re-renders only the views that read those properties.
struct ChatControls: View {
    let model: ChatModel

    var body: some View {
        VStack(spacing: 8) {
            Text("DEBUG CONTROLS")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Button("New message") {
                    model.receive("Message #\(model.messages.count + 1)")
                }
                Button("Typing") {
                    model.toggleTyping()
                }
                Button("Mark read") {
                    model.markRead()
                }
            }
            .buttonStyle(.bordered)
        }
    }
}
