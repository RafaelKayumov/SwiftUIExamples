import SwiftUI

// MARK: - Task 3.7 — Dashboard header that adapts to width
//
// A dashboard header with a title ("Welcome, Alice"), a subtitle ("3 new
// messages, 2 tasks due, 1 meeting today") and an "Add" button. Three layouts
// adapt to the width it is offered: wide (one row — title + subtitle left,
// button right), medium (title + button on the first row, subtitle below) and
// narrow ("Hi, Alice", a short subtitle, icon-only button).
//
// The showcase switches between three strategies that pick the layout:
// - ViewThatFits: declarative. It measures each candidate's ideal width and
//   lays out the first one that fits, in wide → medium → narrow order — no
//   width is read and no state is stored.
// - GeometryReader + onChange: imperative. A GeometryReader in the background
//   reports the header's width; onChange(initial: true) maps it to a mode
//   with fixed 500 / 320 pt cutoffs.
// - onGeometryChange: modern imperative. The modifier observes the header's
//   size outside the layout system (no GeometryReader in the hierarchy) and
//   updates the mode only when a 500 / 320 pt cutoff is crossed.
//
// All three render DashboardHeaderLayout, which owns the three layouts, the
// 16 pt padding and the `.frame(maxWidth: .infinity)` ScrollView safety net.
// `ExampleContainer` already supplies the single vertical ScrollView, so the
// width lab only adds a horizontal scroll for the 600 / 400 / 280 pt lanes.
// With the sample subtitle, ViewThatFits's ideal widths land in wide / medium
// / narrow at those lanes too; real crossings stay content-dependent.
//
// Verify in Xcode:
// 1. 600 pt lane → wide: title + subtitle on the left, Add button on the
//    right, one row.
// 2. 400 pt lane → medium: title + Add on the first row with the button at
//    the trailing edge, subtitle below.
// 3. 280 pt lane → narrow: "Hi, Alice", short subtitle ("3 new messages") and
//    an icon-only add button.
// 4. Switch strategy pills (ViewThatFits / Geometry / onGeometryChange): every
//    strategy shows the same three layouts in the three lanes.
// 5. Tap Add in any lane: the caption under the width lab counts the taps.
// 6. Switch to "Anti-pattern": inside a bounded dashboard card the
//    GeometryReader branch stretches the header card to the reader's slot and
//    pushes the body to the bottom; inside the vertical ScrollView the reader
//    collapses to 10 pt and the body overlaps the header.

