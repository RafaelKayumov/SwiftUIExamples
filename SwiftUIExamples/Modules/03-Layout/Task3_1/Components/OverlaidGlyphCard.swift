import SwiftUI

/// Bug 3: the glyph is an `overlay`, so it is painted **above** the quote
/// instead of behind it — the decorative mark competes with the letters it is
/// supposed to sit under.
///
/// The glyph is drawn at 45% and moved down onto the first line (the good card
/// uses 15% and tucks it into the corner): above the text, the usual fade would
/// be invisible and the bug would look harmless.
struct OverlaidGlyphCard: View {
    let quote: String
    let attribution: String

    var body: some View {
        QuoteCardText(quote: quote, attribution: attribution)
            .padding(QuoteCardMetrics.padding)
            .background(Color(.systemGray6))
            .overlay(alignment: .topLeading) {       // ← above the text
                QuoteCardMetrics.strongGlyph
                    .offset(x: 20, y: 10)
            }
            .clipShape(QuoteCardMetrics.shape)
            .overlay { QuoteCardMetrics.border }
    }
}

#Preview {
    OverlaidGlyphCard(
        quote: "Less is more.",
        attribution: "Mies van der Rohe"
    )
    .padding()
}
