import SwiftUI

// MARK: - Task 3.6 — Badge that does not shift layout when it appears
//
// A ten-row conversation list: each row has a 40×40 gradient initials
// avatar, a name + preview and a timestamp. Unread rows show an orange
// badge centred on the avatar's top-trailing corner (half outside), and
// the "Badge" button in the demo card toggles them all (Alice's 128
// unread → "99+"). A badge must not move anything else on the screen — no
// row grows, no row changes height — whether it is shown or hidden.
//
// The point is whose size wins in a composed view. `.overlay(alignment:)`
// proposes the primary view's size to the secondary and reports the
// primary's size as its own, so the badge never enters the row's layout.
// A `ZStack` would report the union of its children's sizes, so a badge
// larger than its sibling would grow the stack and push its neighbours.
//
// The overlay hands its content the avatar's 40×40 proposal;
// `.fixedSize()` makes the badge take its ideal size instead, so a badge
// wider than that box is not squeezed or truncated (anti-pattern 2 shows
// the squeeze). The placement is "half on, half off": the
// badge's own alignment guides are moved to its centre
// (`.top` → `height / 2`, `.trailing` → `width / 2`), so
// `.overlay(alignment: .topTrailing)` lands the badge's centre on the
// avatar's top-trailing corner. No `.offset` is involved — `offset` is a
// rendering modifier that leaves layout bounds behind. A 20×20 minimum
// frame keeps short counts round; longer counts widen into a capsule.
// Keep the `count > 0` check inside the badge view, not in the overlay
// closure: a conditional wrapper drops the custom alignment guides.
//
// Verify in Xcode:
// 1. Toggle "Badge": every row's badge appears / disappears, centred on
//    its avatar's top-trailing corner (half outside, like Alice's 99+).
//    No row's height changes and the rows below do not move.
// 2. Toggle "Frames": the dashed row outlines are identical with the
//    badges on and off — their size never enters the row's layout.
// 3. "99+" renders whole on the 40×40 avatar: `.fixedSize()` keeps the
//    badge at its ideal size, never the avatar's 40×40 proposal.
// 4. Single-digit counts (Bob 2, Frank 1, Henry 7) draw as a 20×20
//    circle; two digits and "99+" widen the capsule (David 12, Alice
//    99+). The badge's centre stays on the corner in both shapes.
// 5. No `.offset` is used in the solution's row or badge — the placement
//    comes from alignment guides.
// 6. Switch to "Anti-pattern": variant 1 puts a bigger 99+ badge in the
//    avatar's `ZStack` — Alice's avatar column widens, her text column
//    starts further right than Bob's and her row is taller.
// 7. Anti-pattern 2: the overlay without `.fixedSize()` squeezes the 99+
//    pill into the avatar's 40×40 proposal and its count truncates.
// 8. Anti-pattern 3: `.offset` paints the badge outside the avatar while
//    layout keeps it at the inset corner — the plate's clip cuts the
//    painted badge.

