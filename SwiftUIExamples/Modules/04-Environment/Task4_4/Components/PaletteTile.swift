import SwiftUI

/// Narrow consumer: reads only the accent token via a derived key path.
struct PaletteTile: View {
    @Environment(\.designTokens.accentColor) private var accentColor

    var body: some View {
        let _ = Self._printChanges()
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(accentColor.gradient)
            .frame(height: 96)
            .shadow(color: accentColor.opacity(0.28), radius: 10, y: 4)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PaletteTile")
                        .font(.subheadline.weight(.semibold))
                    Text(verbatim: #"reads \.designTokens.accentColor"#)
                        .font(.caption.monospaced())
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .padding(14)
            }
            .padding(.top, 18)
            .changePulse("PaletteTile")
    }
}
