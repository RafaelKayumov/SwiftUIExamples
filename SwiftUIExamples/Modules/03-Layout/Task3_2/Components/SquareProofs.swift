import SwiftUI

/// The layout proofs for `StarShape`: three contexts where a naive shape
/// would stretch or collapse, plus huge and tiny proposals. Each card states
/// the offered size and the square star that answered it; dashed frames mark
/// the slot (and, for `.fixedSize()`, the reported 44×44).
struct SquareProofs: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            contexts
            extremes
        }
    }

    // MARK: - Three contexts

    private var contexts: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                "Always square",
                subtitle: "Dashed frames mark the slot; the star reports min(width, height)."
            )

            HStack(alignment: .top, spacing: 8) {
                proofCard(
                    title: "HStack slot",
                    offer: "68 × 24",
                    result: "→ 24 × 24"
                ) {
                    RatingStar(fill: 1)
                        .frame(width: 68, height: 24, alignment: .leading)
                        .debugBounds()
                }

                proofCard(
                    title: "Tall card",
                    offer: "36 × 72",
                    result: "→ 36 × 36"
                ) {
                    tallCard
                }

                proofCard(
                    title: ".fixedSize()",
                    offer: "nil × nil",
                    result: "→ 44 × 44"
                ) {
                    RatingStar(fill: 1)
                        .fixedSize()
                        .debugBounds()
                }
            }
        }
    }

    private var tallCard: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [.teal, .indigo],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 52, height: 88)
            .overlay(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(
                        .white.opacity(0.4),
                        style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                    )
                    .frame(width: 36, height: 72)
                    .padding(8)
            }
            .overlay(alignment: .topLeading) {
                RatingStar(
                    fill: 1,
                    outlineColor: .white.opacity(0.45),
                    fillColor: .yellow,
                    lineWidth: 1
                )
                .padding(8)
            }
            .overlay(alignment: .bottomLeading) {
                Capsule()
                    .fill(.white.opacity(0.55))
                    .frame(width: 20, height: 4)
                    .padding(10)
            }
    }

    // MARK: - Extreme proposals

    private var extremes: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(
                "Extreme proposals",
                subtitle: "A wide offer and a tiny one both come back square."
            )

            HStack(alignment: .top, spacing: 8) {
                proofCard(
                    title: "Huge",
                    offer: "112 × 44",
                    result: "→ 44 × 44"
                ) {
                    RatingStar(fill: 1)
                        .frame(width: 112, height: 44, alignment: .leading)
                        .debugBounds()
                }

                proofCard(
                    title: "Tiny",
                    offer: "10 × 40",
                    result: "→ 10 × 10"
                ) {
                    RatingStar(fill: 1, lineWidth: 0.5)
                        .frame(width: 10, height: 40, alignment: .topLeading)
                        .debugBounds(cornerRadius: 4)
                }
            }
        }
    }

    // MARK: - Shared tile

    private func sectionHeader(
        _ title: String,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func proofCard<Content: View>(
        title: String,
        offer: String,
        result: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            content()
                .frame(maxWidth: .infinity, minHeight: 96, maxHeight: 96)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(offer)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.secondary)
                Text(result)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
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
        SquareProofs()
            .padding()
    }
}
