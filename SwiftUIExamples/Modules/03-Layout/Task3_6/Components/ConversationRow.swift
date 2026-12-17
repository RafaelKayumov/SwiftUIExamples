import SwiftUI

struct ConversationRow: View {
    let name: String
    let preview: String
    let unreadCount: Int
    let timestamp: Date

    var body: some View {
        HStack(spacing: 16) {
            avatar
                .unreadBadge(unreadCount)

            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(name)
                        .font(.headline)
                        .lineLimit(1)

                    Spacer(minLength: 0)

                    Text(timestamp, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                Text(preview)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
    }

    private var avatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [tint.opacity(0.7), tint],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 40, height: 40)
            .overlay {
                Text(initials)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }
    }

    private var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
    }

    private var tint: Color {
        let palette: [Color] = [.blue, .indigo, .purple, .pink, .teal, .mint]
        let seed = name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return palette[seed % palette.count]
    }
}
