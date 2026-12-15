import SwiftUI

/// A five-pointed star that reports and draws a square in every context.
///
/// `path(in:)` is written defensively: it centers the star in the shorter side
/// of the rect, so even a forced non-square frame cannot distort the star.
/// `sizeThatFits(_:)` is the other half of the contract — it reports a square
/// of side `min(width, height)`, using 44×44 for unspecified dimensions so
/// `.fixedSize()` gets a sensible default instead of the 10×10 shape fallback.
struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height)
        let offsetX = (rect.width - size) / 2 + rect.minX
        let offsetY = (rect.height - size) / 2 + rect.minY

        let points = Self.unitPoints.map {
            CGPoint(
                x: offsetX + $0.x * size,
                y: offsetY + $0.y * size
            )
        }

        return Path { path in
            path.addLines(points)
            path.closeSubpath()
        }
    }

    nonisolated func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize {
        let normalizedSize = proposal.replacingUnspecifiedDimensions(
            by: CGSize(width: 44, height: 44)
        )
        let minSide = min(
            normalizedSize.width,
            normalizedSize.height
        )

        return CGSize(
            width: minSide,
            height: minSide
        )
    }
}

extension StarShape {
    /// Ten vertices of the star inside the unit square: outer points at
    /// `0, 2, 4, 6, 8` and inner points in between.
    static let unitPoints: [CGPoint] = [
        CGPoint(x: 0.500, y: 0.000),
        CGPoint(x: 0.618, y: 0.382),
        CGPoint(x: 1.000, y: 0.382),
        CGPoint(x: 0.691, y: 0.618),
        CGPoint(x: 0.809, y: 1.000),
        CGPoint(x: 0.500, y: 0.764),
        CGPoint(x: 0.191, y: 1.000),
        CGPoint(x: 0.309, y: 0.618),
        CGPoint(x: 0.000, y: 0.382),
        CGPoint(x: 0.382, y: 0.382)
    ]
}
