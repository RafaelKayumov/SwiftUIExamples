import SwiftUI

// MARK: - Task 4.1 — Density-aware form rows driven by the environment
//
// Two identical "Checkout" forms, one driven by the legacy `EnvironmentKey`
// (`\.formDensityLegacy`) and one by the modern iOS 18 `@Entry` key
// (`\.formDensity`). Both render the same rows — `SectionHeader`,
// `TextFieldRow`, `ToggleRow` — which read density from the environment inside
// `body` and choose padding, label width and font; rows never receive a
// `density` value, only the key path they read.
//
// A capsule pill picker (`SegmentedControl(style: .pills)`) flips one state that
// both forms receive through their own environment writer. "Quick edit" opens
// a sheet with its own `CheckoutForm()` wrapped in `.formDensity(.compact)`, so
// the sheet compacts independently of the forms underneath. While editing, the
// keyboard bar offers a single "Hide keyboard" button via the shared
// `hideKeyboardToolbar` modifier — only the focused form contributes it.
//
// Anti-pattern branch: rows that read density in `init` — under
// `.formDensity(.compact)` they still render comfortable and log SwiftUI's
// runtime warning about reading `Environment` outside a view's `body`.
//
// Verify in Xcode:
// 1. Flip the density capsules — both forms switch in the same frame:
//    comfortable padding/type become compact.
// 2. Rows take no density value — they read the key path passed by the form
//    (`\.formDensity` or `\.formDensityLegacy`); flipping the writer above each
//    form restyles the whole form: legacy
//    `.environment(\.formDensityLegacy, density)` vs modern
//    `.formDensity(density)` sugar (`== .environment(\.formDensity, density)`).
// 3. Tap "Quick edit": the sheet renders compact while the forms underneath
//    keep the density selected above — the sheet has its own environment.
// 4. Focus a text field, then tap "Hide keyboard" in the keyboard bar; scrolling
//    the page also dismisses the keyboard.
// 5. Optional check in Preview: wrap one row in `.formDensity(.comfortable)`
//    inside a compact subtree — only that row re-overrides back to comfortable
//    (writers are scoped).
// 6. Switch to "Anti-pattern": `.formDensity(.compact)` is applied above the
//    card, but the rows read density in `init` — they stay comfortable and
//    the console logs the "Accessing Environment's value outside of being
//    installed on a View" warning.

struct Task4_1Demo: View {
    var body: some View {
        ExampleContainer(
            title: "4.1 · Density-aware form",
            description: ExampleDescription(
                what: "Two identical **Checkout** forms — the same "
                    + "`SectionHeader`, `TextFieldRow`, `ToggleRow` rows — "
                    + "stacked one above the other. The upper form is wired "
                    + "through the legacy `EnvironmentKey` "
                    + "(`\\.formDensityLegacy`), the lower one through iOS 18's "
                    + "`@Entry` (`\\.formDensity`). A density picker flips both "
                    + "between **comfortable** (roomier padding, larger type) "
                    + "and **compact** (tighter padding, smaller type); rows "
                    + "take no `density` value — each reads it from the "
                    + "environment via the key path passed by its form. "
                    + "\"Quick edit\" opens a compact sheet without affecting "
                    + "the forms behind it.",
                principle: "Environment values flow **down the view tree only**, "
                    + "from the nearest writer above a view. Both declaration "
                    + "styles expose the same kind of custom value: legacy "
                    + "needs an enum conforming to `EnvironmentKey` with "
                    + "`defaultValue` plus an `EnvironmentValues` subscript; "
                    + "`@Entry` synthesizes both. Rows read the value inside "
                    + "`body` with `@Environment` — in `init` the view has no "
                    + "identity yet, so a read always sees the default and logs "
                    + "a runtime warning. Writers are scoped: the nearest "
                    + "ancestor wins and a descendant can re-override.",
                solution: "`FormDensity` carries the layout metrics. "
                    + "`Task4_1FormDensityEnvironmentLegacy.swift` declares "
                    + "`FormDensityLegacyKey: EnvironmentKey` and "
                    + "`EnvironmentValues.formDensityLegacy`; "
                    + "`Task4_1FormDensityEnvironment.swift` declares `@Entry var "
                    + "formDensity` and adds the `.formDensity(_:)` helper over "
                    + "`.environment(\\.formDensity, _)`. "
                    + "`CheckoutForm(densityKeyPath:)` injects the chosen key "
                    + "path into its own `@Environment` and passes it to "
                    + "`SectionHeader`, `TextFieldRow`, `ToggleRow`, which "
                    + "initialize `_density = Environment(keyPath)` and read it "
                    + "in `body` — no density value parameter. `CheckoutShowcase` "
                    + "writes the legacy form with "
                    + "`.environment(\\.formDensityLegacy, density)` and the "
                    + "modern one with `.formDensity(density)`; `QuickEditSheet` "
                    + "sets `.formDensity(.compact)` on its own subtree. The "
                    + "capsule picker is the shared `SegmentedControl` with "
                    + "`style: .pills`. Each form shares one `@FocusState` enum "
                    + "across its text fields and contributes the shared "
                    + "`hideKeyboardToolbar` button only while focused, so "
                    + "both forms together show one \"Hide keyboard\" item.",
                useCase: "Density modes for forms and settings — checkout vs "
                    + "quick-edit sheet, compact inspector rows, dense control "
                    + "panels — where one modifier should restyle an entire "
                    + "subtree without threading parameters through every view "
                    + "or duplicating row implementations.",
                antiPattern: "Reading the environment in a row's `init` — the "
                    + "anti-pattern branch captures "
                    + "`Environment(\\.formDensity).wrappedValue` there (the "
                    + "same trap as seeding `State(initialValue:)` from it). It "
                    + "compiles but always sees the default `.comfortable` and "
                    + "logs SwiftUI's runtime warning about reading "
                    + "`Environment` outside a view's `body`, because the view "
                    + "has no identity or environment subscription yet: the "
                    + "`.formDensity(.compact)` above the card changes nothing "
                    + "for those rows. Related trap: attaching "
                    + "`.formDensity(.compact)` to a sibling or a single row "
                    + "instead of a common ancestor — the rest of the subtree "
                    + "keeps the default."
            )
        ) {
            Task4_1.CheckoutShowcase()
        } antiPattern: {
            Task4_1.BrokenDensityForm()
        }
    }
}

#Preview {
    NavigationStack {
        Task4_1Demo()
    }
}

enum Task4_1 {
}
