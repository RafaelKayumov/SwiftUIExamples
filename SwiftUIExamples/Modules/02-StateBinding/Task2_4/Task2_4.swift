import SwiftUI

// MARK: - Task 2.4 — Settings control with derived and clamped bindings
//
// A "Display brightness" row in a settings screen. One source of truth — an
// `Int` percentage `0…100` on a model persisted for a legacy service — drives
// three linked pieces: a `Slider` over `0…1`, a numeric text field editing the
// same value, and a "Reset to default" button writing `50` back. No control
// may ever display an out-of-range value, even if the model is corrupted.
//
// Shape:
//   Task2_4Demo           owns `DisplaySettings` (`@State` — this demo has no
//                         settings tab to own it), reads no value itself, and
//                         passes `contentPadding: 0` so the scene reaches the
//                         card edges instead of sitting in a card inside a card
//   └─ BrightnessControl  `let model: DisplaySettings` — injected, never
//      │                  `@State`, so its lifetime stays with the root
//      ├─ PercentField    dock row 1, trailing: `Int` ⇄ `String` with a
//      │                  `@State` buffer parsed and clamped on submit / focus
//      │                  loss, so keystrokes re-render that leaf only
//      ├─ Slider          dock row 2: `Int` ⇄ `Double`, `Binding(get:set:)`
//      ├─ ModelInspector  compact metadata right of the title: `stored N · in range`
//      ├─ SkyPreview      fills the card: sun sets, stars appear
//      ├─ GlassSurface    one glass dock under all of it; Liquid Glass on
//      │                  iOS 26+, thin material on 18–25
//      └─ Reset button    a round icon button writing `50` via `setClamped(_:)`
//
// The container can float its Solution / Anti-pattern switcher over the content
// (`variantPicker: .overlay`): a glass bar pinned to the top edge, square bottom
// corners, content running underneath — the native segmented style paints an
// opaque track, so the overlay uses custom glass buttons instead.
//
// Anti-pattern branch — `BrokenBrightnessControl`: the same layout with
// `set: { model.brightnessPercent = Int($0) }` (the `× 100` is gone) and a
// converting field binding with no buffer and no clamp. `ModelInspector` turns
// red as soon as the stored value leaves `0…100`.
//
// Verify in Xcode:
// 1. Drag the slider: the underlying `Int` moves in whole steps 0…100, the
//    field follows live, the sun crosses the sky and stars fade in — neither
//    control leaves the range.
// 2. Type "150", then dismiss the keyboard ("Hide keyboard", or scroll the
//    page): clamps to `100`, the slider jumps right. `-20` (hardware
//    keyboard only — `.numberPad` has no minus) clamps to `0`.
// 3. Type "abc" and dismiss: rejected — the field reverts to the previous
//    integer, the model is untouched.
// 4. "Reset to default" sets slider, field and model to `50` at once, even
//    with the keyboard up — one source of truth, several projections.
// 5. Type a digit: only `PercentField` logs a change. `BrightnessControl`
//    logs once per commit, when the model actually changes.
// 6. Bindings are computed on every render, never cached, so a value changed
//    from outside is reflected immediately by both controls.
// 7. Switch to "Anti-pattern": the slider stays at `0` until the far right,
//    and typing `150` then dismissing the keyboard leaves `stored 150` with a
//    red "OUT OF RANGE" badge while the field and slider still look plausible.

struct Task2_4Demo: View {
    /// The model's lifetime belongs to this screen — the stand-in for a
    /// settings tab. `@State` creates it once per node and keeps it across
    /// re-renders; no singleton, no `@State` inside the leaf (see Task 2.3).
    @State private var settings = DisplaySettings()

