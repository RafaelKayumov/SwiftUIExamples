import SwiftUI

/// An article preview for a news feed: a 4 pt accent bar, the headline, and a
/// category chip on the trailing edge.
///
/// The width comes out of the `HStack`'s flexibility ordering, not out of a
/// `Spacer` or a priority:
///
/// - the bar is pinned with `.frame(width: 4)` (the `Shape` takes the row's
///   height on its own), so it is *inflexible* and takes exactly its 4 pt;
/// - the chip is `.fixedSize(horizontal: true, vertical: false)`, so it is
///   inflexible too and reports its intrinsic width;
/// - the headline is then the only flexible child left, is offered the whole
///   remainder, and `.frame(maxWidth: .infinity, alignment: .leading)` is what
///   fills it — which is also what parks the chip on the trailing edge.
///
/// No `layoutPriority` and no `.fixedSize(vertical:)`: with both neighbours
/// pinned they are measured no-ops for width (see the anti-pattern branch).
struct ArticlePreviewCard: View {
    var accentColor: Color = .accentColor
    let title: String
    let category: String
    var showsTitleBounds = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(accent)
                .frame(width: 4)

            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frameGuide(
                    showsTitleBounds ? Color.primary.opacity(0.28) : .clear
                )

            CategoryChip(category: category, tint: accentColor)
        }
        .padding(16)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }

    private var accent: LinearGradient {
        LinearGradient(
            colors: [accentColor, accentColor.opacity(0.55)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        ArticlePreviewCard(
            title: "Apple reports record quarterly earnings on strong services growth",
            category: "Tech"
        )
        ArticlePreviewCard(title: "Markets rally", category: "World")
    }
    .padding()
}
