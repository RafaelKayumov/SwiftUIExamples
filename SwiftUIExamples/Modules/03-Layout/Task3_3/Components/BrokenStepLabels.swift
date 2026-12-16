import SwiftUI

/// The anti-pattern branch: three ways the fitting chain breaks.
///
/// 1. `.fixedSize()` — ignores the 40 pt offer and spills out of the tile.
/// 2. No `.lineLimit(1)` — the label wraps onto two lines instead of shrinking.
/// 3. `.lineLimit(1)` alone (no `.minimumScaleFactor`, default `.tail`) —
///    cuts at the end and hides "of 10".
struct BrokenStepLabels: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            WidthOffer(width: 40, note: ".fixedSize() → overflows") {
                StepLabel(current: 3, total: 10)
                    .fixedSize()
            }
            WidthOffer(width: 70, note: "no .lineLimit(1) → wraps") {
                Text("Step 3 of 10")
                    .font(.headline)
            }
            WidthOffer(width: 76, note: "no .minimumScaleFactor, .tail → hides the total") {
                Text("Step 3 of 10")
                    .font(.headline)
                    .lineLimit(1)
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Three ways the label breaks: fixedSize() ignores the 40 pt offer and spills out, dropping lineLimit(1) lets it wrap onto two lines, and lineLimit(1) without minimumScaleFactor cuts at the tail — hiding the total.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }
}

#Preview {
    ScrollView {
        BrokenStepLabels()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