struct Task3_6Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.6 · Unread badge",
            description: ExampleDescription(
                what: "A **ten-row conversation list**: each row is "
                    + "`ConversationRow(name:preview:unreadCount:timestamp:)` "
                    + "with a 40×40 gradient **initials avatar**, a name, a "
                    + "one-line preview and a timestamp. Unread rows show an "
                    + "orange **unread badge** at the avatar's top-trailing "
                    + "corner, **centred on the corner — half on, half off** "
                    + "(the documented placement choice); single-digit counts are "
                    + "a round 20×20 circle, longer counts widen into a "
                    + "capsule and counts over 99 read **99+**. The "
                    + "**Badge** button toggles all badges on and off "
                    + "(Alice's 128 unread reads 99+); **Frames** draws the "
                    + "row outlines. Showing or hiding the badges must not "
                    + "move anything else: no row changes height and the "
                    + "rows below stay put.",
                principle: "`.overlay(alignment:)` is layout-neutral: it "
                    + "proposes the primary view's size to the secondary "
                    + "content and reports the primary's size as its own, "
                    + "so whatever is drawn on top never enters the "
                    + "parent's layout. A `ZStack` reports the **union** of "
                    + "its children's sizes, so a child larger than its "
                    + "sibling grows the stack and pushes its neighbours. "
                    + "Because `.overlay` offers the badge only the "
                    + "avatar's 40×40 proposal, `.fixedSize()` is what lets "
                    + "a badge wider than that box keep its **ideal** size "
                    + "instead of being squeezed or truncated (anti-pattern 2 "
                    + "shows the squeeze). Positioning comes from "
                    + "alignment guides, not `.offset`: giving the badge's "
                    + "`.top` and `.trailing` guides the values "
                    + "`height / 2` and `width / 2` declares its **centre** "
                    + "as the guide, so `overlay(alignment: .topTrailing)` "
                    + "puts that centre on the avatar's corner. `.offset` "
                    + "would only move the painted pixels — layout bounds "
                    + "would stay behind.",
                solution: "`ConversationRow` lays its content out in an "
                    + "`HStack` — a 40×40 gradient `Circle` with initials, "
                    + "then name + timestamp and the preview — and attaches "
                    + "the badge with a small `unreadBadge(_:)` view "
                    + "extension built on `.overlay(alignment: .topTrailing)`. "
                    + "`UnreadBadge` draws nothing when `count == 0`; "
                    + "otherwise it is a white "
                    + "`.caption2.weight(.bold).monospacedDigit()` count in "
                    + "an orange gradient `Capsule` with a 2 pt "
                    + "`Color(.systemBackground)` ring, "
                    + "`.padding(.horizontal, 4)`, "
                    + "a 20×20 minimum frame (so one digit is a circle and "
                    + "longer counts stretch the capsule) and `.fixedSize()`. "
                    + "The `.top` and `.trailing` alignment guides on the "
                    + "overlay's `UnreadBadge` return `height / 2` and "
                    + "`width / 2`, centring it on the avatar's corner "
                    + "without `.offset` (the `count > 0` check lives inside "
                    + "`UnreadBadge`, since a conditional in the overlay "
                    + "closure would drop those guides). "
                    + "`ConversationShowcase` renders ten rows with inset "
                    + "dividers in a rounded card; **Badge** flips all "
                    + "unread counts between `0` and their values (Alice's "
                    + "128 → `99+`), and **Frames** overlays the shared "
                    + "dashed `.frameGuide` on each row to show the outline "
                    + "never changes. The anti-pattern branch compares "
                    + "three broken variants: a bigger badge inside the "
                    + "avatar's `ZStack`, an overlay without `.fixedSize()`, "
                    + "and positioning with `.offset`.",
                useCase: "Chat and inbox lists, notification rows, avatars "
                    + "with count indicators — any corner badge that must "
                    + "be centred over an edge without disturbing its row, "
                    + "including multi-digit counts like 99+ that extend "
                    + "past a small avatar.",
                antiPattern: "Three traps. Putting the badge in a `ZStack` "
                    + "with the avatar: a `ZStack` reports the union of its "
                    + "children's sizes, so a badge whose laid-out frame is "
                    + "larger than the 40×40 avatar grows the row and moves "
                    + "the rows below. Leaving `.fixedSize()` off the "
                    + "overlay's badge: the overlay offers the avatar's "
                    + "40×40 box, so a badge whose ideal size exceeds the "
                    + "avatar is squeezed and its text truncates. "
                    + "Positioning with `.offset(x: 10, y: -10)`: `offset` "
                    + "only moves the painted pixels — layout still sees "
                    + "the badge at its un-offset corner, so the badge can "
                    + "overlap or be clipped by neighbouring content. (A "
                    + "small badge that fits inside the 40×40 box leaves "
                    + "the row height unchanged even in the `ZStack` and "
                    + "`.offset` versions; the shift needs a badge laid "
                    + "out larger than the avatar, as in variant 1.)"
            )
        ) {
            ConversationShowcase()
        } antiPattern: {
            BrokenUnreadBadges()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_6Demo()
    }
}
