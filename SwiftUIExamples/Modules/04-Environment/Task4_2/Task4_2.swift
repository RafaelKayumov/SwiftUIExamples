import SwiftUI

// MARK: - Task 4.2 — Chip style library (.chipStyle(.filled / .outlined / .ghost))
//
// A media-app chip library: a `ChipStyle` protocol carried through the
// environment. Three styles — filled (solid tint capsule), outlined (stroke
// only) and ghost (label only) — are chosen with `.chipStyle(...)` at any
// level of the tree: one writer restyles every chip below it, a per-chip
// override wins, and with no `.chipStyle` above, the `@Entry` default
// renders filled. The `.chip(isSelected:)` modifier reads the style with
// `@Environment` and calls `makeBody`; the style draws only the chrome.
//
// The showcase is one media screen driven by the two controls on top:
// - Filled / Outlined / Ghost pills write the section style below — the
//   media card's Format (4K / HDR / Dolby) and Genre chips (Action / Comedy
//   / Drama) and the "Pro" chip of the Mixed row follow it.
// - "Capsule container" switches `.containerShape(.capsule)` ↔
//   `.containerShape(Rectangle())` on every chip below (`ContainerRelativeShape()`
//   in the styles).
// - Tapping a chip selects it: filled → tint background, outlined → tint
//   stroke, ghost → underlined label.
// - The Mixed row's chips carry captions for their writers (`.outlined`,
//   `inherits`, `.ghost`); the Default row has no writer, so it stays filled.
//
// Verify in Xcode:
// 1. "Default" (New / Live / Top 10) has no `.chipStyle` in scope — it renders
//    filled (the `@Entry` default) whatever the pills say.
// 2. Flip the pills: the media card and the Mixed row's "Pro" switch style in
//    the same frame — one writer above each block restyles every chip below.
// 3. In "Mixed", Verified stays outlined and Preview stays ghost whatever the
//    pills say; Pro follows them — per-chip writers win (captions show who
//    owns what).
// 4. Tap chips: filled → tint background, outlined → tint stroke, ghost →
//    underlined label. `ChipModifier` logs `_printChanges()` — a tap
//    re-renders the tapped chip only; flipping the pills re-renders the
//    chips under the writer.
// 5. Tap "Capsule container": every chip below (selected ones too) switches
//    between capsule and sharp rectangle — `ContainerRelativeShape()`
//    resolves to the container's shape. The pills and toggle keep their own
//    `Capsule()`, the card its `RoundedRectangle`.
// 6. Switch to "Anti-pattern": the `.ghost` row renders filled and logs the
//    "Accessing Environment's value outside of being installed on a View"
//    warning (the modifier read the style in `init`). The readout above the
//    `.ghost` writer reports Filled (default) while the one inside the
//    writer reports Ghost — environment writes go down only.

struct Task4_2Demo: View {
    var body: some View {
        ExampleContainer(
            title: "4.2 · Chip style library",
            description: ExampleDescription(
                what: "A media-app chip library in one card, driven by the two "
                    + "controls on top. **Filled / Outlined / Ghost** pills "
                    + "write one section-level `.chipStyle(...)`: the media "
                    + "card's **Format** (4K / HDR / Dolby) and **Genre** "
                    + "(Action / Comedy / Drama) chips — tappable for "
                    + "selection — and the `Pro` chip of the **Mixed** row "
                    + "follow it. Mixed adds per-chip writers with captions "
                    + "(`Verified` `.outlined`, `Preview` `.ghost`, `Pro` "
                    + "`inherits`). **Capsule container** switches "
                    + "`.containerShape` between capsule and rectangle on "
                    + "every chip below. The **Default** row has no "
                    + "`.chipStyle` above, so it renders the `@Entry` "
                    + "default — filled.",
                principle: "A custom component style is a **protocol with an "
                    + "associated `Body` view** — `makeBody(_ content: "
                    + "AnyView, isSelected: Bool)` — carried through the "
                    + "environment, exactly like `ButtonStyle` and "
                    + "`LabelStyle`. The `.chip()` modifier reads the "
                    + "current style with `@Environment` and calls "
                    + "`makeBody`; the default comes from the environment "
                    + "entry's default value. Because environment values flow "
                    + "**down the tree only**, `.chipStyle(...)` restyles "
                    + "the whole subtree below it, the nearest writer wins, "
                    + "and an inner chip can re-override — a parent can "
                    + "never read the style a child chose. The label is "
                    + "erased to `AnyView` because `Body` is a fixed "
                    + "concrete type that cannot be generic over the "
                    + "caller's label type; `isSelected` rides as a "
                    + "separate input.",
                solution: "`ChipStyle` declares `associatedtype Body: View` "
                    + "and `@ViewBuilder func makeBody(_ content: AnyView, "
                    + "isSelected: Bool) -> Body`; `FilledChipStyle`, "
                    + "`OutlinedChipStyle` and `GhostChipStyle` draw only the "
                    + "chrome and use `ContainerRelativeShape()` so the outer "
                    + "container can shape them. `extension EnvironmentValues "
                    + "{ @Entry var chipStyle: any ChipStyle = "
                    + "FilledChipStyle() }` synthesizes the key and its "
                    + "default; `.chipStyle(_:)` is sugar over "
                    + "`.environment(\\.chipStyle, _)`; `extension ChipStyle "
                    + "where Self == …` adds `.filled` / `.outlined` / "
                    + "`.ghost`. `ChipModifier` reads "
                    + "`@Environment(\\.chipStyle)` — it is a View boundary, "
                    + "so the read installs there — logs `_printChanges()`, "
                    + "and renders `AnyView(style.makeBody(AnyView(content), "
                    + "isSelected: isSelected))`; `.chip(isSelected:)` is the "
                    + "call site. `ChipStyleShowcase` writes "
                    + "`.chipStyle(sectionStyle.style)` on the media card "
                    + "and the Mixed row, overrides `Verified` and "
                    + "`Preview` per chip, leaves the Default row with no "
                    + "writer, and switches `.containerShape(.capsule)` / "
                    + "`.containerShape(Rectangle())` on every chip block.",
                useCase: "Design-system components — chips, badges, buttons, "
                    + "labels — where a visual variant should be chosen once "
                    + "for a whole screen or section (a filter bar, a card, "
                    + "a sheet) and overridden per instance, without "
                    + "threading a style parameter through every view.",
                antiPattern: "Two broken pipelines. (1) `BrokenChipModifier` "
                    + "reads `Environment(\\.chipStyle)` in `init` — the 4.1 "
                    + "trap: it always gets the default **filled** and logs "
                    + "a runtime warning, so `.chipStyle(.ghost)` above is "
                    + "ignored. (2) Reading the style upstream (book Twist "
                    + "4): a readout above the `.chipStyle(.ghost)` writer "
                    + "sees **Filled (default)** while the same readout "
                    + "inside the writer's subtree sees Ghost — environment "
                    + "writes go down only and a parent cannot see what a "
                    + "child applied. Related traps: keeping the style "
                    + "chrome-only — placement (`.overlay(alignment:)`) "
                    + "belongs to the caller/modifier, not the style; and "
                    + "`AnyView` costs one allocation for the label and one "
                    + "for the body per chip — a generic style input is "
                    + "preferable for hundreds in a scrolling list."
            )
        ) {
            ChipStyleShowcase()
        } antiPattern: {
            BrokenChipStyles()
        }
    }
}

#Preview {
    NavigationStack {
        Task4_2Demo()
    }
}
