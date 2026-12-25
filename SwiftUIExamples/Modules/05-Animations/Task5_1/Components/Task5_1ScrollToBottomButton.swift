import SwiftUI

extension Task5_1 {
    /// Floating scroll-to-bottom button with two appearance variants: an
    /// animation-only pop/scale, or a true insertion transition.
    struct ScrollToBottomButton: View {
        let scroll: any ScrollState
        let state: ChatState

        private var isVisible: Bool {
            state.isScrolledUp && state.hasNewMessages
        }

        private var curve: Animation {
            switch state.appearance {
            case .animation: .bouncy(duration: 0.4, extraBounce: 0.15)
            case .transition: .snappy(duration: 0.35)
            }
        }

        var body: some View {
            let _ = Self._printChanges()

            ZStack {
                switch state.appearance {
                case .animation:
                    button
                        .opacity(isVisible ? 1 : 0)
                        .scaleEffect(
                            isVisible ? 1 : 0.7,
                            anchor: .bottomTrailing
                        )
                        .offset(y: isVisible ? 0 : 10)
                        .allowsHitTesting(isVisible)
                        .accessibilityHidden(!isVisible)
                case .transition:
                    if isVisible {
                        button
                            .transition(
                                .move(edge: .trailing)
                                    .combined(with: .opacity)
                            )
                    }
                }
            }
            .animation(curve, value: isVisible)
            .changePulse("ScrollToBottomButton", color: .orange)
        }

        private var button: some View {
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
            .accessibilityLabel("Scroll to bottom")
        }
    }
}
