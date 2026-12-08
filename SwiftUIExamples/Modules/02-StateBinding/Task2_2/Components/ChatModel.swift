import Observation

/// One observable chat model shared by the status bar, the message list, and
/// the debug controls. Because it is `@Observable`, a view re-renders only when
/// a property it actually read in `body` changes.
///
/// Each control mutates the properties a real chat would:
///   - "New message" → `messages` + `unreadCount` (MessageList + StatusBar)
///   - "Typing"      → `isTyping`                  (StatusBar only)
///   - "Mark read"   → `unreadCount`               (StatusBar only)
@Observable
final class ChatModel {
    var messages: [ChatMessage] = [
        ChatMessage(text: "Hey! Is the listing still available?", isIncoming: true),
        ChatMessage(text: "It is — ships tomorrow.", isIncoming: false),
        ChatMessage(text: "Great, I'll take it.", isIncoming: true),
    ]
    var unreadCount = 2
    var isTyping = false

    func receive(_ text: String) {
        messages.append(ChatMessage(text: text, isIncoming: true))
        unreadCount += 1
    }

    func markRead() {
        unreadCount = 0
    }

    func toggleTyping() {
        isTyping.toggle()
    }
}
