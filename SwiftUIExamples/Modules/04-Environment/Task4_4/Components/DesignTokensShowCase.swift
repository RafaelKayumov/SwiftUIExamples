import SwiftUI

/// Demo host: owns the tokens, injects them through `\.designTokens` and keeps
/// the bump controls outside the gallery.
struct DesignTokensShowCase: View {
    @State private var tokens = DesignTokens()

    var body: some View {
        let _ = Self._printChanges()
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Button("Bump accent", systemImage: "paintpalette.fill") {
                    tokens.bumpAccent()
                }
                .buttonStyle(.borderedProminent)

                Button("Bump radius", systemImage: "square.dashed") {
                    tokens.bumpRadius()
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.small)
            .buttonBorderShape(.capsule)

            Text("Dashed pulse = body re-ran. Bump mutates the shared "
                + "@Observable model in place — only the leaf reading that "
                + "property pulses; host and gallery stay still.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            DesignSystemGallery()
                .environment(\.designTokens, tokens)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .padding(.top, 18)
        .frameGuide(Color.secondary.opacity(0.22), cornerRadius: 12)
        .changePulse("DesignTokensShowCase")
    }
}
