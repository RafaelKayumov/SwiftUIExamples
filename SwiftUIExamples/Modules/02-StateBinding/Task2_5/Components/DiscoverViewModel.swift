import Observation

/// The screen's single source of truth: the committed query, the catalogue it
/// produced, the loading flag, and the section filter.
///
/// Everything is read-only except `selection`, which the filter leaf binds
/// through `Bindable(model)` — the rest is written through methods, so no view
/// can mutate the catalogue by accident.
@Observable
final class DiscoverViewModel {
    /// The *committed* query — bumped on submit or after the debounce, never per
    /// keystroke. Nothing reads it in a `body`, so it owns no dependency.
    private(set) var query = ""

    private(set) var results: [MediaItem] = MockMediaCatalog.items(matching: "")

    private(set) var isLoading = false

    /// Written by the section filter's segmented control through `Bindable`. The grid
    /// filters on it, so it is data, not view state.
    var selection: MediaSelection = .all

    func setQuery(_ query: String) {
        self.query = query
        reload()
    }

    /// Synchronous on purpose: the stub has no network, so `isLoading` returns
    /// to `false` inside the same update and the grid logs **one** change per
    /// commit. The header's refresh button is what exercises the loading branch;
    /// a real app would `await` here.
    func reload() {
        isLoading = true
        results = MockMediaCatalog.items(matching: query)
        isLoading = false
    }

    func toggleIsLoading() {
        isLoading.toggle()
    }
}
