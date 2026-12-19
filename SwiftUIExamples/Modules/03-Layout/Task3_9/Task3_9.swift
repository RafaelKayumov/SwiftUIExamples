import SwiftUI

// MARK: - Task 3.9 — Delivery timeline with a content-driven axis, and a baseline-aligned icon row
//
// Two alignment problems on one screen:
//
// - Part A — Delivery timeline: events grouped into day sections ("Today",
//   "Yesterday"). Each row shows a timestamp on the left, a status node in the
//   middle (done 8 pt dot, current 16 pt ring, upcoming 8 pt hollow dot) and a
//   title + detail description on the right. Every node centre — across rows
//   and across both nested day sections — must sit on one vertical spine; day
//   chips ("Today", "Yesterday") centre on the same spine. Timestamps
//   right-align toward the spine, descriptions start at a fixed gap after it,
//   and the timestamp column width is content-driven: the longest timestamp
//   sets it for all rows with no hard-coded width (long locales and Dynamic
//   Type reflow the whole timeline without truncation). Order is newest-first
//   top to bottom: Today above Yesterday, newer events above older ones
//   (oldest at the bottom).
// - Part B — What's new card: feature rows of icon + title + multi-line
//   description. The symbol aligns with the first line of text rather than
//   the centre of the whole block.
//
// Verify in Xcode:
// 1. Part A with "Guides" on: the dashed spine passes through the centres of
//    every 24×24 node cell across the "Today" and "Yesterday" sections and
//    both day chips; outlines show the 8/16 pt nodes centred in their cells.
// 2. Timestamps of different lengths end at the same right edge before the
//    spine; descriptions start at the same x after it. Tap "Long timestamp":
//    "12:40" becomes "Earlier today, 12:40", the whole timestamp column
//    widens, all rows and chips shift, and the nodes stay aligned.
// 3. In code swap `.deliveryTimeline` for `.center` on the outer `VStack`
//    (or remove the node's `.alignmentGuide`): nodes zigzag with row
//    width. `.trailing` on a nested node with
//    `VStack(alignment: .trailing)` has no effect on the outer stack.
// 4. In code change `DeliveryTimelineAlignment.defaultValue(in:)` to return
//    `0`: the day chips (no explicit override) shift off the spine while the
//    nodes stay on their overridden guide — proof `defaultValue` is the
//    fallback.
// 5. Part B with "Guides" on: dashed outlines on the symbol and title show
//    the icon's centre sits on the title's first baseline (top near cap
//    height, bottom below baseline). In code remove
//    `.alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] }`:
//    the icon moves up ~6–8 pt; overriding the title instead lifts the icon
//    above the title.
// 6. Switch to "Anti-pattern": five plates — nodes zigzag with outer
//    `.center` (1), built-in `.trailing` aligns row edges instead of nodes
//    (2), fixed 88 pt timestamps truncate (3), default firstTextBaseline lifts
//    the icon (4), and overriding the title's baseline lifts the icon above
//    the title (5).

