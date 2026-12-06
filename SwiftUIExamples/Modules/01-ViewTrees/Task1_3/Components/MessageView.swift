import SwiftUI

struct MessageView: View {
    let message: Message
    let presence: PresenceRegistry
    let isPinned: Bool
    let onTogglePin: () -> Void

    var body: some View {
        let status = presence.snapshot(for: message.user)

        HStack(alignment: .top, spacing: 10) {
            PresenceAvatar(user: message.user, isOnline: status.isOnline)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(message.user.name)
                        .font(.subheadline.weight(.semibold))

                    Text(status.isOnline ? "online" : "offline")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(status.isOnline ? Color.green : .secondary)

                    Spacer(minLength: 8)

                    Text(message.createdAt, format: .dateTime.hour().minute())
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()

                    Button(action: onTogglePin) {
                        Image(systemName: isPinned ? "pin.fill" : "pin")
                            .font(.caption2)
                            .foregroundStyle(isPinned ? Color.orange : .secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isPinned ? "Unpin message" : "Pin message")
                }

                Text(message.text)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
    }
}
