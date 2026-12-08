import Foundation

/// A single chat message. `isIncoming` drives the bubble's side and tint.
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isIncoming: Bool
}
