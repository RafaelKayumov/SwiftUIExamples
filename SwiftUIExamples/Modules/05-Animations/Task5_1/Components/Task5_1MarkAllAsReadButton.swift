import SwiftUI

extension Task5_1 {
    struct MarkAllAsReadButton: View {
        let state: ChatState

        @State private var isVisible = false

        private var curve: Animation {
            switch state.appearance {
            case .animation: .bouncy(duration: 0.4, extraBounce: 0.15)
            case .transition: .snappy(duration: 0.35)
            }
        }

        var body: some View {
            ZStack {
                switch state.appearance {
                case .animation:
                    button
                        .opacity(isVisible ? 1 : 0)
                        .scaleEffect(
                            isVisible ? 1 : 0.85,
                            anchor: .bottomLeading
                        )
                        .allowsHitTesting(isVisible)
                        .accessibilityHidden(!isVisible)
                case .transition:
                    if isVisible {
                        button
                            .transition(
                                .move(edge: .leading)
                                    .combined(with: .opacity)
                            )
                    }
                }
            }
            .animation(curve, value: isVisible)
            .task(id: state.hasNewMessages) {
                if state.hasNewMessages {
                    isVisible = true
                } else {
                    try? await Task.sleep(for: .milliseconds(500))
                    guard !Task.isCancelled else { return }
                    isVisible = false
                }
            }
        }

        private var button: some View {
            Button {
                guard state.hasNewMessages else { return }
                state.markAllAsRead()
            } label: {
                Label(
                    "Mark all as read",
                    systemImage: "checkmark.circle.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .background(.regularMaterial, in: Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(Color.primary.opacity(0.08))
                }
                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}
