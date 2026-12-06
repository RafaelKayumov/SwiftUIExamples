import SwiftUI

struct FeedView: View {
    @State private var feed = Feed()

    var body: some View {
        // `Section` is transparent for laziness: its rows stay direct
        // children of the lazy stack. Wrapping a `ForEach` in a plain
        // `VStack` instead would create every row at once.
        //
        // The outer section exists only to pin the header that contains the
        // debug strip and the pinned message. It stays at the top of the
        // enclosing scroll view while the feed scrolls under it.
        LazyVStack(
            alignment: .leading,
            spacing: 12,
            pinnedViews: [.sectionHeaders]
        ) {
            Section {
                if !feed.yesterdayMessages.isEmpty {
                    Section {
                        rows(feed.yesterdayMessages)
                    } header: {
                        sectionHeader("Yesterday")
                    }
                }

                if !feed.todayMessages.isEmpty {
                    Section {
                        rows(feed.todayMessages)
                    } header: {
                        sectionHeader("Today")
                    }
                }
            } header: {
                VStack(alignment: .leading, spacing: 8) {
                    PollingDebugView(
                        users: feed.users,
                        presence: feed.presence
                    )

                    if let pinnedMessage = feed.pinnedMessage {
                        PinnedMessageView(
                            message: pinnedMessage,
                            presence: feed.presence,
                            onUnpin: {
                                feed.togglePin(pinnedMessage)
                            }
                        )
                    }
                }
            }
        }
        .task {
            do {
                try await feed.populate()
            } catch {
                print("Failed to populate feed: \(error)")
            }
        }
    }
}

private extension FeedView {
    func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
    }

    @ViewBuilder
    func rows(_ messages: [Message]) -> some View {
        ForEach(messages) { message in
            MessageView(
                message: message,
                presence: feed.presence,
                isPinned: feed.pinnedMessage?.id == message.id,
                onTogglePin: {
                    feed.togglePin(message)
                }
            )
            // The row's task is a visibility signal, not a poll.
            // It lives exactly as long as the row is in the render
            // tree and is cancelled by SwiftUI when the row leaves.
            .task {
                await feed.presence.track(
                    message.user,
                    slot: .row(message.id)
                )
            }
        }
    }
}
