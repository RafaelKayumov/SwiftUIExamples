# Module 05 — Animations

Module on animations and transitions.

**What this module drills.** Property animations vs transitions, implicit vs explicit control,
transactions, the `Animatable` protocol, transitions (legacy `AnyTransition` + iOS 17 `Transition`),
completion handlers, and the phase/keyframe subsystems.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 5.1 | New-message badge | Animate on business event, not every state change | ⬜ |
| 5.2 | Shake (Animatable) | Custom `animatableData`, iOS 15+ | ⬜ |
| 5.3 | Chained animations | `TransactionKey`, completion handlers | ⬜ |
| 5.4 | Asymmetric toast | Transitions: insertion vs removal, `zIndex`, `.id` | ⬜ |
| 5.5 | Pixelate transition | iOS 17 `Transition` protocol | ⬜ |
| 5.6 | Shake three ways | `Animatable` vs `phaseAnimator` vs `keyframeAnimator` | ⬜ |

## Key ideas

- Implicit animation is scoped to a **value**; explicit to a **callback**. The deprecated
  `.animation(_:)` (no `value:`) fires too broadly (e.g. on device rotation).
- `animatableData` must be a `VectorArithmetic`; the default `EmptyAnimatableData` silently disables
  animation.
- The animation curve must live **outside** the `if` branch that toggles a transition, or removal
  won't animate.