    var body: some View {
        ExampleContainer(
            title: "2.4 · Brightness control",
            description: ExampleDescription(
                what: "A **Display brightness** row with three linked pieces: "
                    + "a `Slider` over `0…1`, a numeric text field editing the "
                    + "same value as an integer percentage `0…100`, and a "
                    + "**Reset to default** button that writes `50` back. The "
                    + "whole card is a night-landscape scene — the sun sets and "
                    + "the stars come out as the value drops — with the controls "
                    + "floating over it on glass. The model stores brightness as "
                    + "an `Int` on a `0…100` scale because a legacy service "
                    + "persists it — yet the UI must never show an out-of-range "
                    + "value, even when the model is corrupted.",
                principle: "A `Binding` is nothing more than a **getter/setter "
                    + "pair**. Any computed property with both a getter and a "
                    + "setter can be bound to, and `Binding(get:set:)` is the "
                    + "escape hatch when the mapping is non-trivial: `Double` ⇄ "
                    + "`Int` with scaling and clamping, `Int` ⇄ `String` with "
                    + "parsing. The view then never duplicates the value — it "
                    + "projects one source of truth into the shape each control "
                    + "expects, so the slider, the field and the reset button "
                    + "cannot disagree. `@Bindable` would not help here: on an "
                    + "`@Observable` class it only projects the identity "
                    + "`Binding<Int>`, while this screen needs a converted "
                    + "`Double` and `String`, so both bindings are built by "
                    + "hand.",
                solution: "`DisplaySettings` is an `@Observable final class` "
                    + "holding `brightnessPercent: Int = 50`, with "
                    + "`setClamped(_:)` on the write side and `clampedPercent` "
                    + "on the read side, so neither control can push or display "
                    + "an out-of-range value. The demo root creates the model "
                    + "once with `@State` and hands it down; "
                    + "`BrightnessControl` takes it as a plain property — "
                    + "`@State` there would tie the model's lifetime to the "
                    + "leaf's identity. The slider gets a `Binding<Double>` "
                    + "whose getter divides the clamped percentage by `100` and "
                    + "whose setter rounds back to `Int`; reset writes `50` "
                    + "through `setClamped`. The text field is its own leaf, "
                    + "`PercentField`, with a `@State` buffer parsed and clamped "
                    + "on submit or focus loss and resynced from the model — so "
                    + "keystrokes re-render that leaf only. `SkyPreview` fills the "
                    + "whole demo card behind the controls (the container takes "
                    + "`contentPadding: 0` for it) and turns the same clamped "
                    + "value into a scene: the sun sets, the sky cross-fades "
                    + "through dusk into night, stars and moon fade in. The "
                    + "Solution / Anti-pattern switcher floats over the scene as "
                    + "glass (`variantPicker: .overlay`), and the controls share "
                    + "one compact `GlassSurface` dock — Liquid Glass on iOS 26, "
                    + "a thin material on 18–25 — under a forced dark scheme, so "
                    + "white text stays readable on a noon sky and at midnight.",
                useCase: "Settings screens and inspector panels where the "
                    + "persisted value, the control's type and the user's "
                    + "editing style all disagree — a `0…100` JSON payload "
                    + "behind a `0…1` slider and a free-text percentage field. "
                    + "The same shape covers unit conversion, colour channels, "
                    + "and any legacy schema you cannot change.",
                antiPattern: "`BrokenBrightnessControl` keeps the same layout "
                    + "and swaps in the two mapping mistakes. (1) "
                    + "`set: { model.brightnessPercent = Int($0) }` — the missing "
                    + "`× 100` turns every slider position below `1.0` into `0`, "
                    + "so the track only ever writes `0` or `1` and the thumb "
                    + "snaps back on release. (2) A converting `String` binding "
                    + "with no buffer and no clamp: typing `150` puts `150` "
                    + "straight into the model, the field shows it, the slider is "
                    + "pinned to the right edge. Neither mistake needs the "
                    + "console — `ModelInspector` reads the **stored** `Int` and "
                    + "turns the badge red the moment it leaves `0…100`, while "
                    + "the controls still look reasonable."
            ),
            contentPadding: 0,
            variantPicker: .overlay
        ) {
            BrightnessControl(model: settings)
        } antiPattern: {
            BrokenBrightnessControl()
        }
    }
}

#Preview {
    NavigationStack {
        Task2_4Demo()
    }
}
