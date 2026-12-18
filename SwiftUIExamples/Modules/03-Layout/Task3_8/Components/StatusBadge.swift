import SwiftUI

extension Task3_8 {
    /// Pass / fail chip for the lab: a green check for an example that renders
    /// correctly, an orange warning for one that breaks.
    struct StatusBadge: View {
        enum Status {
            case correct
            case broken
        }

        let status: Status

        var body: some View {
            Label(title, systemImage: symbol)
                .font(.caption2.weight(.bold))
                .foregroundStyle(tint)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(tint.opacity(0.18), in: Capsule())
                .overlay(
                    Capsule().strokeBorder(tint.opacity(0.35), lineWidth: 0.5)
                )
                .fixedSize()
        }

        private var title: String {
            switch status {
            case .correct: "Correct"
            case .broken: "Broken"
            }
        }

        private var symbol: String {
            switch status {
            case .correct: "checkmark.circle.fill"
            case .broken: "exclamationmark.triangle.fill"
            }
        }

        private var tint: Color {
            switch status {
            case .correct: .green
            case .broken: .orange
            }
        }
    }
}
