# Module 04 — Environment

Module on the environment and component styles.

**What this module drills.** The environment as SwiftUI's built-in dependency injection: value
propagation, custom `EnvironmentKey`s, styleable components, and iOS 17 `@Environment(Type.self)`
vs legacy `@EnvironmentObject`.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 4.1 | Density-aware form | Legacy `EnvironmentKey` vs `@Entry`; read in `body`, never in `init` | ✅ |
| 4.2 | Chip style library | Style protocol + environment transport | ✅ |
| 4.3 | Toast service | `@Environment(Type.self)` vs `@EnvironmentObject` | ✅ |
| 4.4 | Narrow environment reads | Derived key paths, re-render granularity | ✅ |

## Key ideas

- Environment values flow **down the tree only**; a `.sheet`/`.fullScreenCover` starts a fresh
  environment unless you re-inject.
- With `@Observable`, a view re-renders only for the properties it reads in `body`:
  `@Environment(\.designTokens.accentColor)` and a one-property read through `@Environment(\.designTokens)`
  both track just that property when the model is mutated in place — so shared containers should read no
  token at all. A coarse dependency appears when the environment value itself is replaced (value-type
  tokens, or a fresh instance per edit).
- iOS 17 environment objects use the type itself as the key; the optional form is safe-but-silent,
  the non-optional form crashes loudly if missing.
