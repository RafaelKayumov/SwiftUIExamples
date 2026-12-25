import SwiftUI

// MARK: - ChangePulse — see which views re-render
//
// A reusable runtime visualizer that complements `_printChanges()` (console).
// Apply `.changePulse("Name")` to a view's content inside `body`: a dashed
// "Redrawn: Name" outline breathes twice each time that view's body
// re-evaluates, then fades out. Pass `color:` to recolor the outline and
// label (defaults to accent).
//
// Re-render detection needs no explicit `watching:` value: the overlay is
// tagged with a fresh random `.id(UUID())` on every body evaluation. The id
// change recreates the overlay, so its `onAppear` fires on each re-render and
// triggers the pulse.

extension View {
    /// Breathes a "Redrawn: <label>" outline each time the view re-renders.
    func changePulse(
        _ label: String,
        color: Color = .accentColor
    ) -> some View {
        self.overlay {
            PulseOverlay(label: label, color: color)
                .id(UUID())
        }
    }
}

/// The dashed outline + label. Recreated on every re-render (via the fresh
/// `.id`), so `onAppear` runs the pulse each time.
private struct PulseOverlay: View {
    let label: String
    let color: Color

    /// Softest point of the breathing: the outline dims but never blanks out
    /// mid-pulse. After the last breath it fades to zero and stays hidden.
    private static let lowOpacity = 0.45

    @State private var opacity = 0.0

    var body: some View {
        Color.clear
            .frameGuide(
                color.opacity(0.8),
                cornerRadius: 12,
                dash: [5, 4]
            )
            .overlay(alignment: .topTrailing) {
                Text("Redrawn: \(label)")
                    .font(.caption2.monospaced().weight(.medium))
                    .foregroundStyle(color)
                    .padding(4)
            }
            .opacity(opacity)
            .onAppear { pulse() }
            .allowsHitTesting(false)
    }

    private func pulse() {
        Task { @MainActor in
            do {
                withAnimation(.easeOut(duration: 0.45)) { opacity = 1 }
                try await Task.sleep(for: .milliseconds(520))
                withAnimation(.easeInOut(duration: 0.6)) {
                    opacity = Self.lowOpacity
                }
                try await Task.sleep(for: .milliseconds(420))

                withAnimation(.easeOut(duration: 0.45)) { opacity = 0.9 }
                try await Task.sleep(for: .milliseconds(520))
                withAnimation(.easeInOut(duration: 0.8)) { opacity = 0 }
            } catch {
                // Cancelled — the overlay was recreated by a newer re-render.
            }
        }
    }
}
