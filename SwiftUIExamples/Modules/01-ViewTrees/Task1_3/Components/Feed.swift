import Foundation
import Observation

@Observable @MainActor
final class Feed {
    let presence: PresenceRegistry

    var pinnedMessage: Message? = nil
    var messages: [Message] = []
    var users: [User] = []

    init(
        statusService: any UserOnlineStatusService = MockUserOnlineStatusService()
    ) {
        self.presence = PresenceRegistry(service: statusService)
    }

    var todayMessages: [Message] {
        messages.filter { Calendar.current.isDateInToday($0.createdAt) }
    }

    var yesterdayMessages: [Message] {
        messages.filter { Calendar.current.isDateInYesterday($0.createdAt) }
    }

    func togglePin(_ message: Message) {
        pinnedMessage = pinnedMessage?.id == message.id ? nil : message
    }

    func populate() async throws {
        let mockData = try await MessagesFeedMockData.loadFromBundle()

        let names = Array(mockData.names.shuffled().prefix(3))
        let texts = mockData.messages

        let now = Date()
        let yesterday = Calendar.current.date(
            byAdding: .day,
            value: -1,
            to: now
        ) ?? now.addingTimeInterval(-86400)

        let sortedDates = (0..<texts.count).map { _ in
            let randomTime = TimeInterval.random(
                in: yesterday.timeIntervalSince1970...now.timeIntervalSince1970
            )
            return Date(timeIntervalSince1970: randomTime)
        }.sorted()

        users = names.map { User(name: $0) }

        for user in users {
            presence.setInitialStatus(.random(), for: user)
        }

        messages = zip(
            texts.shuffled(),
            sortedDates
        )
        .enumerated()
        .map { index, pair in
            // Round-robin instead of random so every user predictably has
            // messages in both sections.
            Message(
                text: pair.0,
                createdAt: pair.1,
                user: users[index % users.count]
            )
        }
    }
}
