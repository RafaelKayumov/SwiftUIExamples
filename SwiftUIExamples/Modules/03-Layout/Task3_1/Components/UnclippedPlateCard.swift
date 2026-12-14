import SwiftUI

/// Bug 2: the clip comes **before** the plate exists, so it clips the text and
/// nothing else — the gray rectangle is painted afterwards and keeps its square
/// corners, running past the rounded border.
struct UnclippedPlateCard: View {
    let quote: String
    let attribution: String

    var body: some View {
        QuoteCardText(quote: quote, attribution: attribution)
            .padding(QuoteCardMetrics.padding)
            .clipShape(QuoteCardMetrics.shape)       // ← nothing to clip yet
            .background { QuoteCardMetrics.plate }
            .overlay { QuoteCardMetrics.border }
    }
}

#Preview {
    UnclippedPlateCard(
        quote: "Less is more.",
        attribution: "Mies van der Rohe"
    )
    .padding()
}
