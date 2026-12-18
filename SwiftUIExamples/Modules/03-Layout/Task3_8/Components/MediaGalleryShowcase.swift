import SwiftUI

extension Task3_8 {
    /// Demo host for Task 3.8: a vertical width lab for the media gallery
    /// plus the book's two-pass lab.
    ///
    /// The width lab stacks the gallery at three proposals — 280 / 390 /
    /// 600 pt — under two column strategies. Every example is a `LabCard`
    /// (Correct / Broken badge, numbers and a caption explaining why) and
    /// wide stages keep their true size, scrolling horizontally inside the
    /// card. Red marks the enclosing frame, purple dashed the width the grid
    /// reports — both at their exact bounds.
    struct MediaGalleryShowcase: View {
        enum Strategy: String, CaseIterable, Identifiable {
            case twoFlexible = "Two flexible"
            case adaptive = "Adaptive"

            var id: Self { self }

            var blurb: String {
                switch self {
                case .twoFlexible:
                    "Two GridItem(.flexible(minimum: 140)) columns, 10 pt "
                        + "apart. They fill the proposal while both minimums "
                        + "fit; at 280 pt the minimums sum to 290 pt."
                case .adaptive:
                    "One GridItem(.adaptive(minimum: 140)) column picks its "
                        + "column count from the proposal: 1 at 280 pt, 2 at "
                        + "390 pt, 4 at 600 pt."
                }
            }

            var layout: MediaGallery.Layout {
                switch self {
                case .twoFlexible: .twoFlexible
                case .adaptive: .adaptive
                }
            }
        }

        private struct Context: Identifiable {
            let width: CGFloat
            let name: String
            let flexibleDetail: String
            let flexibleCaption: String
            let adaptiveDetail: String
            let adaptiveCaption: String
            let adaptiveColumns: Int

            var id: CGFloat { width }
        }

        @State private var strategy = Strategy.twoFlexible

        private let contexts = [
            Context(
                width: 280,
                name: "widget",
                flexibleDetail: "290 > 280",
                flexibleCaption: "Broken: 2 × 140 pt minimums + 10 pt gap "
                    + "need 290 pt, so the grid overhangs the 280 pt frame "
                    + "by 5 pt per side — columns stay 140 pt and symmetric "
                    + "(no shift).",
                adaptiveDetail: "1 × 280",
                adaptiveCaption: "Correct: the adaptive column drops to one "
                    + "280 pt column — fits the frame, nothing overhangs or "
                    + "shifts.",
                adaptiveColumns: 1
            ),
            Context(
                width: 390,
                name: "phone tab",
                flexibleDetail: "2 × 190",
                flexibleCaption: "Correct: two 190 pt columns fill the "
                    + "390 pt frame; layout and render passes agree.",
                adaptiveDetail: "2 × 190",
                adaptiveCaption: "Correct: two 190 pt columns fill the "
                    + "390 pt frame; layout and render passes agree.",
                adaptiveColumns: 2
            ),
            Context(
                width: 600,
                name: "detail + sidebar",
                flexibleDetail: "2 × 295",
                flexibleCaption: "Correct: two 295 pt columns fill the "
                    + "600 pt frame; layout and render passes agree.",
                adaptiveDetail: "4 × 142.5",
                adaptiveCaption: "Correct: four 142.5 pt columns fill the "
                    + "600 pt frame; layout and render passes agree.",
                adaptiveColumns: 4
            )
        ]

        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Media gallery")
                        .font(.headline)
                    Text(strategy.blurb)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    strategyPicker
                }

                legend

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(contexts) { context in
                        lane(context)
                    }
                }

                Divider()

                TwoPassLab()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }

        private var strategyPicker: some View {
            HStack(spacing: 6) {
                ForEach(Strategy.allCases) { option in
                    let isSelected = option == strategy
                    Button {
                        strategy = option
                    } label: {
                        Text(option.rawValue)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(
                                isSelected ? Color.white : Color.primary
                            )
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                isSelected
                                    ? Color.accentColor
                                    : Color(.secondarySystemBackground),
                                in: Capsule()
                            )
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .animation(.snappy(duration: 0.2), value: strategy)
                }
            }
        }

        private var legend: some View {
            HStack(spacing: 12) {
                legendItem(color: .red, dash: [], label: "frame")
                legendItem(
                    color: .purple,
                    dash: [6, 4],
                    label: "grid reported width"
                )
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }

        private func legendItem(
            color: Color,
            dash: [CGFloat],
            label: String
        ) -> some View {
            HStack(spacing: 4) {
                Line()
                    .stroke(
                        color,
                        style: StrokeStyle(lineWidth: 2, dash: dash)
                    )
                    .frame(width: 16, height: 2)
                Text(label)
            }
        }

        private func lane(_ context: Context) -> some View {
            let isAdaptive = strategy == .adaptive
            let isBroken = !isAdaptive && context.width < 290
            let detail = isAdaptive
                ? context.adaptiveDetail
                : context.flexibleDetail
            let explanation = isAdaptive
                ? context.adaptiveCaption
                : context.flexibleCaption
            let itemCount = isAdaptive ? context.adaptiveColumns : 2
            let caption = context.width > 280
                ? explanation + " Swipe the stage sideways for its full width."
                : explanation

            return LabCard(
                status: isBroken ? .broken : .correct,
                title: "\(Int(context.width)) pt · \(context.name)",
                detail: detail,
                caption: caption
            ) {
                ScrollView(.horizontal) {
                    OutlinedStage(frameWidth: context.width) {
                        MediaGallery(
                            items: Array(MediaItem.mocks.prefix(itemCount)),
                            layout: strategy.layout
                        )
                    }
                    .padding(.horizontal, 8)
                }
                .scrollIndicators(.visible)
            }
        }
    }
}
