import SwiftUI

// MARK: - Task 2.5 — Search screen whose typing does not re-render the grid
//
// A "Discover" screen: a `DiscoverHeader` (title + loading toggle), a
// `DiscoverSectionFilter`, a `SearchBar` and a `DiscoverResultsGrid` of 28
// cards. One `@Observable` model backs the screen, but *which body reads
// which property* decides what re-renders: the typed text lives in
// `SearchBar`'s own `@State` and reaches the model only on submit / 300 ms
// debounce, so a keystroke redraws the search bar alone.
//
// Shape:
//   DiscoverView             owns `DiscoverViewModel` with `@State`, reads no
//   │                        model property, only forwards the model down
//   ├─ DiscoverHeader        title + loading toggle; gets a closure, never the
//   │                        model
//   ├─ DiscoverSectionFilter the picker as its own leaf: building
//   │                        `Bindable(model).selection` *is* a read, so the
//   │                        dependency lands here instead of in the root
//   ├─ SearchBar             `@State` text buffer, debounce `Task`, commit on
//   │                        submit / clear, "Hide keyboard" toolbar item;
//   │                        reads no model property
//   └─ DiscoverResultsGrid   reads `results` + `selection` + `isLoading` only;
//      │                     owns the "N items" caption
//      └─ MediaCard          reads only its own `item`
//
// Verify in Xcode:
// 1. Type "salt": only `SearchBar` prints and pulses — `ResultsGrid`,
//    `Header`, `SectionFilter` and `DiscoverView` stay silent.
// 2. Stop typing for 300 ms (or press return): `ResultsGrid` prints exactly
//    one change and `DiscoverView` prints none — the change flows from the bar
//    straight to the grid.
// 3. Tap the refresh button: `ResultsGrid` swaps to the spinner; tap it again
//    and the cards come back. `Header` and `DiscoverView` stay silent.
// 4. Switch the section filter: `SectionFilter` and `ResultsGrid` redraw;
//    `Header`, `SearchBar` and `DiscoverView` stay silent.
// 5. Type gibberish and stop: the grid shows "No matches" — still one change.
// 6. Tap the clear button: the full catalogue returns in one change.
// 7. While editing, the keyboard bar offers "Hide keyboard".
// 8. Switch to "Anti-pattern": the same screen with three extra reads — the
//    root's caption, the header's "Updating…" badge and the field bound
//    straight to the model. One keystroke now reloads the catalogue and the
//    root, header, search bar and grid all redraw together.
//
// The manual's "the picker must not touch the grid" is intentionally
// superseded: the filter is data, so the grid reads it — but the dependency
// still lives in the leaves, never in the parent or the header.

struct Task2_5Demo: View {
    var body: some View {
        ExampleContainer(
            title: "2.5 · Discover search",
            description: ExampleDescription(
                what: "A **Discover** screen in three stacked sections: a "
                    + "header (title, section filter, loading toggle), a search "
                    + "bar, and a results grid of 28 generated cards. Typing "
                    + "must not re-render the grid on every keystroke — results "
                    + "change on submit or after a 300 ms debounce — the header "
                    + "must not re-render either, and switching the section "
                    + "filter must touch the grid only.",
                principle: "An `@Observable` dependency belongs to the **body "
                    + "that reads the property**, not to the model and not to "
                    + "the subtree. A parent that reads `model.results` just to "
                    + "write a \"N results\" caption takes that dependency on "
                    + "itself, and every change of `results` then re-renders "
                    + "the whole screen. Pass only the values a child needs, "
                    + "keep the typing buffer local, and the grid hears exactly "
                    + "one change per committed query.",
                solution: "`DiscoverViewModel` (`query`, `results`, "
                    + "`isLoading`, `selection`, `setQuery(_:)` with a "
                    + "deterministic 28-item stub reload) is owned by "
                    + "`DiscoverView` through `@State`, and that view reads "
                    + "nothing from it. The header gets only a toggle closure "
                    + "and the section picker is its own leaf, because building "
                    + "`Bindable(model).selection` counts as a read: were it "
                    + "built in the root, the whole screen would subscribe to "
                    + "the filter. `SearchBar` keeps a `@State` buffer and "
                    + "commits on submit, on clear, or after a "
                    + "cancelled-and-restarted 300 ms debounce; while editing, "
                    + "the keyboard bar carries a \"Hide keyboard\" item. "
                    + "`DiscoverResultsGrid` reads `results`, `selection` and "
                    + "`isLoading` and owns the \"N items\" caption. Every body "
                    + "logs `_printChanges()` and wears `.changePulse(…)`, so "
                    + "the redraws are visible live and not just in the console.",
                useCase: "Media apps, catalogs, dashboards — any search field "
                    + "sitting above an expensive grid or list, where a "
                    + "per-keystroke full-screen redraw is the difference "
                    + "between smooth and janky.",
                antiPattern: "All three traps in one screen: (1) the root reads "
                    + "`model.results.count` for a \"N items · sorted by "
                    + "relevance\" caption, so every reload re-renders the whole "
                    + "screen; (2) the header receives the model \"just in "
                    + "case\" and reads `isLoading` for its \"Updating…\" badge; "
                    + "(3) the search field is bound straight to the model "
                    + "(no buffer, no debounce) and the grid reads `query` for a "
                    + "\"Results for …\" line, so each keystroke reloads the "
                    + "catalogue and redraws the grid as well."
            )
        ) {
            DiscoverView()
        } antiPattern: {
            BrokenDiscoverView()
        }
    }
}

#Preview {
    NavigationStack {
        Task2_5Demo()
    }
}
