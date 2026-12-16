import SwiftUI

/// Demo host for `StepLabel`: a multi-step form header in context, then a
/// width lab offering the same label 280 / 160 / 120 / 40 pt.
struct StepLabelShowcase: View {
    private let current = 3
    private let total = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            formHeader
            widthLab
        }
    }

    // MARK: - Form header

    private var formHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("NEW LISTING")
                .font(.caption2.weight(.bold))
                .tracking(1.1)
                .foregroundStyle(.tint)

            StepLabel(current: current, total: total)

            ProgressView(value: Double(current), total: Double(total))
                .tint(.accentColor)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.accentColor.opacity(0.16),
                            Color.accentColor.opacity(0.04),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.accentColor.opacity(0.18), lineWidth: 1)
        }
    }

    // MARK: - Width lab

    private var widthLab: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Width offers")
                    .font(.headline)
                Text("The same label in fixed-width boxes — full, tightened or shrunk, then middle-truncated.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            WidthOffer(width: 280, note: "full") {
                StepLabel(current: current, total: total)
            }
            WidthOffer(width: 160, note: "full") {
                StepLabel(current: current, total: total)
            }
            WidthOffer(width: 120, note: "full — still fits at .headline") {
                StepLabel(current: current, total: total)
            }
            WidthOffer(width: 40, note: "0.75× floor → middle ellipsis") {
                StepLabel(current: current, total: total)
            }
        }
    }
}

#Preview {
    ScrollView {
        StepLabelShowcase()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
