import SwiftUI

struct PresenceAvatar: View {
    let user: User
    let isOnline: Bool

    var body: some View {
        Text(initials)
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .frame(width: 36, height: 36)
            .background(color.gradient, in: Circle())
            .overlay(alignment: .bottomTrailing) {
                Circle()
                    .fill(isOnline ? Color.green : Color(.systemGray))
                    .frame(width: 11, height: 11)
                    .overlay {
                        Circle()
                            .stroke(Color(.systemBackground), lineWidth: 2)
                    }
                    .offset(x: 1, y: 1)
            }
            .accessibilityElement()
            .accessibilityLabel("\(user.name), \(isOnline ? "online" : "offline")")
    }
}

private extension PresenceAvatar {
    static let palette: [Color] = [
        .blue, .indigo, .purple, .pink, .orange, .teal
    ]

    var initials: String {
        user.name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
            .uppercased()
    }

    /// Stable across launches, unlike `hashValue`.
    var color: Color {
        let seed = user.name.unicodeScalars.reduce(0) {
            $0 &+ Int($1.value)
        }

        return Self.palette[seed % Self.palette.count]
    }
}
