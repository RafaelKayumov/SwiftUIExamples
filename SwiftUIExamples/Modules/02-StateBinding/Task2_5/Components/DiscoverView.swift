import SwiftUI

/// The screen root. It owns the model and lays the sections out — and it reads
/// **no** model property, which is what keeps it out of every update.
///
/// Note how the section filter is a sibling of the header rather than a child:
/// the header needs no model at all, while the filter builds its own binding.
struct DiscoverView: View {
    @State private var model = DiscoverViewModel()

    var body: some View {
        let _ = Self._printChanges()

        VStack(alignment: .leading, spacing: 14) {
            DiscoverHeader(onSimulateLoading: model.toggleIsLoading)
            DiscoverSectionFilter(model: model)
            SearchBar(model: model)
            Divider()
            DiscoverResultsGrid(model: model)
        }
        .changePulse("Discover screen")
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            DiscoverView()
                .padding()
        }
    }
}
