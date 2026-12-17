import SwiftUI

/// The anti-pattern branch: branching on a `GeometryReader` proxy width
/// instead of letting `ViewThatFits` choose the layout.
///
/// 1. **Bounded dashboard card.** The reader accepts all the height the
///    `VStack` leaves after the body, so the header card stretches to fill the
///    reader's slot and the dashboard body is pushed to the bottom edge.
/// 2. **Vertical `ScrollView`.** With a `nil` height proposal the reader falls
///    back to a 10 pt ideal height: the header renders out of a 10 pt slot
///    and the next section overlaps it.
struct BrokenGeometryReaderHeader: View {
    private let userName = "Alice"
    private let subtitle = "3 new messages, 2 tasks due, 1 meeting today"

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            variant("1 · GeometryReader in a bounded dashboard card — it takes the remaining height, stretches the header card and pushes the body to the bottom") {
                plate {
                    VStack(alignment: .leading, spacing: 12) {
                        geometryHeader
                        dashboardBody
                    }
                    .frame(height: 230, alignment: .top)
                }
            }

            variant("2 · GeometryReader inside the vertical ScrollView — height proposal is nil, so the reader collapses to 10 pt and the body overlaps the header") {
                plate {
                    VStack(alignment: .leading, spacing: 12) {
                        geometryHeader
                        dashboardBody
                    }
                }
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Measuring width with a GeometryReader distorts height: in a bounded card the reader takes the remaining height and stretches the header card, pushing the body to the bottom (1); where the height proposal is nil (a vertical ScrollView), it falls back to a 10 pt ideal height and the header spills over the next section (2). ViewThatFits chooses a layout without entering the layout system.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private var geometryHeader: some View {
        GeometryReader { proxy in
            if proxy.size.width > 500 {
                layout(.wide)
            } else if proxy.size.width > 320 {
                layout(.medium)
            } else {
                layout(.narrow)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .frameGuide(.orange, cornerRadius: 18, dash: [5, 4])
    }

    private func layout(_ mode: DashboardHeaderLayout.Mode) -> some View {
        DashboardHeaderLayout(
            mode: mode,
            userName: userName,
            subtitle: subtitle,
            action: {}
        )
    }

    private var dashboardBody: some View {
        HStack(spacing: 10) {
            stat("Unread", value: "3", icon: "envelope.badge", tint: .blue)
            stat("Tasks", value: "2", icon: "checklist", tint: .orange)
        }
        .frame(height: 56)
    }

    private func stat(
        _ title: String,
        value: String,
        icon: String,
        tint: Color
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(tint)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline.monospacedDigit())
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.systemBackground))
        )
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

#Preview {
    ScrollView {
        BrokenGeometryReaderHeader()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
