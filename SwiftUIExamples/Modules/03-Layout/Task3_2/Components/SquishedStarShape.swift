import SwiftUI

/// Anti-pattern 2: `sizeThatFits(_:)` reports a square, so the layout frame
/// really is square — but `path(in:)` scales the vertical axis to 55% of the
/// horizontal one. Reported size and drawn path disagree: the frame looks
/// right while the visible star is squished.
struct SquishedStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height)
        let offsetX = (rect.width - size) / 2 + rect.minX
        let offsetY = (rect.height - size) / 2 + rect.minY
        let centerY = offsetY + size * 0.5
        let verticalScale: CGFloat = 0.55

        let points = StarShape.unitPoints.map {
            CGPoint(
                x: offsetX + $0.x * size,
                y: centerY + ($0.y - 0.5) * size * verticalScale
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
