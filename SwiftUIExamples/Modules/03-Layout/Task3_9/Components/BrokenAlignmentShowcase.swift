import SwiftUI

/// The anti-pattern branch: five ways the two alignments break.
///
/// 1. **No shared axis.** `.alignmentGuide(.deliveryTimeline)` on the node is
///    ignored when the outer `VStack` uses `.center`; rows centre by width and
///    node centres zigzag.
/// 2. **Built-in `.trailing`.** The row `HStack` has its own `.trailing` guide
///    and stops the query, so rows align trailing edges and node x drifts with
///    each description width.
/// 3. **Fixed-width timestamp column.** `.frame(width: 88, alignment: .trailing)`
///    aligns the nodes until a long timestamp truncates.
/// 4. **Default `.firstTextBaseline`.** Without the icon override the symbol's
///    lower baseline anchor meets the title baseline, lifting the icon.
/// 5. **Override on the title.** Moving the title's baseline to its top shifts
///    the icon 12 pt above the title instead of aligning to its first line.
struct BrokenAlignmentShowcase: View {
    private enum NodeGuide {
        case deliveryTimeline
        case trailing
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            variant("1 · No shared axis — the node's .deliveryTimeline guide is ignored because the outer VStack uses .center; rows centre by width and node centres zigzag") {
                plate {
                    VStack(alignment: .center, spacing: 10) {
                        brokenRow(
                            time: "16:00",
                            title: "Estimated delivery",
                            detail: "Arriving by 18:00",
                            status: .upcoming,
                            guide: .deliveryTimeline
                        )
                        brokenRow(
                            time: "Earlier today, 12:40",
                            title: "Out for delivery",
                            detail: "Courier: Alex",
                            status: .current,
                            guide: .deliveryTimeline
                        )
                        brokenRow(
                            time: "09:15",
                            title: "Packed",
                            detail: "Done",
                            status: .done,
                            guide: .deliveryTimeline
                        )
                    }
                }
            }

            variant("2 · Built-in .trailing on the nested node — the row HStack stops the query, so rows align trailing edges and node x follows each description width") {
                plate {
                    VStack(alignment: .trailing, spacing: 10) {
                        brokenRow(
                            time: "16:00",
                            title: "Estimated delivery",
                            detail: "Arriving by 18:00",
                            status: .upcoming,
                            guide: .trailing
                        )
                        brokenRow(
                            time: "12:40",
                            title: "Out for delivery",
                            detail: "Courier: Alex",
                            status: .current,
                            guide: .trailing
                        )
                        brokenRow(
                            time: "09:15",
                            title: "Packed",
                            detail: "Done",
                            status: .done,
                            guide: .trailing
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }

            variant("3 · Fixed 88 pt timestamp column — .frame(width: 88, alignment: .trailing) aligns the nodes but truncates long timestamps") {
                plate {
                    VStack(alignment: .deliveryTimeline, spacing: 10) {
                        fixedRow(
                            time: "16:00",
                            title: "Estimated delivery",
                            detail: "Arriving by 18:00",
                            status: .upcoming
                        )
                        fixedRow(
                            time: "Yesterday, 18:40",
                            title: "Packed",
                            detail: "Left the warehouse",
                            status: .done
                        )
                        fixedRow(
                            time: "Earlier today, 12:40",
                            title: "Out for delivery",
                            detail: "Courier: Alex",
                            status: .current
                        )
                    }
                }
            }

            variant("4 · Default .firstTextBaseline — without the icon override, the symbol's own baseline anchor sits lower in its 24×24 frame, so the icon lands ~6–8 pt higher") {
                plate {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        featureIcon("bolt.fill", tint: .orange, centersBaseline: false)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Faster sync")
                                .font(.subheadline.weight(.semibold))
                                .frameGuide(
                                    .orange.opacity(0.4),
                                    cornerRadius: 4,
                                    dash: [3, 2]
                                )
                            Text("Changes arrive in seconds, even on a slow connection.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            variant("5 · Override on the title instead of the icon — .alignmentGuide(.firstTextBaseline) { $0[.top] } makes the title's top the row baseline, so the icon sits 12 pt above the title") {
                plate {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        featureIcon("map.fill", tint: .teal, centersBaseline: true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Offline maps")
                                .font(.subheadline.weight(.semibold))
                                .alignmentGuide(.firstTextBaseline) { $0[.top] }
                                .frameGuide(
                                    .orange.opacity(0.55),
                                    cornerRadius: 4,
                                    dash: [3, 2]
                                )
                            Text("Download a region and navigate without a signal.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Five ways the alignment breaks: a custom guide with no matching outer alignment is ignored and nodes zigzag (1); built-in .trailing stops at the row HStack and aligns row edges instead of nodes (2); a fixed-width timestamp column truncates long dates (3); the default .firstTextBaseline lifts the icon (4); overriding the title's baseline instead of the icon lifts the icon above the title (5). Orange dashed outlines mark the row, node, icon, timestamp or title frames involved.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func brokenRow(
        time: String,
        title: String,
        detail: String,
        status: TimelineEventItem.Status,
        guide: NodeGuide
    ) -> some View {
        HStack(spacing: 4) {
            Text(time)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            brokenNode(status, guide: guide)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.leading, 6)
        }
        .frameGuide(.orange.opacity(0.35), cornerRadius: 8, dash: [3, 2])
    }

    @ViewBuilder
    private func brokenNode(
        _ status: TimelineEventItem.Status,
        guide: NodeGuide
    ) -> some View {
        switch guide {
        case .deliveryTimeline:
            TimelineStatusDot(status: status)
                .frame(width: 24, height: 24)
                .alignmentGuide(.deliveryTimeline) { $0.width / 2 }
                .frameGuide(.orange, cornerRadius: 8, dash: [3, 2])
        case .trailing:
            TimelineStatusDot(status: status)
                .frame(width: 24, height: 24)
                .alignmentGuide(.trailing) { $0.width / 2 }
                .frameGuide(.orange, cornerRadius: 8, dash: [3, 2])
        }
    }

    private func fixedRow(
        time: String,
        title: String,
        detail: String,
        status: TimelineEventItem.Status
    ) -> some View {
        HStack(spacing: 4) {
            Text(time)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 88, alignment: .trailing)
                .frameGuide(.orange, cornerRadius: 4, dash: [3, 2])

            TimelineStatusDot(status: status)
                .frame(width: 24, height: 24)
                .alignmentGuide(.deliveryTimeline) { $0.width / 2 }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.leading, 6)
        }
    }

    private func featureIcon(
        _ symbol: String,
        tint: Color,
        centersBaseline: Bool
    ) -> some View {
        Image(systemName: symbol)
            .font(.title3)
            .foregroundStyle(tint)
            .frame(width: 24, height: 24)
            .modifier(
                BaselineOverride(
                    appliesCenter: centersBaseline
                )
            )
            .frameGuide(.orange, cornerRadius: 5, dash: [3, 2])
    }

    private struct BaselineOverride: ViewModifier {
        let appliesCenter: Bool

        @ViewBuilder
        func body(content: Content) -> some View {
            if appliesCenter {
                content.alignmentGuide(.firstTextBaseline) {
                    $0[VerticalAlignment.center]
                }
            } else {
                content
            }
        }
    }

    private func plate<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func variant<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            content()
        }
    }
}
