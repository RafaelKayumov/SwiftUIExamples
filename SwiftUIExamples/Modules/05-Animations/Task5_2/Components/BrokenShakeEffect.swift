import SwiftUI

/// Anti-pattern: conforms to `Animatable` but never overrides
/// `animatableData`. The default `EmptyAnimatableData` tells SwiftUI there is
/// nothing to interpolate — `numberOfShakes` jumps straight to its target, so
/// the sine offset is evaluated only at whole-number values (where
/// `sin(2πk) == 0`) and the field never moves. `_printChanges()` logs one
/// render per tap instead of a stream of interpolated frames.
struct BrokenShakeEffect: ViewModifier, Animatable {
    var numberOfShakes: Double
    var amplitude: CGFloat

    // No animatableData override: inherits the default EmptyAnimatableData.

    func body(content: Content) -> some View {
        let _ = Self._printChanges()
        content.offset(
            x: -CGFloat(sin(numberOfShakes * 2 * .pi)) * amplitude
        )
    }
}
