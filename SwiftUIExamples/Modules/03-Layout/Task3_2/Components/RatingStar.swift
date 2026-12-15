import SwiftUI

/// An outlined star with a fill that sweeps left-to-right up to `fill`.
///
/// The shape's layout comes from `StarShape` (square, thanks to
/// `sizeThatFits`). A full-size rectangle paints the fill, the star shape
/// clips it, and the outline is drawn on top so the unfilled part stays
/// readable. Narrowing the rectangle — not the star's own frame — is what
/// makes the fill a left-to-right sweep across the full star.
struct RatingStar: View {
    let fill: Double
    var outlineColor: Color = .secondary.opacity(0.55)
    var fillColor: Color = .yellow
    var lineWidth: CGFloat = 1.5

    private var clampedFill: CGFloat {
        CGFloat(fill.clamped(to: 0...1))
    }

    var body: some View {
        StarShape()
            .fill(Color.clear)
            .overlay {
                GeometryReader { proxy in
                    Rectangle()
                        .fill(fillColor)
                        .frame(
                            width: proxy.size.width * clampedFill,
                            height: proxy.size.height,
                            alignment: .leading
                        )
                }
            }
            .clipShape(StarShape())
            .overlay {
                StarShape()
                    .stroke(
                        outlineColor,
                        style: StrokeStyle(
                            lineWidth: lineWidth,
                            lineJoin: .round
                        )
                    )
            }
    }
}

#Preview {
    HStack(spacing: 12) {
        ForEach([0.0, 0.25, 0.75, 1.0], id: \.self) { fill in
            RatingStar(fill: fill)
                .frame(width: 48, height: 48)
        }
    }
    .padding()
}
