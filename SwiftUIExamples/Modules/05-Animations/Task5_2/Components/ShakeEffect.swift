import SwiftUI

/// Shakes the modified view left and right for `numberOfShakes` full sine
/// cycles. Only `numberOfShakes` is animatable: SwiftUI interpolates it across
/// the animation and re-executes `body` for every frame, while the start and
/// end offsets are both zero. `amplitude` is not in `animatableData`, so
/// changing it mid-shake applies immediately instead of interpolating.
struct ShakeEffect: ViewModifier, Animatable {
    var numberOfShakes: Double
    var amplitude: CGFloat

    var animatableData: Double {
        get { numberOfShakes }
        set { numberOfShakes = newValue }
    }

    func body(content: Content) -> some View {
        let _ = Self._printChanges()
        content.offset(
            x: -CGFloat(sin(numberOfShakes * 2 * .pi)) * amplitude
        )
    }
}
