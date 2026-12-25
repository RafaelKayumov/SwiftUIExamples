import Observation

extension Task5_1 {
    /// Task 5.1 chat model: seeded messages, unread flag, coarse scroll state,
    /// and the two button appearance variants.
    @Observable
    final class ChatState {
        enum Appearance: String, CaseIterable {
            case animation = "Animation"
            case transition = "Transition"

            var explanation: String {
                switch self {
                case .animation:
                    return "Animation only — the button stays mounted; "
                        + "opacity, scale, and offset animate with a bouncy "
                        + "spring as visibility flips."
                case .transition:
                    return "Transition — the button is inserted and removed, "
                        + "sliding in from the trailing edge with a fade on "
                        + "a snappy curve."
                }
            }
        }

        var messages: [ChatMessage] = ChatThreadView.seedMessages
        var hasNewMessages = false
        var isScrolledUp = false
        var appearance: Appearance = .transition

        private static let sampleTexts = [
            "Hey! 👋",
            "Sounds good.",
            "On my way.",
            "Thanks!",
            "See you soon.",
            "Perfect 👍",
            "One moment…",
        ]

        func addRandomMessage() {
            messages.append(
                ChatMessage(
                    text: Self.sampleTexts.randomElement() ?? "New message",
                    isIncoming: Bool.random()
                )
            )
            hasNewMessages = true
        }

        func markAllAsRead() {
            hasNewMessages = false
        }
    }
}
