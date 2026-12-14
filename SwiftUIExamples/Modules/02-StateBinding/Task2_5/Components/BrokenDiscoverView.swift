import SwiftUI

/// The task's three anti-patterns in one screen. It uses the same model and the
/// same cards as `DiscoverView` — the only difference is *where* the reads
/// happen, and that collapses the granularity:
///
/// 1. The root reads `results` (caption) and `isLoading` (branch), so every
///    reload re-renders the whole screen.
/// 2. The header is handed the model "for later" and reads `isLoading`.
/// 3. The search bar writes straight into the model on every keystroke, and
///    the grid reads `query` to caption itself.
struct BrokenDiscoverView: View {
    @State private var model = DiscoverViewModel()

    var body: some View {
        let _ = Self._printChanges()

        VStack(alignment: .leading, spacing: 14) {
            explanationBanner

            BrokenDiscoverHeader(model: model)
            DiscoverSectionFilter(model: model)
            BrokenSearchBar(model: model)

            // Anti-pattern 1: a caption is enough to subscribe the root to
            // `results`.
            Text("^[\(model.results.count) item](inflect: true) · sorted by relevance")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Divider()

            // ...and this branch subscribes it to `isLoading` as well.
            if model.isLoading {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                BrokenDiscoverResultsGrid(model: model)
            }
        }
        .changePulse("Discover screen")
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 4) {
                Text("Three reads collapse the granularity:")
                    .font(.footnote.weight(.semibold))

                Text("1. The root reads results.count for the caption below, so every reload redraws the whole screen.")
                Text("2. The header takes the model \"for later\" and reads isLoading for its badge.")
                Text("3. The field writes the query on every keystroke, and the grid reads it for its \"Results for …\" line.")
            }
            .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }
}
