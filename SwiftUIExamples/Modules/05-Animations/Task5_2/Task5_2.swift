import SwiftUI

// MARK: - Task 5.2 — "Shake" feedback without iOS 17 APIs (custom `Animatable`)
//
// A gradient "Welcome back" login card whose password field shakes on a wrong
// password, plus a "Shake lab" card for its parameters. `swiftui` unlocks the
// card (the lock opens, the gradient warms to green, the status confirms);
// anything else increments `shakes` and the field shakes. The shake starts
// and ends at offset 0, so a plain state-driven animation has nothing to
// interpolate: `ShakeEffect: ViewModifier, Animatable` forwards
// `numberOfShakes` through `animatableData` and SwiftUI interpolates it
// across the curve, driving `-sin(numberOfShakes * 2 * .pi) * amplitude` on
// each frame. `.animation(.default, value: shakes)` scopes the animation to
// the counter.
//
// Solution:
// - `ShakeEffect` (`numberOfShakes: Double`, `amplitude: CGFloat`): main
//   variant — `animatableData: Double` forwards `numberOfShakes` only, so
//   changing `amplitude` mid-shake snaps; `_printChanges()` in `body` logs
//   every interpolated frame.
// - `ShakeTiltEffect`: the "Shake + tilt" pill — `animatableData:
//   AnimatablePair<CGFloat, Double>` (amplitude, numberOfShakes) plus a ±4°
//   rotation paired with the offset.
// - `LoginForm`: password `SecureField` with clear button, "Log in" button,
//   status line with the hint (`swiftui`), variant pills, `Stepper` for
//   shakes per tap (1…6), `Slider` for amplitude (0…40 pt), shared "Hide
//   keyboard" toolbar item.
//
// Anti-pattern branch (`BrokenShakeLogin`):
// - Missing `animatableData` (`BrokenShakeEffect`): `shakes` climbs and
//   `.animation(.default, value: shakes)` fires, but `EmptyAnimatableData`
//   leaves nothing to interpolate — the field stays still; `_printChanges()`
//   logs one render per tap instead of a frame stream.
// - Bool-driven `.offset(x: isNudged ? 12 : 0)`: only two endpoints — the
//   field hops 12 pt aside and stays displaced; the next tap hops it back.
//
// Verify in Xcode:
// 1. Tap "Log in" with a wrong password — the field shakes left → right →
//    back in one continuous curve. `_printChanges()` in `ShakeEffect.body`
//    logs many interpolated renders during the shake, not one.
// 2. Tap "Log in" mid-shake — the next shake continues from the current
//    offset instead of restarting from zero.
// 3. Raise "Shakes per tap" / "Amplitude" — the readout updates live; the
//    field oscillates more times per tap and shakes wider. Dragging Amplitude
//    mid-shake snaps instead of animating (it is outside `ShakeEffect`'s
//    `animatableData`).
// 4. Switch to "Shake + tilt" — the field shakes with a simultaneous ±4°
//    rotation (`ShakeTiltEffect`, `AnimatablePair`).
// 5. Type `swiftui` and tap "Log in" — the card unlocks (open lock, green
//    gradient, green status); a wrong password locks it back and shakes.
// 6. Switch to "Anti-pattern": (1) Log in increments `shakes` but the field
//    does not move; console logs one `BrokenShakeEffect` render per tap.
//    (2) Log in slides the field 12 pt right and leaves it there; tap again
//    to slide it back.

