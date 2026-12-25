import SwiftUI

extension Task5_1 {
    /// Broken scroll-to-bottom button for the anti-pattern branch: same label
    /// and visibility as the solution, but the broad animation lives on the
    /// controls overlay instead of being scoped to visibility.
    struct BrokenScrollToBottomButton: View {
        let scroll: any ScrollState
        let state: ChatState

        private var isVisible: Bool {
            state.isScrolledUp && state.hasNewMessages
        }

        var body: some View {
            let _ = Self._printChanges()

            Button {
                withAnimation(.snappy) {
                    scroll.scrollTo(edge: .bottom)
                }
            } label: {
                Label("New", systemImage: "arrow.down")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 13)
                    .background(Color.accentColor, in: Capsule())
                    .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.7, anchor: .bottomTrailing)
            .allowsHitTesting(isVisible)
            .accessibilityHidden(!isVisible)
            .accessibilityLabel("Scroll to bottom")
            .changePulse("BrokenScrollToBottomButton", color: .orange)
        }
    }
}
