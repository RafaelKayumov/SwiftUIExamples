import SwiftUI

/// The workshop's dashed measurement outline: draws a rounded dashed border
/// just inside a view's frame so you can see the size it actually received.
/// Tunable color, corner radius, line width and dash pattern — reused by the
/// offer tiles, title frames, spacer markers and change pulse.
///
///     title.frame(maxWidth: .infinity, alignment: .leading).frameGuide()
///     Color.clear.frame(width: 24, height: 20)
///         .frameGuide(.orange, cornerRadius: 5, dash: [3, 2])
extension View {
    func frameGuide(
        _ color: Color = .primary.opacity(0.28),
        cornerRadius: CGFloat = 5,
        lineWidth: CGFloat = 1,
        dash: [CGFloat] = [4, 3]
    ) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, dash: dash)
                )
        }
    }
}
