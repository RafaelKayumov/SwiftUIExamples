import SwiftUI

extension Task5_1 {
    struct ChatThreadView: View {
        let scroll: any ScrollState
        let state: ChatState

        var body: some View {
            let _ = Self._printChanges()

            VStack(alignment: .leading, spacing: 16) {
                AppearancePicker(state: state)
                MessageListView(state: state)
            }
            .padding(.horizontal, 12)
            .padding(.top, 12)
            .changePulse("ChatThread")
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
                            ScrollToBottomButton(scroll: scroll, state: state)
                            AddMessageButton {
                                state.addRandomMessage()
                            }
                        }
                        .padding(16)
                    }
                    .overlay(alignment: .bottomLeading) {
                        MarkAllAsReadButton {
                            state.markAllAsRead()
                        }
                        .padding(16)
                    }
            }
        }

        /// 30 seeded messages — roughly three to four chat viewports of
        /// content, so the thread scrolls a couple of pages before any
        /// new message arrives.
        static let seedMessages: [ChatMessage] = seedLines
            .enumerated()
            .map { index, text in
                ChatMessage(
                    text: text,
                    isIncoming: index.isMultiple(of: 2)
                )
            }

        private static let seedLines = [
            "Hey! Is the desk still available?",
            "Yes, it is — pickup only.",
            "Great. What's the condition like?",
            "Very good. A few light scratches on top.",
            "Does it fit a 27-inch monitor?",
            "It does — that's what I used it with.",
            "Is the cable tray included?",
            "Yes, tray and both keys are in the box.",
            "Would you take $180?",
            "I can do $190 if you pick it up today.",
            "Deal. What time works for you?",
            "Any time after 4 works for me.",
            "Let's say 5:30, then.",
            "Perfect. I'll send the address.",
            "Thanks! Is parking easy there?",
            "There's a visitor spot behind the building.",
            "Good to know. I'll bring a van.",
            "The legs come off if that helps.",
            "Yes, please — easier to carry upstairs.",
            "I'll have the tools ready.",
            "Do you have the assembly instructions?",
            "I'll look for them tonight.",
            "No worries if you can't find them.",
            "Found the manual in the drawer.",
            "Awesome. See you at 5:30.",
            "I'll be home from 5.",
            "On my way — about ten minutes out.",
            "Great, the door is open.",
            "Just parked. Which floor?",
            "Second floor — I'll meet you by the lift.",
        ]
    }
}
