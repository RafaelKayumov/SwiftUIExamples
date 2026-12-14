import SwiftUI

// MARK: - Task 3.1 — Quote card with a background glyph and an inner border
//
// A "Daily quote" card for a reading app: a light gray rounded rectangle with
// a quote and its attribution, a large decorative `quote.opening` glyph faded
// behind the text, and a subtle border that follows the corner radius.
//
// The point is the *order of the modifier chain*: each modifier wraps the
// previous view in a new layer, so placement decides which size a layer sees
// and what it may paint outside the clip. Chain, drawn inside out:
//
//   QuoteCardText (quote + attribution)
//   └─ .padding(20)                                 space around the text
//      └─ .background { Color + glyph }             fills the padded size
//         └─ .clipShape(RoundedRectangle(16, .continuous))
//            └─ .overlay { .strokeBorder(…) }        inside the same path
//
// Verify in Xcode:
// 1. The card spans the full width offered by the parent; its height is driven
//    by the text, and a short quote still keeps the full 20 pt padding.
// 2. A multi-line quote wraps and is never truncated; the attribution stays
//    callout/secondary underneath it.
// 3. The glyph sits in the top-leading corner, faded, and is **cut** by the
//    16 pt continuous radius — proof that the clip catches the background
//    layer, not just the text.
// 4. Border and plate share one path: the outline is drawn inside it, so the
//    radius matches the fill and nothing leaks past the plate's edge.
// 5. Switch to "Anti-pattern": four cards, one misplaced modifier each — the
//    plate stops at the text (`background` before `padding`, shown with
//    `.fixedSize()`), the plate escapes the radius (`clipShape` before
//    `background`), the glyph paints over the quote (`.overlay`), and half the
//    border lands outside the plate (`.stroke`). That branch exaggerates two
//    symptoms so they are visible: the glyph at 45% and the line at 4 pt.

struct Task3_1Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.1 · Quote card",
            description: ExampleDescription(
                what: "A **Daily quote** card: a light gray rounded rectangle "
                    + "showing a quote and its attribution, a large "
                    + "`quote.opening` glyph faded to 15% gray behind the text, "
                    + "and a subtle inner border that follows the corner radius. "
                    + "The card stretches to the width it is offered and takes "
                    + "its height from the content.",
                principle: "A modifier **wraps** the previous view in a new "
                    + "layer, so the chain's order decides layout: `.padding` "
                    + "proposes a smaller size to what it wraps and adds space "
                    + "outside it; `.background` and `.overlay` adopt the size "
                    + "of the view they wrap and do not change it; "
                    + "`.clipShape` clips everything wrapped so far. Layout runs "
                    + "outside-in, so moving one modifier changes both the size "
                    + "it sees and whether it can paint outside the clip.",
                solution: "One chain, inside out: `QuoteCardText` (quote + "
                    + "attribution, `.fixedSize(horizontal: false, vertical: "
                    + "true)` on the quote) → `.padding(20)` → `.background` "
                    + "with a `ZStack(alignment: .topLeading)` of "
                    + "`Color(.systemGray6)` and the 64 pt offset glyph → "
                    + "`.clipShape(RoundedRectangle(cornerRadius: 16, style: "
                    + ".continuous))` → `.overlay` with the same shape and "
                    + "`.strokeBorder`. Padding sits inside the background so "
                    + "the fill covers the padding; the glyph is a *background*, "
                    + "so it paints under the text; the clip catches both; the "
                    + "border is drawn on top and inside the edge.",
                useCase: "Content cards with decorative background art — quote "
                    + "cards, promo tiles, sticker or album art — where the "
                    + "chrome must stay inside the corner radius and the border "
                    + "must not grow the card's size.",
                antiPattern: "The same card with one misplaced modifier per "
                    + "variant: `.background` before `.padding`, so the plate "
                    + "stops at the text (shown with `.fixedSize()`, where the "
                    + "collapse is unmistakable); `.clipShape` before "
                    + "`.background`, so the fill keeps square corners and runs "
                    + "past the radius; the glyph in `.overlay`, so it paints "
                    + "over the quote; and `.stroke` instead of "
                    + "`.strokeBorder`, so half the line falls outside the path "
                    + "and the outline drifts off the plate. That branch "
                    + "exaggerates the glyph (45%) and the line (4 pt) so both "
                    + "symptoms are visible."
            )
        ) {
            QuoteCard(
                quote: "The best way to predict the future is to invent it.",
                attribution: "Alan Kay"
            )
        } antiPattern: {
            BrokenQuoteCards()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_1Demo()
    }
}
