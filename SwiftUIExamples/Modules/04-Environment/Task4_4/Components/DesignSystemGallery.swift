import SwiftUI

/// Parent gallery: lays the two narrow leaves out and reads no token itself,
/// so it never re-renders when a token changes.
struct DesignSystemGallery: View {
    var body: some View {
        let _ = Self._printChanges()
        VStack(alignment: .leading, spacing: 4) {
            Text("DesignSystemGallery · reads no tokens")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)

            PaletteTile()
            LayoutMetrics()
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .padding(.top, 18)
        .frameGuide(Color.secondary.opacity(0.22), cornerRadius: 12)
        .changePulse("DesignSystemGallery")
    }
}
