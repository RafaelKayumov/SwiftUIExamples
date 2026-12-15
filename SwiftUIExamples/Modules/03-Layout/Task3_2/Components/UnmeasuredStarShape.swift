import SwiftUI

/// Anti-pattern 1: a shape with no `sizeThatFits(_:)` override that scales its
/// points by the full rect. It accepts whatever the slot proposes, so a wide
/// offer stretches the star horizontally, while `.fixedSize()` gets the
/// default 10×10 fallback.
struct UnmeasuredStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let points = StarShape.unitPoints.map {
            CGPoint(
                x: rect.minX + $0.x * rect.width,
                y: rect.minY + $0.y * rect.height
            )
        }

        return Path { path in
            path.addLines(points)
            path.closeSubpath()
        }
    }
}