struct Task3_7Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.7 · Dashboard header",
            description: ExampleDescription(
                what: "A dashboard header with a **title** (\"Welcome, "
                    + "Alice\"), a **subtitle** (\"3 new messages, 2 tasks "
                    + "due, 1 meeting today\") and an **Add** button. It adapts "
                    + "to the width it is offered in three versions: **wide** "
                    + "— one row, title + subtitle on the left and the button "
                    + "on the right; **medium** — title + button on the first "
                    + "row, button at the trailing edge, subtitle below; "
                    + "**narrow** — \"Hi, Alice\", the first clause of the "
                    + "subtitle and an **icon-only** button. The demo "
                    + "switches between three ways to pick the layout — "
                    + "**ViewThatFits**, **GeometryReader + onChange** and "
                    + "**onGeometryChange** — and shows each at fixed 600 / "
                    + "400 / 280 pt lanes inside a horizontal scroll, with "
                    + "vertical scrolling supplied by the container's "
                    + "ScrollView.",
                principle: "`ViewThatFits(in: .horizontal)` evaluates its "
                    + "candidates in order and selects the first whose "
                    + "**ideal width** — measured with an unspecified "
                    + "proposal, not a compressed one — fits the real "
                    + "proposal, then lays that candidate out with the real "
                    + "proposal. No state is stored: the switch happens where "
                    + "a layout's natural content width crosses the offered "
                    + "width, so real breakpoints stay content-dependent "
                    + "(the sample subtitle is long enough to make the 600 / "
                    + "400 / 280 pt lanes land in wide / medium / narrow). "
                    + "The imperative variants measure the header's width "
                    + "and branch at fixed 500 / 320 pt cutoffs: "
                    + "`GeometryReader` does that inside `.background`, where "
                    + "it only reports width, and `onChange(of:initial: "
                    + "true)` maps the width to a mode; `onGeometryChange` "
                    + "observes the size outside the layout system with no "
                    + "reader in the hierarchy. `GeometryReader` accepts the "
                    + "proposed size and ignores its content's height, so "
                    + "wrapped around the header it would stretch or collapse "
                    + "it instead of keeping content height. Inside a "
                    + "vertical `ScrollView` the scroll axis proposes `nil` "
                    + "height and the cross axis supplies the width; the "
                    + "layout's `.frame(maxWidth: .infinity)` is the safety "
                    + "net that keeps the header filling that proposal.",
                solution: "`DashboardHeaderLayout(mode:userName:subtitle:"
                    + "action:)` owns the three layouts — `wideLayout` "
                    + "(HStack: VStack of title + subtitle `.fixedSize()`, "
                    + "`Spacer(minLength: 16)`, full-label button), "
                    + "`mediumLayout` (VStack: title `.lineLimit(1)` + "
                    + "`Spacer()` + full-label button, subtitle below) and "
                    + "`narrowLayout` (HStack: \"Hi, \\(userName)\" + first-"
                    + "clause short subtitle, `Spacer()`, icon-only button) — "
                    + "plus 16 pt horizontal padding and `.frame(maxWidth: "
                    + ".infinity)`. `DashboardHeader` wraps `.wide`, "
                    + "`.medium`, `.narrow` in `ViewThatFits(in: .horizontal)` "
                    + "in that order. `GeometryReaderDashboardHeader` puts a "
                    + "`GeometryReader` in `.background` and uses "
                    + "`.onChange(of: proxy.size.width, initial: true)` to "
                    + "store `Mode(width:)` in `@State`. "
                    + "`OnGeometryChangeDashboardHeader` uses "
                    + "`.onGeometryChange(for: CGFloat.self)` to read the "
                    + "width and updates the mode only when the cutoff "
                    + "changes. `DashboardHeaderShowcase` has strategy pills, "
                    + "a blurb, the horizontal 600 / 400 / 280 pt lane lab "
                    + "with width, context and layout tags, and an Add-tap "
                    + "counter. The anti-pattern branch, "
                    + "`BrokenGeometryReaderHeader`, wraps the header in a "
                    + "`GeometryReader`: inside a bounded dashboard card the "
                    + "reader takes the remaining height, stretches the "
                    + "header card and pushes the body to the bottom; in the "
                    + "vertical ScrollView the nil height proposal collapses "
                    + "it to 10 pt and the body overlaps the header.",
                useCase: "Dashboard, inbox and \"Today\" screen headers — any "
                    + "header that must reorganize from one row to stacked to "
                    + "compact across iPhone sizes, Split View, iPad, widgets "
                    + "and Dynamic Type without distorting the surrounding "
                    + "layout. ViewThatFits is the declarative default; the "
                    + "measured variants show the state-driven alternative "
                    + "and the modern `onGeometryChange` replacement.",
                antiPattern: "Wrapping the header in `GeometryReader { proxy "
                    + "in if proxy.size.width > 500 { ... } }`: "
                    + "`GeometryReader` is greedy — it accepts the proposed "
                    + "size and never asks its content for height. In a "
                    + "bounded dashboard card it takes all the remaining "
                    + "height, so the header card stretches and the body is "
                    + "pushed to the bottom edge; inside a vertical "
                    + "`ScrollView` the height proposal is `nil`, so it falls "
                    + "back to a 10 pt ideal height and the header spills over "
                    + "the next section. The working GeometryReader variant "
                    + "keeps the reader in `.background` so it only measures, and "
                    + "`ViewThatFits` picks a layout without joining the "
                    + "layout at all. Also note that hard-coded 500 / 320 pt "
                    + "cutoffs are not what `ViewThatFits` uses — it compares "
                    + "ideal widths, which only happen to line up with those "
                    + "lanes for this sample content."
            )
        ) {
            DashboardHeaderShowcase()
        } antiPattern: {
            BrokenGeometryReaderHeader()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_7Demo()
    }
}
