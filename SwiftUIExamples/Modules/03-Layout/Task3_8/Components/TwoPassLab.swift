import SwiftUI

extension Task3_8 {
    /// The book's two-pass bug, stacked as two lab cards.
    ///
    /// - **Fixed 200** (broken) — the grid (`[flexible(min: 60),
    ///   flexible(min: 120)]`, 10 pt column gap) sits in a fixed 200 pt frame.
    ///   The layout pass reports 225 pt (95 + 10 + 120), so the frame centres
    ///   that width at −12.5. The render pass recomputes from 225 pt and draws
    ///   107.5 + 10 + 120 = 237.5 pt — 6.25 pt right of centre.
    /// - **Fill 280** (correct) — the same grid fills a 280 pt container:
    ///   135 + 10 + 135 = 280 in both passes (above the 250 pt fit threshold).
    struct TwoPassLab: View {
        private let items = Array(MediaItem.mocks.prefix(2))
        private let columns = [
            GridItem(.flexible(minimum: 60), spacing: 10),
            GridItem(.flexible(minimum: 120))
        ]

        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                header
                fixedFrameCard
                fillCard
            }
        }

        private var header: some View {
            VStack(alignment: .leading, spacing: 6) {
                Text("Two-pass lab")
                    .font(.subheadline.weight(.semibold))
                Text(
                    "Unequal minimums (60 / 120 pt, 10 pt gap). The layout "
                        + "pass reports a width; the render pass recomputes "
                        + "columns from it."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }

        private var fixedFrameCard: some View {
            LabCard(
                status: .broken,
                title: "Fixed 200",
                detail: "225 → 237.5",
                caption: "Broken: the layout pass reports 225 pt "
                    + "(95 + 10 + 120) in a 200 pt frame and centres it at "
                    + "−12.5; the render pass recomputes from 225 pt and "
                    + "draws 107.5 + 10 + 120 = 237.5 pt — 6.25 pt right of "
                    + "the red centre line."
            ) {
                OutlinedStage(frameWidth: 200) {
                    grid
                }
                .overlay { centerLine }
                .frame(maxWidth: .infinity)
            }
        }

        private var fillCard: some View {
            LabCard(
                status: .correct,
                title: "Fill 280",
                detail: "135 + 10 + 135",
                caption: "Correct: 135 + 10 + 135 = 280 pt in both passes; "
                    + "the grid fills the frame — nothing overhangs or "
                    + "shifts."
            ) {
                OutlinedStage(frameWidth: 280) {
                    grid
                }
                .overlay { centerLine }
                .frame(maxWidth: .infinity)
            }
        }

        private var grid: some View {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(items) { item in
                    MediaItemView(item: item)
                        .frameGuide(
                            .clear,
                            cornerRadius: 8,
                            debugInfo: [.dimensions],
                            capsulePosition: .insideTop
                        )
                }
            }
        }

        private var centerLine: some View {
            Line(axis: .vertical)
                .stroke(
                    Color.red.opacity(0.55),
                    style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                )
                .frame(width: 1)
        }
    }
}
