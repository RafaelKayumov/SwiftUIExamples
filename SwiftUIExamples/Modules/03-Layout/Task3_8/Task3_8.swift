import SwiftUI

// MARK: - Task 3.8 — Media gallery grid with predictable column widths
//
// A two-column media gallery built on `LazyVGrid`. The width lab stacks
// `MediaGallery` at three proposals — 280 (widget), 390 (phone tab) and 600
// (detail + sidebar) — under two column strategies: two
// `flexible(minimum: 140)` columns (which fit at 390 / 600 but need 290 pt
// at 280) and `adaptive(minimum: 140)` (1 / 2 / 4 columns). Every example is
// a card marked Correct or Broken with the numbers and a caption explaining
// why; wide stages keep their true size and scroll sideways inside the card.
// Red marks the enclosing frame, purple dashed the width the grid reports —
// both at their exact bounds, purple drawn on top so both stay visible where
// the rings coincide.
//
// The two-pass lab shows the book's bug: a 200 pt frame around a grid with
// unequal minimums (60 / 120 pt, 10 pt gap). The layout pass reports 225 pt
// (95 + 10 + 120), so the frame centres it at −12.5; the render pass
// recomputes from 225 pt and draws 237.5 pt (107.5 + 10 + 120) — 6.25 pt
// right of centre. The same grid filling 280 pt splits 135 / 135 in both
// passes and coincides with its frame. Tile dimension badges come from
// `frameGuide(debugInfo:capsulePosition:)` with `capsulePosition: .insideTop`.
//
// Verify in Xcode:
// 1. "Two flexible": the 390 and 600 cards are marked Correct — 2 × 190 and
//    2 × 295 pt columns; the purple dashed grid ring sits on the red frame
//    ring (red shows through the dash gaps). 280 is marked Broken
//    (290 > 280): purple 290 pt surrounds red 280 pt — a symmetric 5 pt
//    overhang per side, columns stay 140 pt and symmetric (no shift).
// 2. Every card explains its verdict: Broken says the minimums need 290 pt;
//    Correct says the columns fill the frame and both passes agree. 390 and
//    600 grow wider than the card and scroll sideways at true size ("Swipe
//    the stage sideways for its full width").
// 3. Switch to "Adaptive": every card is Correct — 280 → 1 × 280, 390 →
//    2 × 190, 600 → 4 × 142.5; rings coincide in every card.
// 4. Two-pass lab "Fixed 200" is marked Broken: tiles report 108 × 120 and
//    120 × 120; purple 225 pt surrounds red 200 pt, the second column runs
//    past both, and the content sits 6.25 pt right of the red centre line.
// 5. Two-pass lab "Fill 280" is marked Correct: two 135 pt columns; purple
//    dashes sit on the red ring, centred.
// 6. All examples stack vertically; nothing is scaled down.