struct Task5_2Demo: View {
    var body: some View {
        ExampleContainer(
            title: "5.2 · Shake (Animatable)",
            description: ExampleDescription(
                what: "A gradient **Welcome back** login card (`SecureField` "
                    + "for the password + **Log in** button) whose password "
                    + "field shakes on a wrong password. `swiftui` unlocks the "
                    + "card (open lock, green gradient, green status); "
                    + "anything else locks it back and shakes. The shake "
                    + "starts and ends at the same visual state (offset 0), so "
                    + "it is driven by a custom `ShakeEffect: ViewModifier, "
                    + "Animatable` whose `animatableData` forwards "
                    + "`numberOfShakes`. A **Shake lab** card tunes **shakes "
                    + "per tap** (`Stepper`, 1–6), **amplitude** (`Slider`, "
                    + "0–40 pt) and switches the variant: **Shake** "
                    + "(`animatableData: Double`) or **Shake + tilt** "
                    + "(`AnimatablePair<CGFloat, Double>` with a simultaneous "
                    + "±4° rotation).",
                principle: "`Animatable` requires a single "
                    + "`animatableData: VectorArithmetic` (`Double`, "
                    + "`CGFloat` and `AnimatablePair` conform). When that "
                    + "value changes, SwiftUI interpolates between the old "
                    + "and new values across the animation curve and "
                    + "re-executes `body` for each interpolated value. The "
                    + "default is `EmptyAnimatableData` — forget to forward "
                    + "it and the modifier compiles but never interpolates. "
                    + "\"Finish where you started\" effects are the canonical "
                    + "case: the rendered start and end states are identical, "
                    + "so only an interpolated value inside the modifier can "
                    + "move the field. The shake machinery is available before "
                    + "iOS 17 — no `phaseAnimator` or `keyframeAnimator` "
                    + "needed.",
                solution: "`ShakeEffect: ViewModifier, Animatable` holds "
                    + "`var numberOfShakes: Double` and "
                    + "`var amplitude: CGFloat`; its `animatableData: Double` "
                    + "get/sets `numberOfShakes`, and `body` offsets the "
                    + "content by `-sin(numberOfShakes * 2 * .pi) * "
                    + "amplitude` with `_printChanges()` logging every "
                    + "interpolated frame. `ShakeTiltEffect` uses "
                    + "`animatableData: AnimatablePair<CGFloat, Double>` "
                    + "(amplitude, numberOfShakes) and adds "
                    + "`.rotationEffect(.degrees(-sin(...) * 4))`. `LoginForm` "
                    + "owns `@State` `password`, `shakes`, `amplitude`, "
                    + "`shakesPerTap`, `variant`, `isUnlocked` and a "
                    + "`@FocusState`; `shakeableField` applies `.modifier("
                    + "ShakeEffect(numberOfShakes: Double(shakes * "
                    + "shakesPerTap), amplitude: amplitude))` with "
                    + "`.animation(.default, value: shakes)` (or "
                    + "`ShakeTiltEffect` for the tilt pill). **Log in** "
                    + "increments `shakes` unless the password is `swiftui`, "
                    + "which unlocks the card via "
                    + "`withAnimation(.easeInOut(duration: 0.25))`. The Shake "
                    + "lab is the shared `SegmentedControl` pills, a "
                    + "`Stepper` (1…6), a `Slider` (0…40) and the shared "
                    + "`hideKeyboardToolbar` on the keyboard.",
                useCase: "Error feedback on form fields — a wrong password, "
                    + "invalid input — and other transient \"finish where you "
                    + "started\" effects that must run on iOS 15/16 as well "
                    + "as iOS 17+: a `ViewModifier` with `Animatable` works "
                    + "in any SwiftUI version without the newer animation "
                    + "subsystems.",
                antiPattern: "Two traps, both in the anti-pattern branch. (1) "
                    + "`BrokenShakeEffect` omits the `animatableData` "
                    + "override, so it inherits `EmptyAnimatableData`: the "
                    + "counter climbs and `.animation(.default, value: "
                    + "shakes)` runs, but nothing interpolates — at "
                    + "whole-number shakes `sin(2πk) == 0` at both ends, so "
                    + "the field does not move at all (one `_printChanges()` "
                    + "render per tap instead of a frame stream). (2) A plain "
                    + "Bool-driven `.offset(x: isNudged ? 12 : 0)` has only "
                    + "two endpoints: one tap hops the field 12 pt aside and "
                    + "leaves it there, the next tap hops it back — a nudge, "
                    + "not a left → right → back shake. Related traps: "
                    + "`amplitude` is not in "
                    + "`ShakeEffect`'s `animatableData`, so changing it "
                    + "mid-shake snaps (the `ShakeTiltEffect` pair carries "
                    + "amplitude alongside `numberOfShakes`); a two-value "
                    + "effect needs `AnimatablePair`; "
                    + "`animatableData` must conform to `VectorArithmetic` — "
                    + "`Angle` does not and fails to compile."
            )
        ) {
            LoginForm()
        } antiPattern: {
            BrokenShakeLogin()
        }
    }
}

#Preview {
    NavigationStack {
        Task5_2Demo()
    }
}
