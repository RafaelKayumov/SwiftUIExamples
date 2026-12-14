import SwiftUI

/// The quote and its attribution, sized the way a card expects them: the text
/// block claims the full proposed width and left-aligns inside it. Every card
/// variant starts from this view, so the chrome is the only thing that changes.
struct QuoteCardText: View {
    let quote: String
    let attribution: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(quote)
                .font(.title3)
                .lineSpacing(4)
                .foregroundStyle(.primary)
                // Let a multi-line quote keep its full height instead of being
                // squeezed by a vertical proposal.
                .fixedSize(horizontal: false, vertical: true)

            Text("— \(attribution)")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
