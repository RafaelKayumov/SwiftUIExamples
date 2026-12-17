import SwiftUI

struct Conversation: Identifiable {
    let id = UUID()
    let name: String
    let preview: String
    let timestamp: Date
    let unreadCount: Int

    static let sample: [Conversation] = [
        .make(
            "Alice Chen",
            "See you at 5 — I'll bring the drinks!",
            minutesAgo: 2,
            unread: 128
        ),
        .make(
            "Bob Martinez",
            "Can we reschedule tomorrow's call?",
            minutesAgo: 9,
            unread: 2
        ),
        .make(
            "Carol Wu",
            "Sent the invoice — thanks!",
            minutesAgo: 30
        ),
        .make(
            "David Okafor",
            "The design review went great, notes attached.",
            minutesAgo: 60,
            unread: 12
        ),
        .make(
            "Emma Lindqvist",
            "Lunch at the usual place?",
            minutesAgo: 90
        ),
        .make(
            "Frank Moreau",
            "Merged the PR — ready for your pass.",
            minutesAgo: 120,
            unread: 1
        ),
        .make(
            "Grace Kim",
            "Thanks for the quick turnaround!",
            minutesAgo: 150
        ),
        .make(
            "Henry Silva",
            "Flight lands at 7, see you at arrivals.",
            minutesAgo: 240,
            unread: 7
        ),
        .make(
            "Iris Tanaka",
            "Uploaded the photos from the trip.",
            minutesAgo: 360
        ),
        .make(
            "Jack Bennett",
            "Let's grab coffee next week.",
            minutesAgo: 480
        )
    ]

    private static func make(
        _ name: String,
        _ preview: String,
        minutesAgo: Double,
        unread: Int = 0
    ) -> Conversation {
        Conversation(
            name: name,
            preview: preview,
            timestamp: Date().addingTimeInterval(-minutesAgo * 60),
            unreadCount: unread
        )
    }
}
