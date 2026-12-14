import SwiftUI

/// The task's four anti-patterns, one card each. Every card starts from the same
/// `QuoteCardText` and uses the same radius, padding and plate — the only
/// structural difference from `QuoteCard` is *one misplaced modifier*, so the
/// four bugs can be read off the screen instead of imagined. Two symptoms are
/// exaggerated to stay visible: the glyph (45%, moved onto the line) and the
/// line width (4 pt).
///
/// 1. `background` before `padding` — the plate stops at the text. Shown with
///    `.fixedSize()` so the collapse is unmistakable.
/// 2. `clipShape` before `background` — the plate escapes the rounded corner.
/// 3. The glyph in `.overlay` — it paints over the quote.
/// 4. `.stroke` instead of `.strokeBorder` — half the line lands outside the
///    plate.
struct BrokenQuoteCards: View {
    private static let quote = "Less is more."
    private static let attribution = "Mies van der Rohe"

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            explanationBanner

            variant("1 · Background before padding — the plate stops at the text") {
                MisplacedBackgroundCard(
                    quote: Self.quote,
                    attribution: Self.attribution
                )
                .fixedSize()
            }

            variant("2 · clipShape before background — the plate escapes the radius") {
                UnclippedPlateCard(
                    quote: Self.quote,
                    attribution: Self.attribution
                )
            }

            variant("3 · Glyph in overlay — it paints over the words (moved onto the text at 45%, so the mistake shows)") {
                OverlaidGlyphCard(
                    quote: Self.quote,
                    attribution: Self.attribution
                )
            }

            variant("4 · stroke instead of strokeBorder — half the line lands outside") {
                StrokedBorderCard(
                    quote: Self.quote,
                    attribution: Self.attribution
                )
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("One misplaced modifier per card — radius, padding and plate stay the same. The glyph and the outline are exaggerated so the bug shows.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func variant<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            content()
        }
    }
}

#Preview {
    ScrollView {
        BrokenQuoteCards()
            .padding()
    }
}
