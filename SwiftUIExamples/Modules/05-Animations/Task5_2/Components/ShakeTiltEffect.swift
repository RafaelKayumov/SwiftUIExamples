import SwiftUI

/// Two-value variant of `ShakeEffect`: `AnimatablePair<CGFloat, Double>`
/// interpolates `amplitude` and `numberOfShakes` together, and `body` adds a
/// small rotation to the horizontal offset so the field tilts while it shakes.
struct ShakeTiltEffect: ViewModifier, Animatable {
    var numberOfShakes: Double
    var amplitude: CGFloat

    var animatableData: AnimatablePair<CGFloat, Double> {
        get { AnimatablePair(amplitude, numberOfShakes) }
        set {
            amplitude = newValue.first
            numberOfShakes = newValue.second
        }
    }

    func body(content: Content) -> some View {
        let wave = sin(numberOfShakes * 2 * .pi)
        content
            .offset(x: -CGFloat(wave) * amplitude)
            .rotationEffect(.degrees(-wave * 4))
    }
}
