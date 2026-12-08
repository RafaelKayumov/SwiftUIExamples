import SwiftUI

// MARK: - Task 2.2 — Status bar must not re-render on new messages
//
// A chat thread split into a `StatusBar` (typing + unread count) and a
// `MessageList`. One `@Observable` model backs both; fine-grained observation
// re-renders only the child whose property changed. Each view wears a
// `changePulse` label that blinks when it re-renders, so you can watch it live.
//
// Verify in Xcode:
// 1. Tap "New message" — `MessageList` re-renders (and auto-scrolls) and the
//    unread badge in `StatusBar` increments; the parent stays silent.
// 2. Tap "Typing" / "Mark read" — only `StatusBar` re-renders.
// 3. Switch to "Anti-pattern": the parent reads `messages.count`, so every new
//    message also re-renders the parent — watch the count and `_printChanges()`.

struct Task2_2Demo: View {
    var body: some View {
        ExampleContainer(
            title: "2.2 · Chat thread granularity",
            description: ExampleDescription(
                what: "A chat thread with two parts: a `StatusBar` (typing "
                    + "indicator + unread count) and a `MessageList`. One "
                    + "`@Observable` model exposes three properties — "
                    + "`messages`, `unreadCount`, `isTyping`. A new incoming "
                    + "message grows the list **and** the unread badge; toggling "
                    + "typing or marking read updates **only** the status bar.",
                principle: "With `@Observable`, reading a property inside a "
                    + "view's `body` creates the dependency — reading a "
                    + "*different* property does not. Split the screen into "
                    + "child views so each reads only its own properties, and "
                    + "fine-grained updates come for free, with no manual "
                    + "view-model splitting.",
                solution: "One `@Observable final class ChatModel` with the "
                    + "three properties, owned by `ChatThreadView` via `@State`. "
                    + "`StatusBar` and `MessageList` each take `let model: "
                    + "ChatModel` and read only their own properties; "
                    + "`_printChanges()` and the `changePulse` label show "
                    + "exactly which view re-renders per action. The parent must "
                    + "not read any model property itself.",
                useCase: "Chat threads, feeds, live dashboards — anywhere an "
                    + "expensive subview must not re-render on unrelated state "
                    + "changes. This is the iOS 17 replacement for splitting "
                    + "`ObservableObject` view models.",
                antiPattern: "The parent reading a derived property (e.g. "
                    + "`model.messages.count` for a caption) makes the parent "
                    + "depend on `messages`, so the parent re-renders on every "
                    + "new message. The read belongs in the leaf "
                    + "(`MessageList`), not in the parent."
            )
        ) {
            ChatThreadView()
        } antiPattern: {
            BrokenChatThreadView()
        }
    }
}

#Preview {
    NavigationStack {
        Task2_2Demo()
    }
}
