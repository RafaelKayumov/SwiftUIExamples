import SwiftUI

/// Reads `results`, `selection` and `isLoading` — and nothing else. It is the
/// only view that redraws when the catalogue reloads or a committed query
/// lands; a section change also redraws it, next to the filter itself.
struct DiscoverResultsGrid: View {
    let model: DiscoverViewModel

    private var items: [MediaItem] {
        model.results.filter(model.selection.matches)
    }

    var body: some View {
        let _ = Self._printChanges()

        VStack(alignment: .leading, spacing: 12) {
            caption

            if model.isLoading {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else if items.isEmpty {
                ContentUnavailableView(
                    "No matches",
                    systemImage: "magnifyingglass",
                    description: Text(
                        "Try another word or switch to another section."
                    )
                )
            } else {
                grid
            }
        }
        .changePulse("Results grid")
    }

    private var caption: some View {
        HStack(spacing: 8) {
            Text("^[\(items.count) item](inflect: true)")
                .font(.subheadline.weight(.semibold))

            Text(model.selection.rawValue.uppercased())
                .font(.system(size: 9, weight: .bold))
                .tracking(0.8)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.accentColor.opacity(0.12), in: Capsule())

            Spacer()
        }
        .foregroundStyle(.secondary)
    }

    private var grid: some View {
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
