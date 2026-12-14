import SwiftUI

/// Anti-pattern 3, second half: the grid reads `query` to caption itself, so a
/// keystroke in the search bar redraws the whole grid even though the results
/// it shows have not changed yet.
struct BrokenDiscoverResultsGrid: View {
    let model: DiscoverViewModel

    private var items: [MediaItem] {
        model.results.filter(model.selection.matches)
    }

    var body: some View {
        let _ = Self._printChanges()

        VStack(alignment: .leading, spacing: 12) {
            Text("Results for “\(model.query.isEmpty ? "everything" : model.query)”")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)

            if items.isEmpty {
                ContentUnavailableView(
                    "No matches",
                    systemImage: "magnifyingglass",
                    description: Text("Try another word.")
                )
            } else {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 132), spacing: 12)],
                    alignment: .leading,
                    spacing: 14
                ) {
                    ForEach(items) { item in
                        MediaCard(item: item)
                    }
                }
            }
        }
        .changePulse("Results grid")
    }
}
