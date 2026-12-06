import SwiftUI

/// Briefly shows "Polled!" whenever a fetch for this user completes, then
/// floats up and fades out.
struct PolledFlash: View {
    let fetchCount: Int

    @State private var isVisible = false
    @State private var isFloating = false

    var body: some View {
        Text("Polled!")
            .font(.caption2.weight(.bold))
            .foregroundStyle(.green)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(.regularMaterial, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(Color.green.opacity(0.3), lineWidth: 1)
            }
            .opacity(isVisible && !isFloating ? 1 : 0)
            .offset(y: isFloating ? -16 : 0)
            .allowsHitTesting(false)
            .onChange(of: fetchCount) { oldValue, newValue in
                guard newValue > oldValue else { return }

                isFloating = false
                isVisible = true

                withAnimation(.easeOut(duration: 0.9).delay(0.12)) {
                    isFloating = true
                }

                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(1.1))
                    isVisible = false
                }
            }
    }
}
