import SwiftUI

/// On-screen proof that polling follows visibility: one row per user with the
/// number of visible nodes, the poll loop state, a countdown to the next fetch,
/// and a short "Polled!" flash when a fetch lands.
struct PollingDebugView: View {
    let users: [User]
    let presence: PresenceRegistry

    @State private var isPinned = false

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("Presence polling")

                Spacer()

                Text("active loops: \(activeLoops)")
            }
            .font(.caption.weight(.semibold))

            ForEach(users) { user in
                let status = presence.snapshot(for: user)

                HStack(spacing: 8) {
                    Text(user.name)
                        .lineLimit(1)
                        .frame(width: 60, alignment: .leading)

                    Text("rows \(status.subscriberCount)")

                    Text("fetches \(status.fetchCount)")
                        .contentTransition(.numericText())
                        .animation(.snappy, value: status.fetchCount)

                    Spacer(minLength: 4)

                    ZStack(alignment: .trailing) {
                        if status.isPolling {
                            PollCountdown(
                                nextPollAt: status.nextPollAt,
                                interval: status.pollInterval
                            )
                        } else {
                            Text("stopped")
                        }

                        PolledFlash(fetchCount: status.fetchCount)
                    }
                }
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .glassPanel(cornerRadius: 10)
        // While pinned, keep a gap from the navigation bar edge; at rest the
        // header keeps its normal place in the feed.
        .padding(.top, isPinned ? 6 : 0)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.frame(in: .scrollView).minY
        } action: { minY in
            // Pinned headers sit ~6 pt below the scroll view's top edge in
            // this layout, so a small threshold separates pinned from the
            // header's normal position in the feed.
            withAnimation { isPinned = minY < 10 }
        }
    }
}

private extension PollingDebugView {
    var activeLoops: Int {
        users.filter { presence.snapshot(for: $0).isPolling }.count
    }
}
