import SwiftUI

/// Narrow consumer: reads only the card-radius token via a derived key path.
struct LayoutMetrics: View {
    @Environment(\.designTokens.cardRadius) private var cardRadius

    var body: some View {
        let _ = Self._printChanges()
        RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
            .fill(Color(.secondarySystemBackground))
            .frame(height: 96)
            .overlay {
                RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                    .strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1)
            }
            .overlay(alignment: .leading) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("LayoutMetrics")
                            .font(.subheadline.weight(.semibold))
                        Text("r = \(Int(cardRadius))")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                    Text(verbatim: #"reads \.designTokens.cardRadius"#)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                .padding(14)
            }
            .padding(.top, 18)
            .changePulse("LayoutMetrics")
    }
}
