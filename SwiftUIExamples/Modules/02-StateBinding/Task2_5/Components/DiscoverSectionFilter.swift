import SwiftUI

/// The section picker as its own leaf.
///
/// The binding is built **here**, not in the screen root: `Bindable(model)
/// .selection` reads the property while the body runs, so whoever constructs it
/// becomes a subscriber of `selection`. Keeping that inside this leaf means a
/// segment tap redraws this control and the grid — never the header, never the
/// screen root.
struct DiscoverSectionFilter: View {
    let model: DiscoverViewModel

    var body: some View {
        let _ = Self._printChanges()

        SegmentedControl(selection: Bindable(model).selection)
            .changePulse("Section filter")
    }
}
