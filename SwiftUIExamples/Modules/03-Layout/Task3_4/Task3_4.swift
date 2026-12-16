import SwiftUI

// MARK: - Task 3.4 — Right-aligned chevron without the `Spacer` truncation trap
//
// A settings-style row: `ListRowButton(title:action:)` puts a title on the
// left and a chevron on the right. Short, medium and long titles stay on one
// line, truncate only when the title truly runs out of room, and never push
// the chevron out of the row. A dashed outline marks the title's frame to
// measure the width it actually receives.
//
// The point is width distribution inside an `HStack`: a `Spacer` is not free —
// its minimum length defaults to the stack's spacing, so it reserves width
// (plus the spacing on both sides) and leaves the title a smaller proposal,
// truncating it early while a gap remains before the chevron.
// `.frame(maxWidth: .infinity, alignment: .leading)` lets the title claim all
// remaining width itself; `alignment: .leading` keeps it left-aligned (the
// default `.center` would center it). `.fixedSize()` on the row opts out of
// the parent's proposal entirely and pushes the chevron off-screen.
//
// Verify in Xcode:
// 1. "Listing settings": the short ("Account") and medium ("Notifications &
//    sounds") titles sit at the leading edge on one line; every chevron lines
//    up on the trailing edge.
// 2. The long title stays on one line and truncates at the tail; the chevron
//    is still visible.
// 3. Every dashed outline around a title starts at the leading edge and ends
//    exactly one 8 pt stack gap before the chevron — no empty gutter.
// 4. Tap anywhere across a row, including the empty area after a short title:
//    the footer reports the tapped title.
// 5. Raise Dynamic Type or narrow the parent: the title truncates earlier,
//    the chevron never disappears.
// 6. Switch to "Anti-pattern": the `Spacer()` row (outlined in orange with a
//    warning badge for visibility) stops short of the chevron and truncates
//    early; `.frame(maxWidth: .infinity)` without alignment centers
//    "Account"; `.fixedSize()` on a long row runs the title to the edge and
//    clips the chevron away.

struct Task3_4Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.4 · Right-aligned chevron",
            description: ExampleDescription(
                what: "A **settings-style row button** — "
                    + "`ListRowButton(title: String, action: () -> Void)` — "
                    + "with the title on the left and a trailing chevron. A "
                    + "\"Listing settings\" card shows short, medium and long "
                    + "titles: each stays left-aligned on one line, truncates "
                    + "only when it truly has to, keeps the chevron at the "
                    + "trailing edge, and reports the tapped row below. A "
                    + "dashed outline around each title marks the width it "
                    + "actually fills.",
                principle: "In an `HStack`, flexible children share the "
                    + "proposed width. A `Spacer` is not free: its minimum "
                    + "length defaults to the stack's spacing, so it keeps "
                    + "its own width plus the spacing on both sides, leaving "
                    + "the title a smaller proposal — the title truncates "
                    + "early and an empty gutter appears before the chevron. "
                    + "`.frame(maxWidth: .infinity, alignment: .leading)` "
                    + "gives the title all the remaining width, which pushes "
                    + "the chevron to the trailing edge; without "
                    + "`alignment: .leading` the frame's default `.center` "
                    + "centers the title. `.fixedSize()` opts the row out of "
                    + "the parent's proposal, so a long title grows past the "
                    + "parent and pushes the chevron off-screen.",
                solution: "`ListRowButton` wraps an `HStack(spacing: 8)` in a "
                    + "`Button` with `.buttonStyle(.plain)`; the row is padded "
                    + "12 × 16 and `.contentShape(Rectangle())` makes the whole "
                    + "row tappable. The title is a `Text` with `.lineLimit(1)` "
                    + "and `.frame(maxWidth: .infinity, alignment: .leading)`; "
                    + "the chevron is `Image(systemName: \"chevron.right\")` "
                    + "with `.foregroundStyle(.tertiary)` after it — no "
                    + "`Spacer`. `showsTitleBounds` overlays the shared "
                    + "`.frameGuide()` on the title frame; "
                    + "`ListRowButtonShowcase` puts the three titles in one "
                    + "card and reports the last tap below.",
                useCase: "Settings and navigation lists, disclosure rows, "
                    + "menu items and any tappable row with a trailing "
                    + "accessory where the label yields width first and the "
                    + "accessory must never disappear.",
                antiPattern: "`Spacer()` between the title and the chevron: "
                    + "its minimum length (the stack spacing) plus the "
                    + "spacing on both sides is taken from the title, so its "
                    + "dashed outline stops short of the chevron and it "
                    + "truncates early. The branch outlines the spacer in "
                    + "orange with a tiny warning badge purely as a "
                    + "visibility aid — the bug itself has no marker. "
                    + "`.frame(maxWidth: .infinity)` without "
                    + "`alignment: .leading` centers the title. `.fixedSize()` "
                    + "on a long row ignores the parent's width proposal, so "
                    + "the title runs to the edge and pushes the chevron "
                    + "off-screen (clipped)."
            )
        ) {
            ListRowButtonShowcase()
        } antiPattern: {
            BrokenListRows()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_4Demo()
    }
}
