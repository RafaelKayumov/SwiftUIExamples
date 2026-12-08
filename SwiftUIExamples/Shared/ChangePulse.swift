import SwiftUI

// MARK: - ChangePulse — see which views re-render
//
// A reusable runtime visualizer that complements `_printChanges()` (console).
// Apply `.changePulse("Name")` to a view's content inside `body`: a "Redrawn:
// Name" border blinks twice each time that view's body re-evaluates.
//
// Re-render detection needs no explicit `watching:` value: the overlay is
// tagged with a fresh random `.id(UUID())` on every body evaluation. The id
// change recreates the overlay, so its `onAppear` fires on each re-render and
// triggers the blink.

extension View {
    /// Blinks a "Redrawn: <label>" border each time the view re-renders.
    func changePulse(_ label: String) -> some View {
        self.overlay {
            PulseOverlay(label: label)
                .id(UUID())
        }
    }
}

/// The border + label. Recreated on every re-render (via the fresh `.id`), so
/// `onAppear` runs the blink each time.
private struct PulseOverlay: View {
    let label: String
    @State private var opacity = 0.0

    var body: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .strokeBorder(Color.accentColor.opacity(0.85), lineWidth: 2)
            .overlay(alignment: .topLeading) {
                Text("Redrawn: \(label)")
                    .font(.caption2.monospaced().weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.accentColor, in: Capsule())
                    .padding(6)
            }
            .opacity(opacity)
            .onAppear { blink() }
            .allowsHitTesting(false)
    }

    private func blink() {
        Task { @MainActor in
            do {
                for _ in 0..<2 {
                    withAnimation(.easeIn(duration: 0.18)) { opacity = 1 }
                    try await Task.sleep(for: .milliseconds(380))
                    withAnimation(.easeOut(duration: 0.22)) { opacity = 0 }
                    try await Task.sleep(for: .milliseconds(140))
                }
            } catch {
                // Cancelled — the overlay was recreated.
            }
        }
    }
}
