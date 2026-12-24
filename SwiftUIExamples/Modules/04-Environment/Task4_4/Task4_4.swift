import SwiftUI

// MARK: - Task 4.4 — Narrow environment reads
//
// A design-system gallery fed by a `@Observable` `DesignTokens` model in the
// environment. `DesignTokensShowCase` owns the model with `@State`, offers
// two capsule controls — "Bump accent" and "Bump radius" — and injects the
// instance above `DesignSystemGallery` through `\.designTokens`. Each bump
// mutates one property in place, so the host itself never re-renders.
//
// The gallery reads no token itself. Its two leaves read one property each:
// - `PaletteTile` reads `@Environment(\.designTokens.accentColor)`.
// - `LayoutMetrics` reads `@Environment(\.designTokens.cardRadius)`.
// Only the leaf whose property changed re-renders; the host, the gallery and
// the other leaf stay silent. Every view wears `.changePulse(...)` and logs
// `_printChanges()`; light-gray frame guides outline the host and gallery
// containers so the nesting is visible.
//
// Anti-pattern branch (`BrokenTokenReads`): the host and the shared gallery
// read the model for their chrome — a dot in `accentColor` and an `r = N`
// readout from `cardRadius` — so every bump re-renders both, which pulse
// alongside the one leaf whose token changed.
//
// Verify in Xcode:
// 1. Tap "Bump accent": only `PaletteTile` pulses and changes color; the
//    host, `LayoutMetrics` and `DesignSystemGallery` neither pulse nor log.
// 2. Tap "Bump radius": only `LayoutMetrics` pulses and updates (12 → 22 →
//    32); the host, `PaletteTile` and the gallery stay silent.
// 3. Console `_printChanges()`: the initial render logs all four views; each
//    bump adds only `PaletteTile: \DesignTokens.accentColor changed.` or
//    `LayoutMetrics: \DesignTokens.cardRadius changed.` — the host stays out.
// 4. Switch to "Anti-pattern": bump accent — `BrokenTokenReads`,
//    `BrokenTokensGallery` and `PaletteTile` pulse; bump radius — both shared
//    views and `LayoutMetrics` pulse. Console: host and gallery each log
//    `\DesignTokens.accentColor changed.` / `.cardRadius changed.`; the other
//    leaf stays silent.

struct Task4_4Demo: View {
    var body: some View {
        ExampleContainer(
            title: "4.4 · Narrow environment reads",
            description: ExampleDescription(
                what: "An app-wide **Design tokens** `@Observable` model in "
                    + "the environment: a `DesignTokens` class with "
                    + "`accentColor` and `cardRadius`, owned by the host "
                    + "`DesignTokensShowCase` and injected above the gallery "
                    + "through `\\.designTokens`. Both leaves read one property "
                    + "via a narrow key path — `PaletteTile` the accent color "
                    + "(gradient swatch), `LayoutMetrics` the card radius "
                    + "(rounded card showing `r = N`). **Bump accent** (indigo "
                    + "→ pink → teal → orange) and **Bump radius** (12 → 22 → "
                    + "32) mutate the model in place, so only the leaf reading "
                    + "that property re-renders; host and `DesignSystemGallery` "
                    + "read no token and stay silent. Every view logs "
                    + "`_printChanges()` and wears a dashed `.changePulse(...)` "
                    + "outline; light-gray frame guides outline the host and "
                    + "gallery containers so the nesting is visible. The "
                    + "**Anti-pattern** branch "
                    + "(`BrokenTokenReads`) "
                    + "has the host and the shared `BrokenTokensGallery` read "
                    + "the model for their chrome (`accentColor` dot + "
                    + "`cardRadius` readout), so both re-render and pulse on "
                    + "every bump.",
                principle: "`@Observable` records the properties a view reads "
                    + "during `body`; mutating a property invalidates only the "
                    + "views that read it. The host passes the model reference "
                    + "down without reading any property, so it never "
                    + "re-renders. Each leaf reads exactly one token through a "
                    + "derived environment key path "
                    + "(`\\.designTokens.accentColor` / "
                    + "`\\.designTokens.cardRadius`), so a bump re-evaluates "
                    + "only the addressed leaf; the parent gallery, which "
                    + "reads no token, stays out of every update. Keep reads as "
                    + "narrow as what the view draws.",
                solution: "`DesignTokens` is an `@Observable final class` with "
                    + "palette/radius cycles and `bumpAccent()` / "
                    + "`bumpRadius()`; `@Entry var designTokens: DesignTokens` "
                    + "exposes it through `EnvironmentValues` with a stable "
                    + "shared default (an inline class default is re-allocated "
                    + "on every read and warns). `DesignTokensShowCase` owns "
                    + "`@State private var tokens = DesignTokens()` and applies "
                    + "`.environment(\\.designTokens, tokens)` above "
                    + "`DesignSystemGallery`; the buttons call the model's "
                    + "in-place bump methods. `PaletteTile` reads "
                    + "`@Environment(\\.designTokens.accentColor)`, "
                    + "`LayoutMetrics` reads "
                    + "`@Environment(\\.designTokens.cardRadius)`; "
                    + "`DesignSystemGallery` reads no token. All four log "
                    + "`_printChanges()` and wear `.changePulse(...)` — after a "
                    + "bump only the addressed leaf pulses.",
                useCase: "Design-system tokens, themes, brand palettes, layout "
                    + "metrics and other large, frequently updated "
                    + "configuration values carried through the environment — "
                    + "and derived reads like "
                    + "`\\.dynamicTypeSize.isAccessibilitySize`, where a view "
                    + "cares about one aspect of a value that changes often.",
                antiPattern: "Reading tokens in shared containers: both "
                    + "`BrokenTokenReads` and `BrokenTokensGallery` read "
                    + "`@Environment(\\.designTokens)` for their chrome — a dot "
                    + "in `tokens.accentColor` and an `r = N` readout from "
                    + "`tokens.cardRadius` — so every bump re-renders both, "
                    + "which pulse alongside the addressed leaf. Light-gray "
                    + "frame guides outline the host and gallery containers, so "
                    + "the nesting is visible. The leaves "
                    + "stay narrow because `@Observable` tracks only what a "
                    + "body reads. A broad leaf "
                    + "(`@Environment(\\.designTokens)` + one property in "
                    + "`body`) behaves the same with an in-place model; use "
                    + "derived key paths and keep token reads in the leaf that "
                    + "draws them. Related traps: (1) inline `@Entry` class "
                    + "default — re-allocated on every read, compiler warning; "
                    + "initialize it elsewhere; (2) method-call key paths like "
                    + "`\\.designTokens.color(for: .accent)` — key paths "
                    + "cannot call methods."
            )
        ) {
            DesignTokensShowCase()
        } antiPattern: {
            BrokenTokenReads()
        }
    }
}

#Preview {
    NavigationStack {
        Task4_4Demo()
    }
}