struct Task3_8Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.8 · Media gallery grid",
            description: ExampleDescription(
                what: "A two-column **media gallery** built on `LazyVGrid`. "
                    + "The **width lab** stacks it at three proposed widths "
                    + "— **280 pt** (widget), **390 pt** (phone tab) and "
                    + "**600 pt** (detail + sidebar) — switching between "
                    + "**Two flexible** (`GridItem(.flexible(minimum: 140))` "
                    + "× 2, 10 pt gap) and **Adaptive** "
                    + "(`GridItem(.adaptive(minimum: 140))`, which picks the "
                    + "column count). Red outlines the enclosing frame, "
                    + "purple dashed the width the grid reports — both at "
                    + "their exact bounds; every example is a card marked "
                    + "**Correct** or **Broken** with the numbers and a "
                    + "caption explaining why. Wide stages keep their true "
                    + "size and scroll sideways, and every tile shows its "
                    + "width × height inside its top edge. The "
                    + "**two-pass lab** isolates the book's bug: unequal "
                    + "minimums (60 / 120 pt) inside a fixed 200 pt frame "
                    + "versus the same grid filling a 280 pt container.",
                principle: "A `LazyVGrid` computes column widths from its "
                    + "column definitions alone and does it **twice**. The "
                    + "layout pass shares the proposal among columns (equal "
                    + "splits for `flexible`, clamped to minimum / maximum) "
                    + "and reports their sum; the render pass then recomputes "
                    + "the columns starting from that **reported width**. "
                    + "When clamping makes the reported width larger than "
                    + "the proposal, the second pass can land on a different "
                    + "total: the parent placed the grid by the first width "
                    + "while the grid draws at the second. Equal flexible "
                    + "columns always agree between passes — the shift needs "
                    + "asymmetric minimums, while an over-constrained equal "
                    + "pair only overhangs symmetrically.",
                solution: "`MediaGallery(items:layout:)` wraps a `LazyVGrid` "
                    + "with a 10 pt column gap (on `GridItem(spacing:)`; "
                    + "`LazyVGrid(spacing:)` sets the gap between rows) and "
                    + "10 pt row spacing. `twoFlexible` uses two "
                    + "`flexible(minimum: 140)` columns: at 390 and 600 pt "
                    + "they split into 190 pt and 295 pt columns and fill "
                    + "the proposal; at 280 pt their 140 pt minimums need "
                    + "290 pt, so the grid reports 290 and overhangs the "
                    + "frame symmetrically by 5 pt per side. `adaptive` "
                    + "packs columns from the proposal instead — 1 at 280 "
                    + "pt, 2 at 390 pt, 4 at 600 pt — so every context fits. "
                    + "Each example is a vertical `LabCard` (Correct / "
                    + "Broken badge, numbers, explanation); `OutlinedStage` "
                    + "measures the size the grid reports and draws the red "
                    + "frame ring and the purple dashed grid ring at their "
                    + "true bounds, purple on top. Wide stages (390 / 600) "
                    + "keep their true size and scroll sideways inside the "
                    + "card. `TwoPassLab` runs the "
                    + "book's configuration: "
                    + "`[flexible(minimum: 60), flexible(minimum: 120)]` "
                    + "with a 10 pt gap (fit threshold 250 pt). In a fixed "
                    + "200 pt frame it reports 225 pt (95 + 10 + 120), is "
                    + "centred at −12.5, then recomputes from 225 pt and "
                    + "draws 237.5 pt (107.5 + 10 + 120) — 6.25 pt right of "
                    + "centre. In a 280 pt container it splits 135 / 135 in "
                    + "both passes and coincides with the frame. Tile "
                    + "dimension badges come from "
                    + "`frameGuide(debugInfo:capsulePosition:)` with "
                    + "`.insideTop`, 2 pt below each tile's top edge.",
                useCase: "Photo and media grids in widget previews, tab "
                    + "screens, detail panes and iPad split views — anywhere "
                    + "the same gallery receives very different proposed "
                    + "widths. Prefer `adaptive(minimum:)` when the column "
                    + "count may vary; keep fixed `flexible` columns only "
                    + "where the container can guarantee the minimums fit.",
                antiPattern: "Putting a grid with unequal column minimums "
                    + "inside a narrow fixed `.frame(width:)`: the layout "
                    + "pass reports a width larger than the proposal (225 "
                    + "in 200), the parent centres that reported width, and "
                    + "the render pass redraws wider (237.5) — the grid "
                    + "looks off-centre. An equal pair does not shift; when "
                    + "its minimums exceed the container (2 × 140 + 10 = "
                    + "290 in 280) it overhangs both edges symmetrically. "
                    + "Do not patch the offset with `.offset` or padding — "
                    + "give the grid a proposal wide enough for its "
                    + "minimums, or switch to `.adaptive(minimum:)` when the "
                    + "column count can vary."
            )
        ) {
            Task3_8.MediaGalleryShowcase()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_8Demo()
    }
}

enum Task3_8 {
}
