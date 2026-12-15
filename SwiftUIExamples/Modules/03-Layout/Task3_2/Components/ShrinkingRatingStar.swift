import SwiftUI

/// Anti-pattern 3: instead of clipping a full-frame rectangle left-to-right,
/// the filled star's own frame is narrowed to `fill × width`. Because
/// `StarShape` reports a square, narrowing the frame resizes the visible star
/// — at fill 0.5 the yellow star is just 32×32, not the left half of the
/// outline.
struct ShrinkingRatingStar: View {
    let fill: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                StarShape()
                    .stroke(
                        Color.secondary.opacity(0.55),
                        style: StrokeStyle(lineWidth: 1.5, lineJoin: .round)
                    )

                StarShape()
                    .fill(Color.yellow)
                    .frame(
                        width: proxy.size.width * CGFloat(fill.clamped(to: 0...1)),
                        height: proxy.size.height
                    )
            }
        }
    }
}
