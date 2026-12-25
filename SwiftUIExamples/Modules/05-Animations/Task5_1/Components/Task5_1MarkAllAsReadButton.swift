import SwiftUI

extension Task5_1 {
    struct MarkAllAsReadButton: View {
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                Label(
                    "Mark all as read",
                    systemImage: "checkmark.circle.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .background(.regularMaterial, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(Color.primary.opacity(0.08))
                }
                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}
