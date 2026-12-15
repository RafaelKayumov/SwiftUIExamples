import SwiftUI

// MARK: - Task 3.2 — Star rating that never stretches into an ellipse
//
// A product-reviews screen shows a 5-pointed star next to a rating. Design
// wants the star to stay square in every context: a narrow HStack slot beside
// the rating, a tall card corner, and `.fixedSize()`.
//
// The point is that a shape's reported size and its drawn path must agree:
// `sizeThatFits(_:)` decides the frame, `path(in:)` draws the star inside it.
// Override `sizeThatFits(_:)` to report a square of side `min(width, height)`,
// replacing unspecified dimensions with 44×44 before taking the minimum, and
// draw the star inside that same square rect. `RatingStar(fill:)` clips a
// leading-width fill rectangle to the star and strokes the outline on top.
//
// Verify in Xcode:
// 1. Drag the slider in the review card: the fill sweeps left-to-right across
//    the full star frame, the rating readout follows (0.0 → 5.0), and both
//    endpoints clamp cleanly.
// 2. "Always square" tiles: the dashed offers — 68×24 HStack slot, 36×72 tall
//    card corner, and nil×nil `.fixedSize()` — all wrap a square star
//    (24×24, 36×36, 44×44).
// 3. "Extreme proposals": 112×44 → 44×44 and 10×40 → 10×10; both stars stay
//    square inside the dashed offer.
// 4. Compare the star's tips with the dashed frame: the path fills the square
//    it reported, not the full non-square offer, so no context distorts the
//    5-pointed star.
// 5. Switch to "Anti-pattern": three broken stars — an unmeasured shape
//    stretched by a wide slot and collapsed to 10×10 under `.fixedSize()`, a
//    square layout with a squished path, and a fill that shrinks the star
//    instead of clipping it.

struct Task3_2Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.2 · Square star rating",
            description: ExampleDescription(
                what: "A product-reviews **star rating**: a custom "
                    + "`StarShape` (5-pointed star) and a `RatingStar(fill:)` — "
                    + "an outlined star whose fill sweeps left-to-right. A "
                    + "review card drives the fill with a slider; below it, the "
                    + "star is shown in the contexts that break a naive shape: "
                    + "a narrow `HStack` slot, a tall card corner, and "
                    + "`.fixedSize()`, plus a huge and a tiny proposal.",
                principle: "A `Shape` is a leaf view that accepts whatever "
                    + "size the parent proposes: without `sizeThatFits(_:)` it "
                    + "stretches into a wide slot and under `.fixedSize()` "
                    + "falls back to 10×10. Overriding `sizeThatFits(_:)` (a "
                    + "`Shape` requirement, not a `View` one) lets the shape "
                    + "report its own size — here a square of side "
                    + "`min(width, height)` with 44×44 for unspecified "
                    + "dimensions — while `path(in:)` draws into that same "
                    + "rect. The reported size and the drawn path must agree.",
                solution: "`StarShape` draws ten vertices around the rect's "
                    + "center using the shorter side and returns a square from "
                    + "`sizeThatFits(_:)`, replacing unspecified dimensions "
                    + "with 44×44. `RatingStar(fill:)` lays out a clear "
                    + "`StarShape`, overlays a rectangle whose width is the "
                    + "clamped `fill × width` of the star, clips it to "
                    + "`StarShape`, then strokes the outline on top. The fill "
                    + "is clipped across the full star frame rather than by "
                    + "shrinking the star. `StarRatingShowcase` pairs an "
                    + "interactive review card with dashed offer frames that "
                    + "prove the three contexts and the extreme proposals.",
                useCase: "Fractional star ratings and icon-like shapes that "
                    + "must keep their aspect ratio inside flexible slots — "
                    + "review rows, rating badges, media cards, toolbars.",
                antiPattern: "Forgetting `sizeThatFits(_:)`: the shape takes "
                    + "the proposed size, stretches into a wide star in an "
                    + "`HStack`, and collapses to 10×10 under `.fixedSize()`. "
                    + "Or reporting a square from `sizeThatFits(_:)` while "
                    + "`path(in:)` scales the star differently, so the layout "
                    + "frame is square but the visible star is squished. A "
                    + "related trap: shrinking the filled star's own frame to "
                    + "`fill × width` resizes the star instead of sweeping a "
                    + "clip across its full frame."
            )
        ) {
            StarRatingShowcase()
        } antiPattern: {
            BrokenStarRating()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_2Demo()
    }
}
