import SwiftUI

extension Task5_1 {
    struct MessageListView: View {
        let state: ChatState

        var body: some View {
            let _ = Self._printChanges()

            LazyVStack(spacing: 8) {
                ForEach(state.messages) { message in
                    MessageBubble(message: message)
                }
            }
            .changePulse("Messages")
        }
    }
}
