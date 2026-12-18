import SwiftUI

/// Optional debug annotations that `.frameGuide` can draw on its outline.
enum DebugInfo {
    /// A capsule near the top edge showing the outlined view's measured size
    /// (placement is controlled by `DebugCapsulePosition`).
    case dimensions
}

/// Vertical placement of the debug capsule relative to the outlined view.
enum DebugCapsulePosition {
    /// The view's top edge passes through the capsule's vertical centre.
    case centeredOnTop
    /// Inside the outline, 2 pt below the top edge.
    case insideTop
}

/// The workshop's dashed measurement outline: draws a rounded dashed border
/// just inside a view's frame so you can see the size it actually received.
/// Tunable color, corner radius, line width and dash pattern — reused by the
/// offer tiles, title frames, spacer markers and change pulse.
///
///     title.frame(maxWidth: .infinity, alignment: .leading).frameGuide()
///     Color.clear.frame(width: 24, height: 20)
///         .frameGuide(.orange, cornerRadius: 5, dash: [3, 2])
///     tile.frameGuide(
///         debugInfo: [.dimensions],
///         capsulePosition: .insideTop
///     )
extension View {
    func frameGuide(
        _ color: Color = .primary.opacity(0.28),
        cornerRadius: CGFloat = 5,
        lineWidth: CGFloat = 1,
        dash: [CGFloat] = [4, 3],
        debugInfo: [DebugInfo] = [],
        capsulePosition: DebugCapsulePosition = .centeredOnTop
    ) -> some View {
        overlay {
            if debugInfo.isEmpty {
                outline(
                    color: color,
                    cornerRadius: cornerRadius,
                    lineWidth: lineWidth,
                    dash: dash
                )
            } else {
                GeometryReader { proxy in
                    outline(
                        color: color,
                        cornerRadius: cornerRadius,
                        lineWidth: lineWidth,
                        dash: dash
                    )
                    .overlay(alignment: .topLeading) {
                        debugOverlays(
                            size: proxy.size,
                            debugInfo: debugInfo,
                            color: color,
                            lineWidth: lineWidth,
                            dash: dash
                        )
                        .alignmentGuide(.top) { dimensions in
                            switch capsulePosition {
                            case .centeredOnTop:
                                return dimensions.height / 2
                            case .insideTop:
                                return -2
                            }
                        }
                        .alignmentGuide(.leading) {
                            -min(8, $0.width)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func debugOverlays(
        size: CGSize,
        debugInfo: [DebugInfo],
        color: Color,
        lineWidth: CGFloat,
        dash: [CGFloat]
    ) -> some View {
        if debugInfo.contains(.dimensions) {
            dimensionBadge(
                size,
                color: color,
                lineWidth: lineWidth,
                dash: dash
            )
        }
    }

    private func outline(
        color: Color,
        cornerRadius: CGFloat,
        lineWidth: CGFloat,
        dash: [CGFloat]
    ) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(
                color,
                style: StrokeStyle(lineWidth: lineWidth, dash: dash)
            )
    }

    /// Starts 8 pt in from the leading corner; the capsule background
    /// interrupts the dashed outline when centred on the top edge.
    private func dimensionBadge(
        _ size: CGSize,
        color: Color,
        lineWidth: CGFloat,
        dash: [CGFloat]
    ) -> some View {
        Text(
            "\(Int(size.width.rounded())) x \(Int(size.height.rounded()))"
        )
        .font(.caption2.monospacedDigit())
        .foregroundStyle(.primary)
        .padding(.horizontal, 5)
        .padding(.vertical, 1)
        .background(Capsule().fill(Color(.systemBackground)))
        .overlay(
            Capsule().stroke(
                color,
                style: StrokeStyle(
                    lineWidth: lineWidth,
                    dash: dash
                )
            )
        )
    }
}
