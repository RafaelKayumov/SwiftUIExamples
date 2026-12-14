import SwiftUI

/// Bug 4: `stroke` centres the line on the path, so half of it is painted
/// outside the plate — the outline drifts off the clipped fill and its corners
/// stop matching the radius. `strokeBorder` would inset the line instead.
///
/// The line is 4 pt wide here (the real border is 1 pt) so the spill is visible
/// at a glance; the other cards keep the hairline.
struct StrokedBorderCard: View {
    let quote: String
    let attribution: String

    var body: some View {
        QuoteCardText(quote: quote, attribution: attribution)
            .padding(QuoteCardMetrics.padding)
            .background { QuoteCardMetrics.plate }
            .clipShape(QuoteCardMetrics.shape)
            .overlay {                               // ← stroke, not strokeBorder
                QuoteCardMetrics.shape
                    .stroke(.gray.opacity(0.35), lineWidth: 4)
            }
    }
}

#Preview {
    StrokedBorderCard(
        quote: "Less is more.",
        attribution: "Mies van der Rohe"
    )
    .padding()
}
