import SwiftUI

/// Part A — delivery timeline. Both the outer stack and each day section use
/// the custom `.deliveryTimeline` alignment: day chips centre on the spine
/// through `defaultValue` while rows report their 24×24 node cell's centre
/// with `.alignmentGuide`. Content-sized rows let the widest timestamp set
/// the column width across nested sections.
struct DeliveryTimeline: View {
    let days: [TimelineDayGroup]
    let showsGuides: Bool

    @State private var spine: SpineGeometry?

    /// Node frames in the timeline coordinate space; the spine is drawn
    /// between the first and last node centres, behind the rows.
    struct NodeFramesKey: PreferenceKey {
        static let defaultValue: [CGRect] = []

        static func reduce(
            value: inout [CGRect],
            nextValue: () -> [CGRect]
        ) {
            value.append(contentsOf: nextValue())
        }
    }

    var body: some View {
        VStack(alignment: .deliveryTimeline, spacing: 16) {
            ForEach(days) { day in
                daySection(day)
            }
        }
        .coordinateSpace(name: "deliveryTimeline")
        .onPreferenceChange(NodeFramesKey.self) { frames in
            guard let newSpine = SpineGeometry(frames: frames) else { return }
            if spine == nil {
                spine = newSpine
            } else if spine != newSpine {
                // Keep the spine's slide in step with the rows' layout change.
                withAnimation(.snappy(duration: 0.35)) {
                    spine = newSpine
                }
            }
        }
        .background {
            if let spine {
                VerticalLine()
                    .stroke(
                        showsGuides
                            ? Color.accentColor.opacity(0.65)
                            : Color.secondary.opacity(0.28),
                        style: StrokeStyle(
                            lineWidth: showsGuides ? 1.5 : 2,
                            lineCap: .round,
                            dash: showsGuides ? [4, 3] : []
                        )
                    )
                    .frame(width: 8, height: max(spine.bottom - spine.top, 0))
                    .position(
                        x: spine.x,
                        y: (spine.top + spine.bottom) / 2
                    )
            }
        }
    }

    private func daySection(_ day: TimelineDayGroup) -> some View {
        VStack(alignment: .deliveryTimeline, spacing: 10) {
            // No explicit guide: `defaultValue` (the chip's centre) puts the
            // day chip on the spine.
            Text(day.title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.accentColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color(.systemBackground)))
                .overlay(
                    Capsule().strokeBorder(
                        Color.accentColor.opacity(0.25),
                        lineWidth: 0.75
                    )
                )
                .frameGuide(
                    showsGuides ? Color.accentColor.opacity(0.5) : .clear,
                    cornerRadius: 12,
                    dash: [3, 2]
                )

            ForEach(day.events) { event in
                TimelineEventRow(item: event, showsGuides: showsGuides)
            }
        }
    }

    private struct SpineGeometry: Equatable {
        let x: CGFloat
        let top: CGFloat
        let bottom: CGFloat

        init?(frames: [CGRect]) {
            guard
                let first = frames.min(by: { $0.minY < $1.minY }),
                let last = frames.max(by: { $0.minY < $1.minY })
            else {
                return nil
            }
            x = first.midX
            top = first.midY
            bottom = last.midY
        }
    }

    private struct VerticalLine: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.midX, y: 0))
                path.addLine(to: CGPoint(x: rect.midX, y: rect.height))
            }
        }
    }
}
