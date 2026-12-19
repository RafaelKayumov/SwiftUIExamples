import SwiftUI

/// One timeline row. It sizes to its content — no `Spacer` or flexible width
/// — so the outer stack can shift each row until the node cells line up on
/// the shared `.deliveryTimeline` spine.
struct TimelineEventRow: View {
    let item: TimelineEventItem
    let showsGuides: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text(item.time)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            TimelineStatusDot(status: item.status)
                .frame(width: 24, height: 24)
                .alignmentGuide(.deliveryTimeline) { $0.width / 2 }
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: DeliveryTimeline.NodeFramesKey.self,
                            value: [
                                proxy.frame(in: .named("deliveryTimeline"))
                            ]
                        )
                    }
                }
                .frameGuide(
                    showsGuides ? Color.accentColor.opacity(0.7) : .clear,
                    cornerRadius: 8,
                    dash: [3, 2]
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.subheadline.weight(.medium))
                Text(item.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.leading, 6)
        }
    }
}
