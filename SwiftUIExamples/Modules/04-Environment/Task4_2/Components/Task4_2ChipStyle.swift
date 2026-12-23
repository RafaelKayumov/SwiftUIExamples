import SwiftUI

/// A style for chips — the custom-component counterpart of `ButtonStyle`.
///
/// The content arrives erased to `AnyView`: `Body` is a fixed concrete type
/// per style, so `makeBody` cannot be generic over the caller's view type (a
/// `some View` parameter would be a generic method and could no longer
/// witness `Body`). `isSelected` rides alongside as the per-chip input.
///
/// The style draws only the chrome; reading the environment belongs to the
/// `.chip()` modifier, and where the chip sits belongs to the caller.
protocol ChipStyle {
    associatedtype Body: View

    @ViewBuilder
    func makeBody(_ content: AnyView, isSelected: Bool) -> Body
}

extension EnvironmentValues {
    /// The ambient chip style. `@Entry` synthesizes the `EnvironmentKey` and
    /// its default — a chip with no `.chipStyle(...)` above renders filled.
    @Entry var chipStyle: any ChipStyle = FilledChipStyle()
}

extension View {
    /// Writes the style for every chip below — the chip analogue of
    /// `.buttonStyle(_:)`. Scoped: the nearest writer wins and a parent can
    /// never read the style a child applied.
    func chipStyle(_ style: any ChipStyle) -> some View {
        environment(\.chipStyle, style)
    }
}

// MARK: - Convenience factories
// `where Self == …` lets `.chipStyle(.outlined)` read like an enum case.

extension ChipStyle where Self == FilledChipStyle {
    static var filled: FilledChipStyle { FilledChipStyle() }
}

extension ChipStyle where Self == OutlinedChipStyle {
    static var outlined: OutlinedChipStyle { OutlinedChipStyle() }
}

extension ChipStyle where Self == GhostChipStyle {
    static var ghost: GhostChipStyle { GhostChipStyle() }
}
