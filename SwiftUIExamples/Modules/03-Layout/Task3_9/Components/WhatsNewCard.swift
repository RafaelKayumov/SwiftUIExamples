import SwiftUI

/// Part B — the "What's new" card with baseline-aligned feature rows.
/// `showsGuides` outlines the symbols and titles so the first-line alignment
/// is visible.
struct WhatsNewCard: View {
    let showsGuides: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
                Text("What's new")
                    .font(.headline)
                Spacer()
                Text("v2.4")
                    .font(.caption2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.primary.opacity(0.06), in: Capsule())
            }

            VStack(alignment: .leading, spacing: 14) {
                FeatureRow(
                    symbol: "bolt.fill",
                    tint: .orange,
                    title: "Faster sync",
                    description: "Changes arrive in seconds, even on a slow "
                        + "connection.",
                    showsGuides: showsGuides
                )
                FeatureRow(
                    symbol: "map.fill",
                    tint: .teal,
                    title: "Offline maps",
                    description: "Download a region and navigate without a "
                        + "signal.",
                    showsGuides: showsGuides
                )
                FeatureRow(
                    symbol: "bell.badge.fill",
                    tint: .pink,
                    title: "Delivery alerts",
                    description: "Get a ping when the courier is a few stops "
                        + "away.",
                    showsGuides: showsGuides
                )
            }

            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "info.circle")
                Text(
                    "Each icon's baseline is overridden to its vertical "
                        + "centre, so it aligns with the title's first line "
                        + "rather than the centre of the whole row."
                )
                .fixedSize(horizontal: false, vertical: true)
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}
