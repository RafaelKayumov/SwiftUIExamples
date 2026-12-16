import SwiftUI

/// Demo host for `ListRowButton`: a "Listing settings" card with short,
/// medium and long titles. `showsTitleBounds` draws the dashed guide around
/// each title's frame; the footer reports the last tapped row.
struct ListRowButtonShowcase: View {
    @State private var tappedTitle: String?

    private let shortTitle = "Account"
    private let mediumTitle = "Notifications & sounds"
    private let longTitle = "Manage billing, invoices, and payment methods across all workspaces"

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Settings rows")
                    .font(.headline)
                Text("The dashed outline is the title's frame: it fills the row up to the chevron's 8 pt gap and no further.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            card

            HStack(spacing: 6) {
                Image(systemName: "hand.tap")
                Text(
                    tappedTitle.map { "Tapped “\($0)”" }
                        ?? "Tap anywhere on a row — the whole row is the hit area."
                )
                .lineLimit(1)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .contentTransition(.opacity)
            .animation(.snappy(duration: 0.2), value: tappedTitle)
        }
    }

    private var card: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(
                        Color.accentColor.gradient,
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 1) {
                    Text("Listing settings")
                        .font(.subheadline.weight(.semibold))
                    Text("3 rows · measured")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                HStack(spacing: 4) {
                    Color.clear
                        .frame(width: 12, height: 9)
                        .frameGuide(cornerRadius: 3, dash: [3, 2])
                    Text("title frame")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()
                .padding(.leading, 16)

            ListRowButton(title: shortTitle, showsTitleBounds: true) {
                tappedTitle = shortTitle
            }

            Divider()
                .padding(.leading, 16)

            ListRowButton(title: mediumTitle, showsTitleBounds: true) {
                tappedTitle = mediumTitle
            }

            Divider()
                .padding(.leading, 16)

            ListRowButton(title: longTitle, showsTitleBounds: true) {
                tappedTitle = longTitle
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }
}

#Preview {
    ScrollView {
        ListRowButtonShowcase()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
