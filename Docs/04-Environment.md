# Module 04 — Environment

Module on the environment and component styles.

**What this module drills.** The environment as SwiftUI's built-in dependency injection: value
propagation, custom `EnvironmentKey`s, styleable components, and iOS 17 `@Environment(Type.self)`
vs legacy `@EnvironmentObject`.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 4.1 | Density-aware form | Legacy `EnvironmentKey` vs `@Entry`; read in `body`, never in `init` | ✅ |
| 4.2 | Chip style library | Style protocol + environment transport | ⬜ |
| 4.3 | Toast service | `@Environment(Type.self)` vs `@EnvironmentObject` | ⬜ |
| 4.4 | Narrow environment reads | Derived key paths, re-render granularity | ⬜ |

## Key ideas

- Environment values flow **down the tree only**; a `.sheet`/`.fullScreenCover` starts a fresh
  environment unless you re-inject.
- `@Environment(\.designTokens.accentColor)` (narrow key path) updates only that consumer; reading
  `\.designTokens` then a property inside `body` marks the whole struct as a dependency.
- iOS 17 environment objects use the type itself as the key; the optional form is safe-but-silent,
  the non-optional form crashes loudly if missing.
