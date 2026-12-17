import SwiftUI

struct ConversationShowcase: View {
    @State private var showsBadges = true
    @State private var showsRowFrames = false

    private let conversations = Conversation.sample

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            VStack(spacing: 0) {
                ForEach(
                    Array(conversations.enumerated()),
                    id: \.element.id
                ) { index, conversation in
                    ConversationRow(
                        name: conversation.name,
                        preview: conversation.preview,
                        unreadCount: showsBadges
                            ? conversation.unreadCount
                            : 0,
                        timestamp: conversation.timestamp
                    )
                    .frameGuide(
                        showsRowFrames ? .orange : .clear,
                        cornerRadius: 10,
                        dash: [4, 3]
                    )

                    if index < conversations.count - 1 {
                        Divider()
                            .padding(.leading, 56)
                    }
                }
            }
            .padding(.horizontal, 14)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Inbox")
                    .font(.headline)
                Text(
                    "Badges sit in an overlay, centred on each avatar's "
                        + "corner — half outside, like Alice's 99+. "
                        + "Toggle them — nothing moves."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 8) {
                Button {
                    withAnimation(.snappy(duration: 0.25)) {
                        showsBadges.toggle()
                    }
                } label: {
                    Label(
                        "Badge",
                        systemImage: showsBadges
                            ? "bell.badge.fill"
                            : "bell.slash"
                    )
                    .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
                .tint(.orange)

                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        showsRowFrames.toggle()
                    }
                } label: {
                    Label(
                        "Frames",
                        systemImage: showsRowFrames
                            ? "rectangle.dashed"
                            : "rectangle"
                    )
                    .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.small)
                .tint(showsRowFrames ? .orange : .secondary)
            }
        }
    }
}
