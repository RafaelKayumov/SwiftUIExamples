# Module 01 — View Trees

Module on view trees and identity.

**What this module drills.** How SwiftUI code becomes a *view tree*, how that tree becomes a
persistent *render tree* with identity, and how identity governs state, `task` lifetime, and
modifier behavior.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 1.1 | Editable profile row | Stable identity: ternary modifiers vs `if/else` branches | ✅ scaffold |
| 1.2 | Settings row with `@ViewBuilder` | `TupleView`, slots, the `Group` modifier trap | ✅ scaffold |
| 1.3 | Presence polling | Node lifetime as a poll signal: one shared registry per user | ✅ scaffold |

## Key ideas

- `if condition { A } else { B }` creates two **different branches with different identity**; a
  ternary **inside a modifier** does not change identity.
- `onAppear`/`onDisappear` fire many times; `task` is bound to node identity and cancels on
  disappearance.
- `.id(_:)` is not a silver bullet — it can force recreation when you least want it, and it
  cannot merge two nodes that live under different parents.
- A node's `.task` answers “is this node still in the render tree?”, not “should the app do
  this work?”. When several nodes represent one model object, count subscriptions in the model
  and run the work once.
