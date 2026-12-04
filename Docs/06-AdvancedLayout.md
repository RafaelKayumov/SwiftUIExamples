# Module 06 — Advanced Layout

Module on custom layout.

**What this module drills.** Custom layout with the `Layout` protocol, preference-based geometry,
flow layouts without iOS 16 APIs, coordinate spaces and anchors, `matchedGeometryEffect`, and
variadic views.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 6.1 | Fluid tag cloud | `Layout` protocol | ⬜ |
| 6.2 | Sticky section headers | `PreferenceKey`, coordinate spaces | ⬜ |
| 6.3 | Flow layout (iOS 15) | `ZStack` + preferences, no `Layout` protocol | ⬜ |
| 6.4 | Onboarding highlight | Anchors, coordinate spaces | ⬜ |
| 6.5 | Hero transition | `matchedGeometryEffect` grid → detail | ⬜ |
| 6.6 | Flying heart | `matchedGeometryEffect` by swapping IDs | ⬜ |
| 6.7 | Heterogeneous container | Variadic views and `Layout` protocol | ⬜ |

## Key ideas

- The `Layout` protocol separates measurement (`sizeThatFits`) from placement (`placeSubviews`) and
  natively handles heterogeneous variadic subviews.
- Preferences propagate values **up** the tree; use `GeometryReader` in `.background`/`.overlay` to
  measure without breaking layout.
- `matchedGeometryEffect`: apply `.frame` **before** the effect on the source, and set
  `isSource: false` on the destination.
