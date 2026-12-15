import SwiftUI

/// The task's three anti-patterns, one variant each:
///
/// 1. No `sizeThatFits(_:)` — a wide slot stretches the star to 112×44, while
///    `.fixedSize()` falls back to the shape default 10×10.
/// 2. Square `sizeThatFits(_:)`, but `path(in:)` scales the vertical axis
///    differently — the frame is square, the visible star is squished.
/// 3. Narrowing the filled star's frame to `fill × width` — the star shrinks
///    instead of a clip sweeping left-to-right across the full frame.
struct BrokenStarRating: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            explanationBanner

            variant("1 · No sizeThatFits — stretched by a wide slot; 10×10 under .fixedSize()") {
                HStack(alignment: .bottom, spacing: 18) {
                    fixture("112 × 44 → 112 × 44") {
                        UnmeasuredStarShape()
                            .fill(Color.yellow)
                            .frame(width: 112, height: 44)
                            .debugBounds()
                    }

                    fixture(".fixedSize() → 10 × 10") {
                        UnmeasuredStarShape()
                            .fill(Color.yellow)
                            .fixedSize()
                            .debugBounds(cornerRadius: 3)
                            .frame(width: 44, height: 44)
                            .background(
                                Color.secondary.opacity(0.08),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                    }
                }
            }

            variant("2 · Square layout, squished path — sizeThatFits says square, path scales y to 55%") {
                HStack(alignment: .center, spacing: 16) {
                    SquishedStarShape()
                        .fill(Color.yellow)
                        .frame(width: 68, height: 68)
                        .debugBounds(cornerRadius: 12)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Layout frame: 68 × 68")
                        Text("Drawn star: 68 × 37.4")
                            .foregroundStyle(.secondary)
                    }
                    .font(.footnote.monospaced())
                }
            }

            variant("3 · Fill shrinks the star — the whole star resizes instead of clipping left-to-right") {
                HStack(spacing: 22) {
                    shrinkingStar(fill: 0.5)
                    shrinkingStar(fill: 0.85)
                }
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Three ways the contract breaks: the shape accepts a stretched slot (1), reports a square but draws a distorted path (2), or shrinks the filled star instead of clipping a sweep across the full frame (3).")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func fixture<Content: View>(
        _ caption: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            content()

            Text(caption)
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
    }

    private func shrinkingStar(fill: Double) -> some View {
        VStack(spacing: 6) {
            ShrinkingRatingStar(fill: fill)
                .frame(width: 64, height: 64)

            Text("fill \(fill, format: .number.precision(.fractionLength(2)))")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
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

private extension View {
    func debugBounds(cornerRadius: CGFloat = 8) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    Color.secondary.opacity(0.5),
                    style: StrokeStyle(
                        lineWidth: 1,
                        dash: [3, 3]
                    )
                )
        }
    }
}

#Preview {
    ScrollView {
        BrokenStarRating()
            .padding()
    }
}
