import SwiftUI

/// A “Daily quote” card: quote and attribution on an opaque light-gray plate,
/// a large decorative `quote.opening` glyph faded behind the text, clipped to a
/// continuous rounded rectangle, with a hairline border drawn inside the edge.
///
/// The chain is the lesson — each modifier wraps the previous view:
///
///     QuoteCardText
///     └─ .padding(20)                              space around the text
///        └─ .background { plate }                  fills that padded size
///           └─ .clipShape(shape)                  cuts the fill and the glyph
///              └─ .overlay { strokeBorder }       inside the same path
///
/// Padding sits *inside* the background, so the fill covers it; the glyph is a
/// background, so it paints under the text; the clip therefore catches both the
/// fill and the glyph; the border is the last layer, drawn inside the path.
struct QuoteCard: View {
    let quote: String
    let attribution: String

    var body: some View {
        QuoteCardText(quote: quote, attribution: attribution)
            .padding(QuoteCardMetrics.padding)
            .background { QuoteCardMetrics.plate }
            .clipShape(QuoteCardMetrics.shape)
            .overlay { QuoteCardMetrics.border }
    }
}

#Preview {
    VStack(spacing: 12) {
        QuoteCard(
            quote: "The best way to predict the future is to invent it.",
            attribution: "Alan Kay"
        )
        QuoteCard(
            quote: "Simple is better than complex.",
            attribution: "Tim Peters"
        )
    }
    .padding()
}
