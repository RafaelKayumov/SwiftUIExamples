import SwiftUI

/// The geometry every card variant shares. Keeping it here means the only
/// structural difference between the solution and the broken cards is *one
/// misplaced modifier* — the radius, the padding and the plate never drift.
enum QuoteCardMetrics {
    static let cornerRadius: CGFloat = 16
    static let padding: CGFloat = 20

    /// One shape for both the clip and the border, so the two paths coincide.
    static var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    /// Hairline border drawn *inside* the shape's path.
    static var border: some View {
        shape.strokeBorder(.gray.opacity(0.25), lineWidth: 1)
    }

    /// Opaque plate with the decorative glyph in the top-leading corner.
    static var plate: some View {
        ZStack(alignment: .topLeading) {
            Color(.systemGray6)

            glyph
                // Sits in the corner, slightly outside the plate: the clip cuts
                // its top, which is exactly what the layering proves.
                .offset(x: 4, y: -8)
        }
    }

    /// The faded glyph the plate draws behind the text.
    static var glyph: some View {
        Image(systemName: "quote.opening")
            .font(.system(size: 64))
            .foregroundStyle(.gray.opacity(0.15))
            .accessibilityHidden(true)
    }

    /// The same shape at 45% — the overlay card paints it *above* the text,
    /// where the usual 15% would be invisible and the bug would look harmless.
    static var strongGlyph: some View {
        Image(systemName: "quote.opening")
            .font(.system(size: 64))
            .foregroundStyle(.gray.opacity(0.45))
            .accessibilityHidden(true)
    }
}
