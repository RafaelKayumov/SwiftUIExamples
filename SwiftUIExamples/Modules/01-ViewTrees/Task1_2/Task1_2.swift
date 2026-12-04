import SwiftUI

// MARK: - Task 1.2 — Universal "settings row" with @ViewBuilder slots
//
// Build `SettingsRow` in Components/SettingsRow.swift. The same component must
// render every configuration in `SettingsDemo`: with and without a leading
// icon, one or two lines of content, and a chevron, a toggle, a text button,
// or no trailing control.
//
// Verify in Xcode:
// 1. Put `Group { Text("Title"); Text("Subtitle") }` into `content` — the two
//    lines must keep the component's spacing, not the caller's.
// 2. Apply `.background` to that `Group` — it paints each line separately.
//    The demo's "Verify" section renders this check.
// 3. Add `let _ = Self._printChanges()` to `SettingsDemo` — changing one
//    toggle must not rebuild its neighbours.

struct Task1_2Demo: View {
    var body: some View {
        ExampleContainer(
            title: "1.2 · Settings row",
            description: ExampleDescription(
                what: "A settings screen built from rows with **three slots**: "
                    + "a leading icon, content in the middle (a title, or a title "
                    + "with a subtitle), and a trailing control — a `Toggle`, a "
                    + "chevron, or a button.",
                principle: "A `@ViewBuilder` parameter is a **list of views** that "
                    + "unfolds recursively (`TupleView`). A modifier applied to a "
                    + "`Group` lands on each child view, not on the group as a "
                    + "container. Wrapping the slot in a `VStack` inside the "
                    + "component gives the call site one stable node to style.",
                solution: "`SettingsRow<Leading, Content, Trailing>` stores three "
                    + "`@ViewBuilder` slots and lays them out in one `HStack`. The "
                    + "content slot is wrapped in a `VStack`, so multi-line content "
                    + "keeps the component's spacing. A dedicated initializer "
                    + "supplies `EmptyView()` when the row has no icon.",
                useCase: "Account and app settings, profile screens, and any list "
                    + "where the same row shell appears with different leading and "
                    + "trailing controls — instead of copy-pasted `HStack` + `if` "
                    + "blocks.",
                antiPattern: "Passing `Group { Text(\"Title\"); Text(\"Subtitle\") }` "
                    + "to the content slot and applying `.background` to the `Group` "
                    + "at the call site paints **each line separately**. The component "
                    + "must absorb the slot into one container so callers cannot break "
                    + "the row's styling."
            )
        ) {
            SettingsDemo()
        }
    }
}

#Preview {
    NavigationStack {
        Task1_2Demo()
    }
}
