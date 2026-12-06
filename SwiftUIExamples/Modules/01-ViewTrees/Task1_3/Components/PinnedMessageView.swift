import SwiftUI

/// Compact representation of the pinned message that lives in the pinned
/// section header. It is a separate node, so it takes its own presence slot:
/// the pinned copy and the copy in the feed both count as visible nodes, while
/// the registry still runs one poll for their common author.
struct PinnedMessageView: View {
    let message: Message
    let presence: PresenceRegistry
    let onUnpin: () -> Void

    var body: some View {
        let status = presence.snapshot(for: message.user)

        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "pin.fill")
                .font(.caption)
                .foregroundStyle(.orange)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("Pinned")

                    Text("·")

                    Text(message.user.name)

                    Circle()
                        .fill(status.isOnline ? Color.green : Color(.systemGray))
                        .frame(width: 6, height: 6)

                    Text(status.isOnline ? "online" : "offline")
                        .foregroundStyle(.secondary)
                }
                .font(.caption2.weight(.semibold))

                Text(message.text)
                    .font(.footnote)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Button(action: onUnpin) {
                Image(systemName: "xmark.circle.fill")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Unpin message")
        }
        .padding(10)
        .glassPanel(cornerRadius: 10)
        .task {
            await presence.track(
                message.user,
                slot: .pinned(message.id)
            )
        }
    }
}
