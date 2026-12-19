# Module 03 — Layout

Module on layout and alignment.

**What this module drills.** The layout mental model: parent proposes, child determines, child
reports, parent places. Leaf views, layout-affecting modifiers, container views, and alignment.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 3.1 | Quote card | Modifier order: padding → background → clip → overlay | ✅ |
| 3.2 | Square star rating | Custom `Shape.sizeThatFits` | ✅ |
| 3.3 | Step label | `Text` wrap / truncate / shrink | ✅ |
| 3.4 | Right-aligned chevron | `Spacer` truncation trap vs flexible frame | ✅ |
| 3.5 | Accent bar card | `HStack` width distribution, `layoutPriority` | ✅ |
| 3.6 | Unread badge | `overlay`/`background` vs `ZStack`, `fixedSize` | ✅ |
| 3.7 | Dashboard header | `ViewThatFits` and `ScrollView` proposals | ✅ |
| 3.8 | Media gallery grid | `LazyVGrid` two-pass column bug | ✅ |
| 3.9 | Delivery timeline | Custom `AlignmentID`, content-driven axis, `firstTextBaseline` | ✅ |

## Key ideas

- Modifier order is tree order; `strokeBorder` vs `stroke` matters at the edges.
- `Spacer` has a minimum length and steals width from siblings; `.frame(maxWidth: .infinity,
  alignment:)` is the predictable replacement.
- `overlay`/`background` do not influence layout; `ZStack`'s size is the union of its subviews.
  `.fixedSize()` keeps an overlay's badge at its ideal size; custom alignment guides (`height / 2`,
  `width / 2`) centre the badge on the primary's corner without `.offset`.
- An `HStack` serves inflexible children first, then offers each flexible one `remaining / remainingCount`:
  a `Color`/`Shape` (unbounded) takes a full share, a `Text` (bounded) wraps. Pin siblings with
  `.frame(width:)` / `.fixedSize()`; `.layoutPriority` promotes a view into a higher group — needed only
  for a sibling that cannot be pinned, and it must be the last layout modifier.
- `LazyVGrid` runs the column algorithm twice: the layout pass splits the proposal among columns
  (equal splits for `flexible`, clamped to min/max) and reports the sum; the render pass recomputes
  from that reported width. With unequal minimums in a narrow fixed `.frame(width:)` the reported
  width exceeds the proposal and the second pass draws a different total — off-centre (60 / 120 in
  200: 225 → 237.5, +6.25 pt). Equal columns always agree; over-constrained pairs only overhang
  symmetrically (2 × 140 + 10 in 280). Give the grid enough proposal (fit threshold 250 for 60 / 120)
  or use `.adaptive(minimum:)`; column gaps live on `GridItem(spacing:)`, not `LazyVGrid(spacing:)`.
- `ViewThatFits` picks the first candidate whose ideal width fits the proposal (content-dependent
  crossings); `GeometryReader` accepts the proposed size and ignores its content's height — wrapped
  around a header it stretches the header card in a bounded parent and collapses to a 10 pt ideal
  height under a `nil` height proposal (vertical `ScrollView`). Measure in `.background` or use
  `onGeometryChange`; the scroll axis proposes `nil` height, keeping content-sized headers
  content-driven.
- Custom `AlignmentID` + `HorizontalAlignment(MyID.self)` registers a guide whose query passes
  through nested rows and day sections; `defaultValue(in:)` (centre) puts views without an explicit
  guide (day chips) on the same spine. Content-sized rows with a node-cell `.alignmentGuide` make the
  timestamp column content-driven; a fixed-width column or `Grid` works for static layouts but
  truncates long localized timestamps and large Dynamic Type. On a `.firstTextBaseline` row,
  overriding the symbol's `firstTextBaseline` with `VerticalAlignment.center` puts its centre on the
  first line's baseline; the default anchor sits lower in the frame, so removing the override raises
  the icon.
