import SwiftUI

/// Owns the model and composes the three children. This body reads NO model
/// property, so `ChatThreadView` itself never re-renders on a model change —
/// each child re-renders only for the properties it reads.
struct ChatThreadView: View {
    @State private var model = ChatModel()

    var body: some View {
        VStack(spacing: 0) {
            StatusBar(model: model)

            Divider()

            MessageList(model: model)

            Divider()

            ChatControls(model: model)
                .padding(.vertical, 12)
        }
        .changePulse("ChatThreadView")
    }
}
