import SwiftUI

// MARK: - Task 5.1 — New-message badge: animate on business event, not state
//
// A chat thread with 30 seeded messages, a floating "+" button that appends
// a random incoming/outgoing message and raises `hasNewMessages`, and a
// "Mark all as read" capsule that clears it. A floating "↓ New"
// scroll-to-bottom button exists only while the page is scrolled up and new
// messages have arrived; tapping it scrolls the container to the bottom.
//
// Solution branch: an Appearance card switches between two visibility
// animations, both keyed to the same value-scoped `.animation(_:value:)`:
// - Animation: the button stays mounted; opacity, scale, and offset animate
//   with a bouncy spring as visibility flips.
// - Transition: the button is inserted and removed, sliding in from the
//   trailing edge with a fade on a snappy curve.
// Scroll state is reduced to a coarse Bool via `onScrollGeometryChange`
// before touching `ChatState`, so per-tick scroll geometry does not redraw
// the thread. Pulse borders and `_printChanges()` mark the remaining redraws.
//
// Anti-pattern branch: deprecated `.animation(.default)` (no `value:`) on the
// scroll-to-bottom button's overlay animates every layout change in that
// subtree — rotate the device while the button is visible and it glides to
// its new corner even though visibility did not flip.
//
// Verify in Xcode:
// 1. At the top (scrolled up) tap "+" — the button animates in once; more
//    "+" taps append messages without re-animating it.
// 2. Scroll down — the button animates out once; scroll up — in once more.
// 3. Switch Animation / Transition — compare the bouncy pop with the
//    trailing-edge slide; the card explains each variant.
// 4. Tap "Mark all as read" — the arrow button animates out; Mark all as read
//    stays for ~0.5 s, then slides away; add a message to bring both back. At
//    the bottom, the last bubble clears the FAB.
// 5. Pulses / `_printChanges()`: ChatThread stays quiet after mount; Messages
//    re-renders only on added messages; ScrollToBottomButton only when
//    visibility/appearance changes (no per-tick geometry redraws).
// 6. Anti-pattern: rotate the device while the button is visible — the
//    deprecated `.animation(.default)` animates its repositioning.

struct Task5_1Demo: View {
    @State private var state = Task5_1.ChatState()
    @State private var brokenState = Task5_1.ChatState()

    var body: some View {
        ExampleContainer(
            title: "5.1 · New-message badge",
            description: ExampleDescription(
                what: "A **chat thread** with 30 seeded messages, a floating "
                    + "**+** button that appends a random incoming/outgoing "
                    + "message and raises `hasNewMessages`, and a **Mark all "
                    + "as read** capsule that clears it (slides away ~0.5 s "
                    + "later and back in when unread appear). A floating **\"↓ "
                    + "New\"** scroll-to-bottom button appears only while the "
                    + "page is scrolled up **and** new messages exist; "
                    + "tapping it scrolls the container to the bottom. An "
                    + "**Appearance** card switches between two visibility "
                    + "animations: **Animation** (button stays mounted; "
                    + "opacity, scale, and offset pop on a bouncy spring) and "
                    + "**Transition** (button inserted/removed, sliding in "
                    + "from the trailing edge with a fade on snappy). Pulse "
                    + "borders and `_printChanges()` expose redraws.",
                principle: "Implicit animation is scoped to a **value** (and "
                    + "the subtree it modifies): it fires whenever that value "
                    + "changes, whatever caused the change. So the animation "
                    + "belongs on the button's **visibility** value "
                    + "(`isScrolledUp && hasNewMessages`) — never on "
                    + "`messages` or unrelated state. The deprecated "
                    + "`.animation(_:)` takes no `value:` and animates every "
                    + "layout change in its subtree, e.g. device rotation. "
                    + "Reducing scroll geometry to a coarse Bool in the host "
                    + "`onScrollGeometryChange` transform keeps per-tick "
                    + "scroll updates from re-rendering the thread.",
                solution: "`ChatState` owns `messages`, `hasNewMessages`, "
                    + "`isScrolledUp`, and `appearance`. `ChatThreadView` "
                    + "attaches the container host modifier: bottom content "
                    + "margin 96 (gray inset below the white card), "
                    + "`onScrollGeometryChange(for: Bool.self)` threshold 80 "
                    + "→ `state.isScrolledUp`, a bottom-trailing stack of "
                    + "`ScrollToBottomButton` over the **+** FAB, and a "
                    + "bottom-leading **Mark all as read** capsule. "
                    + "`ScrollToBottomButton` switches on `appearance`: "
                    + "**Animation** is always mounted and animates "
                    + "opacity/scale/offset with `.bouncy`; **Transition** "
                    + "conditionally inserts the button with "
                    + "`.move(edge: .trailing).combined(with: .opacity)` and "
                    + "`.snappy`; both are driven by "
                    + "`.animation(curve, value: isVisible)` outside the "
                    + "conditional. `+` appends random incoming/outgoing "
                    + "messages; Mark all as read clears the flag and slides "
                    + "away after a ~0.5 s delay (a new message cancels the "
                    + "pending hide); visibility flips only when the business "
                    + "state changes.",
                useCase: "Floating scroll-to-bottom controls in chat threads, "
                    + "feeds and logs — transient controls whose appearance "
                    + "is a business event that should animate exactly once, "
                    + "not on unrelated state or layout changes.",
                antiPattern: "Anti-pattern branch (`BrokenChatThreadView` + "
                    + "`BrokenScrollToBottomButton`): deprecated "
                    + "`.animation(.default)` without `value:` on the button "
                    + "overlay animates every layout change in that subtree "
                    + "— rotate the device while the button is visible and it "
                    + "glides to its new corner even though visibility did "
                    + "not flip. Broad value-less scopes "
                    + "(`.animation(.default)`, `.animation(_:body:)`, "
                    + "`.animation(value: messages)`) animate content and "
                    + "controls on unrelated events; scope implicit animation "
                    + "to the visibility value instead."
            )
        ) { scroll in
            Task5_1.ChatThreadView(
                scroll: scroll,
                state: state
            )
        } antiPattern: { scroll in
            Task5_1.BrokenChatThreadView(
                scroll: scroll,
                state: brokenState
            )
        }
    }
}

#Preview {
    NavigationStack {
        Task5_1Demo()
    }
}

enum Task5_1 {}
