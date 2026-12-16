import SwiftUI

// MARK: - Task 3.5 — Accent bar that yields to the title, not the other way around
//
// An article preview card for a news feed: a 4 pt accent bar, the headline and
// a category chip. The card is shown at the widths it meets in production —
// 280 (split-screen), 400 (iPhone) and 800 (iPad) — and at every one of them
// the bar stays exactly 4 pt, the chip stays whole on the trailing edge, and
// the headline receives everything that is left.
//
// The point is how an `HStack` hands out width. It is not an even split, and it
// is not "inflexible children first, then everyone gets their ideal" either:
// the stack sorts its children by flexibility — least flexible first — and
// walks the flexible ones offering each `remaining / remainingCount`.
//
//   bare Color / Shape / Spacer   0…∞      unbounded: accepts any share
//   Text                          0…ideal  bounded: wraps when the share is
//                                          narrower than its single-line width
//
// So a `Color` bar left alone is offered half of the remainder and takes it
// (measured 91 / 151 / 351 pt at 280 / 400 / 800 — half of what remains once
// the chip and the two gaps are served), while the headline gets the same
// half and wraps (151 pt, four lines at 400 — two when the bar is pinned).
// That is the reported bug. Pinning the bar with `.frame(width: 4)` and the
// chip with `.fixedSize(horizontal:)` removes both competitors: the headline
// is the only flexible child left and is offered the whole remainder, so it
// reports the natural width it needs — 298 pt of the 400 pt card (4 / 2 / 1
// lines at 280 / 400 / 800).
//
// Two modifiers the workshop lists turn out to be redundant once the bar is
// pinned: `.layoutPriority(1)` is a measured no-op here (298 pt with and
// without), and matters only for a neighbour that cannot be pinned — an
// unframed bar, a `Spacer` — where it must be the *last* layout modifier,
// because a `.frame(…)` applied after it takes over as the stack's child and
// silently drops the priority. `.fixedSize(horizontal: false, vertical: true)`
// changes nothing in the solution either: a `Text` grows vertically on its own
// and only honours a finite height proposal — the one the anti-pattern branch
// meets inside `ExampleContainer`'s two-child `ZStack`.
//
// `.frame(maxWidth: .infinity, alignment: .leading)` on the headline *is* load-
// bearing — it is what fills the remainder and therefore what parks the chip
// on the trailing edge (without it the chip floats right after the text —
// ~525 of 800 pt of content).
//
// Verify in Xcode:
// 1. Width lab: the 280 / 400 / 800 pt fixtures (horizontal scroll). The bar
//    is 4 pt in all three, the chip is whole and sits on the trailing edge,
//    and the headline wraps 4 / 2 / 1 lines as the card widens.
// 2. The dashed guide on the headline at 400 pt measures 298 pt — the card
//    minus its 32 pt padding, the 4 pt bar, the 42 pt chip and the two 12 pt
//    gaps — not a third of the card.
// 3. At 800 pt the headline is one line and the chip is on the trailing edge
//    (the guide ends at ~698 pt). Take `.frame(maxWidth: .infinity)` off the
//    headline and the chip floats right after the text instead.
// 4. At 280 pt the headline folds into four lines, the bar stays 4 pt and the
//    chip stays whole. The "Frame" button hides the guides.
// 5. Switch to "Anti-pattern": the bare accent bar claims about half the plate
//    (151 pt of the 400 pt card) and the headline wraps into four lines
//    instead of two — the reported bug.
// 6. Anti-pattern 2: `.layoutPriority(1)` placed *before* `.frame(maxWidth:
//    .infinity)` changes nothing; the card looks exactly like 5.
// 7. Anti-pattern 3: `.fixedSize()` on the card ignores the plate's proposal —
//    the row runs past the plate's edge and is clipped.

struct Task3_5Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.5 · Accent bar card",
            description: ExampleDescription(
                what: "An **article preview card** for a news feed — "
                    + "`ArticlePreviewCard(title:category:)` — with three "
                    + "parts: a 4 pt accent bar stretched to the card's height, "
                    + "the headline, and a category chip at intrinsic size. It "
                    + "is shown at the widths it meets in production — **280** "
                    + "(split-screen), **400** (iPhone), **800** (iPad) — where "
                    + "the bar must stay exactly 4 pt, the chip must stay whole "
                    + "on the trailing edge, and the headline must receive "
                    + "everything that is left.",
                principle: "An `HStack` does not split the proposal evenly, and "
                    + "it does not hand every child its ideal size either. It "
                    + "sorts the children by flexibility — least flexible "
                    + "first — and walks the flexible ones offering each "
                    + "`remaining / remainingCount`. A `Color`, a filled "
                    + "`Shape` or a `Spacer` is unbounded (0…∞) and accepts any "
                    + "share; a `Text` is bounded (0…ideal) and wraps when the "
                    + "share is narrower than its single-line width. So a "
                    + "`Color` bar left alone is offered half the remainder and "
                    + "takes it — measured 91 / 151 / 351 pt at 280 / 400 / "
                    + "800 — and the headline gets the same half and wraps. "
                    + "Pinning the bar with `.frame(width: 4)` and the chip "
                    + "with `.fixedSize(horizontal:)` removes both competitors: the "
                    + "headline is then the only flexible child and is offered "
                    + "the whole remainder — 298 pt of the 400 pt card.",
                solution: "`ArticlePreviewCard` pins the bar with "
                    + "`.frame(width: 4)` (the `Shape` fills the row's height on "
                    + "its own), fixes the chip with `.fixedSize(horizontal: true, "
                    + "vertical: false)`, and gives the headline "
                    + "`.frame(maxWidth: .infinity, alignment: .leading)` so it "
                    + "fills the remainder and parks the chip on the trailing "
                    + "edge. Nothing else is needed. `.layoutPriority(1)` is a "
                    + "measured no-op once both neighbours are inflexible "
                    + "(298 pt at 400 with and without): it is the tool for a "
                    + "neighbour that cannot be pinned — an unframed bar, a "
                    + "`Spacer` — and it must be the last layout modifier, "
                    + "because a `.frame(…)` applied after it takes over as the "
                    + "stack's child and drops the priority. `.fixedSize("
                    + "horizontal: false, vertical: true)` on the headline is "
                    + "redundant here too: a `Text` grows vertically on its own, "
                    + "and the modifier only changes anything under a finite "
                    + "height proposal. The showcase puts the card in 280 / 400 "
                    + "/ 800 pt fixtures inside a horizontal scroll, with a "
                    + "dashed guide on the headline's frame.",
                useCase: "Feed and list cards with a leading colour accent, a "
                    + "trailing metadata chip and a headline that must use every "
                    + "available point before wrapping — especially adaptive "
                    + "layouts that render the same card in a phone column, a "
                    + "split-screen pane and an iPad-wide grid.",
                antiPattern: "Three ways it breaks: a bare accent bar (no "
                    + "preferred width) takes about half the plate — 151 of "
                    + "400 pt — and the headline wraps into four lines instead "
                    + "of two; "
                    + "`.layoutPriority(1)` placed before `.frame(maxWidth: "
                    + ".infinity)` is swallowed by that frame, so the card looks "
                    + "exactly the same; `.fixedSize()` on the whole card "
                    + "ignores the parent's proposal and runs past the plate, "
                    + "clipped at its edge."
            )
        ) {
            ArticlePreviewShowcase()
        } antiPattern: {
            BrokenArticlePreviewCards()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_5Demo()
    }
}
