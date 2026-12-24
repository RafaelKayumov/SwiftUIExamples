import SwiftUI

/// Anti-pattern branch for Task 4.4: the host and the shared gallery read the
/// tokens model for their chrome — an `accentColor` dot and an `r = N` readout
/// from `cardRadius`. Every bump re-renders both, so they pulse on every
/// change alongside the one leaf whose token actually changed. Light-gray
/// frame guides outline both containers so the nesting stays visible.
struct BrokenTokenReads: View {
    @State private var tokens = DesignTokens()

    var body: some View {
        let _ = Self._printChanges()
        VStack(alignment: .leading, spacing: 14) {
            explanationBanner
            brokenDemo
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Shared host and gallery read the model for their chrome — "
                + "accentColor dot, cardRadius readout. Every bump re-renders "
                + "both; the leaves stay narrow. The read belongs in the leaf "
                + "that draws it. Gray outlines mark the nested containers.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private var brokenDemo: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle()
                    .fill(tokens.accentColor)
                    .frame(width: 8, height: 8)

                Text("BrokenTokenReads · reads tokens")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)

                Spacer(minLength: 4)

                Text("r = \(Int(tokens.cardRadius))")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }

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

            BrokenTokensGallery()
                .environment(\.designTokens, tokens)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .padding(.top, 18)
        .frameGuide(Color.secondary.opacity(0.22), cornerRadius: 12)
        .changePulse("BrokenTokenReads")
    }
}

/// Wrong: reads both tokens in its own body for the header, so any bump
/// re-renders the shared gallery.
private struct BrokenTokensGallery: View {
    @Environment(\.designTokens) private var tokens

    var body: some View {
        let _ = Self._printChanges()
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(tokens.accentColor)
                    .frame(width: 8, height: 8)

                Text("BrokenTokensGallery · reads tokens")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)

                Spacer(minLength: 4)

                Text("r = \(Int(tokens.cardRadius))")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }

            PaletteTile()
            LayoutMetrics()
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .padding(.top, 18)
        .frameGuide(Color.secondary.opacity(0.22), cornerRadius: 12)
        .changePulse("BrokenTokensGallery")
    }
}
