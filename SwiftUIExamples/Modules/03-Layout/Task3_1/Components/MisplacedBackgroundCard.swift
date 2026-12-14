import SwiftUI

/// Bug 1: the plate is attached **before** the padding, so it is only as big as
/// the text. The padding then becomes empty space between the band and the
/// border.
///
/// The demo renders this card with `.fixedSize()` — with no width proposal the
/// plate collapses onto the text and the mistake is unmistakable, while the
/// correct card behaves the same way and still shows its padding.
struct MisplacedBackgroundCard: View {
    let quote: String
    let attribution: String

    var body: some View {
        QuoteCardText(quote: quote, attribution: attribution)
            .background { QuoteCardMetrics.plate }   // ← too early
            .padding(QuoteCardMetrics.padding)
            .clipShape(QuoteCardMetrics.shape)
            .overlay { QuoteCardMetrics.border }
    }
}

#Preview {
    MisplacedBackgroundCard(
        quote: "Less is more.",
        attribution: "Mies van der Rohe"
    )
    .fixedSize()
    .padding()
}
