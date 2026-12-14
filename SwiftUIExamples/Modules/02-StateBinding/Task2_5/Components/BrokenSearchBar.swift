import SwiftUI

/// Anti-pattern 3, first half: no buffer, no debounce. The field is bound
/// straight to the model, so every keystroke commits a query and reloads the
/// catalogue.
struct BrokenSearchBar: View {
    let model: DiscoverViewModel

    var body: some View {
        let _ = Self._printChanges()

        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField(
                "Search audio and films",
                text: Binding(
                    get: { model.query },
                    set: { model.setQuery($0) }
                )
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color(.secondarySystemBackground), in: Capsule())
        .changePulse("Search bar")
    }
}