struct Task3_9Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.9 · Delivery timeline",
            description: ExampleDescription(
                what: "Two alignment problems on one screen. **Part A — "
                    + "Delivery timeline:** events grouped into day sections "
                    + "(**Today**, **Yesterday**) where each row has a "
                    + "timestamp on the left, a status node (**done** 8 pt "
                    + "dot, **current** 16 pt ring, **upcoming** 8 pt hollow "
                    + "dot) and a title + detail description on the right. "
                    + "The timeline runs **newest-first** top to bottom — "
                    + "Today above Yesterday, later timestamps above earlier "
                    + "ones, oldest at the bottom. All node centres — across "
                    + "rows and both nested sections — share one vertical "
                    + "spine, with a day chip centred on that spine; "
                    + "timestamps are right-aligned toward the spine, "
                    + "descriptions start at a fixed gap after it, and the "
                    + "timestamp column is **content-driven** (the longest "
                    + "timestamp sets its width, no hard-coded widths). A "
                    + "**Long timestamp** pill swaps `12:40` for `Earlier "
                    + "today, 12:40` to watch the column reflow, and "
                    + "**Guides** reveals the dashed spine and outlines around nodes, day "
                    + "chips and feature icons/titles. "
                    + "**Part B — What's new card:** feature rows of icon + "
                    + "title + multi-line description, where the symbol "
                    + "aligns with the **first line** at its baseline rather "
                    + "than the centre of the whole block.",
                principle: "Alignment is a negotiation: the parent asks each "
                    + "child for its `ViewDimensions` value of a guide and "
                    + "places the child accordingly. Built-in guides stop at "
                    + "the first nested container that has a default for them "
                    + "(an `HStack` has its own `.trailing` guide), so "
                    + "overriding an inner node's `.trailing` is invisible to "
                    + "an outer `VStack`. A custom `AlignmentID` has no "
                    + "container default — row `HStack`s and nested section "
                    + "`VStack`s forward the query down to the child with the "
                    + "explicit `.alignmentGuide`, which lets the query "
                    + "propagate through all sections. `defaultValue(in:)` "
                    + "supplies the fallback for views without an override: "
                    + "the day chips use the chip's centre, so they sit on "
                    + "the spine. Because the timeline rows size to their "
                    + "content, the timestamp column width comes from the "
                    + "longest timestamp and the alignment offsets align every "
                    + "row's node centre automatically. On a "
                    + "`.firstTextBaseline` row, overriding the symbol's "
                    + "baseline with its own `VerticalAlignment.center` puts "
                    + "the symbol's centre on the text's first baseline "
                    + "instead of its default typographic baseline anchor "
                    + "(which sits lower in the frame).",
                solution: "`DeliveryTimelineAlignment: AlignmentID` returns "
                    + "`context[HorizontalAlignment.center]` from "
                    + "`defaultValue(in:)`, exposed as "
                    + "`HorizontalAlignment.deliveryTimeline`. "
                    + "`DeliveryTimeline` is an outer "
                    + "`VStack(alignment: .deliveryTimeline)` of "
                    + "`TimelineDayGroup` sections, each a nested `VStack` "
                    + "with a day chip (no explicit guide — centred by "
                    + "`defaultValue`) followed by content-sized "
                    + "`TimelineEventRow`s: timestamp `Text` → 24×24 "
                    + "`TimelineStatusDot` cell carrying "
                    + "`.alignmentGuide(.deliveryTimeline) { $0.width / 2 }` "
                    + "→ title/detail `VStack`. No `Spacer` or flexible width "
                    + "in a row; the widest timestamp sets the column, shorter "
                    + "timestamps shift right against the spine, and "
                    + "descriptions begin at a shared x. `DeliveryTimeline` "
                    + "measures its node cells with a `PreferenceKey` and "
                    + "draws the spine between the first and last node centres "
                    + "behind the rows. Part B `WhatsNewCard` stacks "
                    + "`FeatureRow`s in `HStack(alignment: .firstTextBaseline)`, "
                    + "with the 24×24 `.title3` symbol overriding "
                    + "`.alignmentGuide(.firstTextBaseline) { "
                    + "$0[VerticalAlignment.center] }`. `DeliveryTimelineShowcase` "
                    + "hosts the pills (dashed guides and `Earlier today, "
                    + "12:40`), the tracked-order card and the What's new "
                    + "card. `BrokenAlignmentShowcase` is the anti-pattern "
                    + "branch: five plates show an ignored custom guide "
                    + "(zigzag), built-in `.trailing` stopping at the row "
                    + "`HStack`, a fixed 88 pt timestamp column truncating "
                    + "long dates, the default `.firstTextBaseline` lifting "
                    + "the icon, and overriding the title's baseline instead "
                    + "of the icon.",
                useCase: "Delivery and order-tracking timelines, activity "
                    + "logs and onboarding checklists where status nodes of "
                    + "different sizes must share one spine across nested "
                    + "sections while timestamps vary in length or Dynamic "
                    + "Type; feature lists, onboarding and settings cards "
                    + "where an SF Symbol sits beside multi-line text and "
                    + "must align with its first line instead of the block's "
                    + "centre.",
                antiPattern: "Using a built-in alignment for the nested node "
                    + "(`.alignmentGuide(.trailing)` inside the row `HStack` "
                    + "with `VStack(alignment: .trailing)` outside): the "
                    + "`HStack` has its own `.trailing` default and stops the "
                    + "query, so the override has no effect. Setting only one "
                    + "side of the custom alignment (`.alignmentGuide("
                    + ".deliveryTimeline)` without "
                    + "`VStack(alignment: .deliveryTimeline)`) does nothing "
                    + "either; reverting the outer stack to `.center` leaves "
                    + "nodes zigzagging with row width. A hard-coded "
                    + "timestamp column (`.frame(width: 88, alignment: "
                    + ".trailing)`) aligns a static snapshot but truncates "
                    + "long localized timestamps or large Dynamic Type — a "
                    + "fixed-width workaround, not the content-driven custom "
                    + "axis (and `Spacer` or a flexible max-width frame in "
                    + "the row breaks content-sized rows). In Part B, relying "
                    + "on the symbol's default `.firstTextBaseline` leaves "
                    + "its lower-in-frame typographic anchor aligned, sitting "
                    + "higher than the centre-on-baseline position; overriding "
                    + "`.firstTextBaseline` on the title `Text` instead of "
                    + "the icon changes the title's baseline guide and "
                    + "lifts the icon above the title."
            )
        ) {
            DeliveryTimelineShowcase()
        } antiPattern: {
            BrokenAlignmentShowcase()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_9Demo()
    }
}
