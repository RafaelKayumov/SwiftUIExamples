import SwiftUI

extension Task5_1 {
    /// Anti-pattern branch: the same chat screen with deprecated
    /// `.animation(.default)` (no `value:`) on the scroll-to-bottom button's
    /// overlay. It animates every layout change in that subtree — e.g. the
    /// button glides to its new corner on device rotation — even though its
    /// visibility did not flip.
    struct BrokenChatThreadView: View {
        let scroll: any ScrollState
        let state: ChatState

        var body: some View {
            let _ = Self._printChanges()

            VStack(alignment: .leading, spacing: 12) {
                explanationBanner
                MessageListView(state: state)
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .changePulse("BrokenChatThread")
            .containerHostModifier { host in
                host
                    .contentMargins(.bottom, 96, for: .scrollContent)
                    .onScrollGeometryChange(for: Bool.self) { geometry in
                        geometry.contentSize.height
                            - geometry.visibleRect.maxY > 80
                    } action: { _, isScrolledUp in
                        state.isScrolledUp = isScrolledUp
                    }
                    .overlay(alignment: .bottomTrailing) {
                        VStack(alignment: .trailing, spacing: 12) {
                            BrokenScrollToBottomButton(scroll: scroll, state: state)
                            AddMessageButton {
                                state.addRandomMessage()
                            }
                        }
                        .padding(16)
                        .animation(.default)
                    }
                    .overlay(alignment: .bottomLeading) {
                        MarkAllAsReadButton {
                            state.markAllAsRead()
                        }
                        .padding(16)
                    }
            }
        }

        private var explanationBanner: some View {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)

                Text("Deprecated `.animation(.default)` without a `value:` "
                    + "animates every layout change in the button overlay's "
                    + "subtree. Rotate the device while the scroll-to-bottom "
                    + "button is visible: it glides to its new corner even "
                    + "though its visibility did not flip. Scope the "
                    + "animation to the visibility value instead.")
                    .font(.footnote)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                Color.orange.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
    }
}
