import SwiftUI

/// Demo host for the three width-adaptive strategies. The strategy pills
/// switch which implementation draws the header; the width lab shows it at
/// the task's three widths — 600 / 400 / 280 pt — at true size in a horizontal
/// scroll so the wide lane is not squeezed into a phone column. The vertical
/// scroll is `ExampleContainer`'s own `ScrollView` (no nested vertical
/// scroll), so the header keeps its content-driven height inside it.
struct DashboardHeaderShowcase: View {
    private enum Strategy: String, CaseIterable, Identifiable {
        case viewThatFits = "ViewThatFits"
        case geometryReader = "Geometry"
        case onGeometryChange = "onGeometryChange"

        var id: Self { self }

        var blurb: String {
            switch self {
            case .viewThatFits:
                "Declarative: picks the first layout whose ideal width "
                    + "fits the proposal."
            case .geometryReader:
                "Measured: GeometryReader in the background reports width, "
                    + "onChange flips the mode at 500 / 320 pt."
            case .onGeometryChange:
                "Modern: onGeometryChange observes width outside layout, "
                    + "with no GeometryReader in the hierarchy."
            }
        }
    }

    @State private var strategy = Strategy.viewThatFits
    @State private var addTaps = 0

    private let userName = "Alice"
    private let subtitle = "3 new messages, 2 tasks due, 1 meeting today"

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            strategyPicker
            widthLab

            if addTaps > 0 {
                Text("Add tapped \(addTaps)×")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Dashboard header")
                .font(.headline)
            Text(strategy.blurb)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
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

    private var widthLab: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 16) {
                lane(width: 280, context: "split view / widget", layout: "narrow")
                lane(width: 400, context: "iPhone", layout: "medium")
                lane(width: 600, context: "iPad / landscape", layout: "wide")
            }
            .padding(.vertical, 2)
        }
    }

    private func lane(
        width: CGFloat,
        context: String,
        layout: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Text("\(Int(width)) pt")
                    .font(.caption2.weight(.semibold).monospaced())
                Text("· \(context)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Text(layout)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Color.accentColor.opacity(0.12),
                        in: Capsule()
                    )
            }

            headerView
                .frame(width: width)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )
        }
        .frame(width: width, alignment: .leading)
    }

    @ViewBuilder
    private var headerView: some View {
        switch strategy {
        case .viewThatFits:
            DashboardHeader(
                userName: userName,
                subtitle: subtitle,
                action: add
            )
        case .geometryReader:
            GeometryReaderDashboardHeader(
                userName: userName,
                subtitle: subtitle,
                action: add
            )
        case .onGeometryChange:
            OnGeometryChangeDashboardHeader(
                userName: userName,
                subtitle: subtitle,
                action: add
            )
        }
    }

    private func add() {
        withAnimation(.snappy(duration: 0.2)) {
            addTaps += 1
        }
    }
}
