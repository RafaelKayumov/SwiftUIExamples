import Foundation

/// A single chat message, shared by the chat demos. `isIncoming` drives
/// `MessageBubble`'s side and tint.
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isIncoming: Bool
}
