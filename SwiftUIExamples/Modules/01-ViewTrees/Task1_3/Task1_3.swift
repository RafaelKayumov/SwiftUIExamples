import SwiftUI

// MARK: - Task 1.3 — Presence polling with a correct `task` lifecycle
//
// A feed with Yesterday / Today sections; the same user can have messages in
// both. `User` is plain data; `Feed.presence` owns all runtime presence state
// and keeps a single polling loop per user, shared by all of that user's
// nodes. A pinned message renders the same user again inside the pinned
// header, with its own presence slot.
//
// Verify in Xcode:
// 1. Scroll — a node leaving the tree decrements `rows`; when the last node of
//    that user is gone, the console prints "Presence polling cancelled".
// 2. Find the same user in Yesterday and Today — `rows: 2`, one loop,
//    `fetches` grows once per 10 seconds.
// 3. Pin a message — its author gains one more row (the pinned copy) without
//    an extra loop; unpinning removes it again.
// 4. The debug strip shows `active loops` equal to the number of users on
//    screen, never to the number of visible messages.

struct Task1_3Demo: View {
    var body: some View {
        ExampleContainer(
            title: "1.3 · Presence avatar",
            description: ExampleDescription(
                what: "A feed split into **Yesterday** and **Today**, newest "
                    + "messages at the bottom. The same author can have "
                    + "messages in both sections. Every row shows the author's "
                    + "presence as a dot on the avatar; while at least one node "
                    + "of that user is on screen, their status is polled every "
                    + "10 seconds. Pin a message from its row to keep a second "
                    + "copy in the header; unpin it to remove that copy. When "
                    + "the last node disappears, the poll stops.",
                principle: "**A row's `.task` is a visibility signal, not a "
                    + "poll.** It starts when the row enters the render tree "
                    + "and is cancelled when the row leaves, so its lifetime "
                    + "is exactly the row's lifetime. But identity is scoped to "
                    + "a parent: the same user in two sections is two nodes, "
                    + "and two nodes must not become two polls. Pinning a "
                    + "message adds one more node; it joins the same poll "
                    + "instead of starting a new one.",
                solution: "Each node calls `feed.presence.track(user, slot:)`; "
                    + "a **registry** keyed by `User.ID` counts subscribers "
                    + "and owns one polling loop per user. A feed row uses "
                    + "`.row(messageID)`, the pinned header uses "
                    + "`.pinned(messageID)`, so the same message rendered "
                    + "twice counts twice but still shares one loop. The first "
                    + "subscriber starts it, the last `defer` cancels it. "
                    + "`User` itself stays a plain, immutable model.",
                useCase: "Presence, typing indicators, live counters — anything "
                    + "polled per row inside a scrolling feed. Node identity "
                    + "decides when the row's signal starts and stops; the "
                    + "model decides how many real polls run.",
                antiPattern: "Putting the polling loop inside every node gives "
                    + "one loop per node: the same user in both sections is "
                    + "polled twice, and `.id(userId)` cannot merge two "
                    + "different parents. Pinning the message makes it three. "
                    + "The debug strip then shows `active loops: 3` and the "
                    + "badges disagree."
            )
        ) {
            FeedView()
        }
    }
}

#Preview {
    NavigationStack {
        Task1_3Demo()
    }
}
