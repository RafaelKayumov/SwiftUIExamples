import SwiftUI
import Observation

/// Design-system tokens carried through the environment as an observable
/// reference model: mutating one property in place invalidates only the views
/// that read that property.
@Observable final class DesignTokens {
    var accentColor: Color = .indigo
    var cardRadius: CGFloat = 12

    func bumpAccent() {
        accentColor = Self.next(in: Self.palette, after: accentColor)
    }

    func bumpRadius() {
        cardRadius = Self.next(in: Self.radii, after: cardRadius)
    }

    private static let palette: [Color] = [.indigo, .pink, .teal, .orange]
    private static let radii: [CGFloat] = [12, 22, 32]

    private static func next<T: Equatable>(in values: [T], after value: T) -> T {
        guard let index = values.firstIndex(of: value) else { return values[0] }
        return values[(index + 1) % values.count]
    }
}

/// Stable default: `@Entry` with a class must not allocate a fresh instance
/// on every environment read.
private let defaultDesignTokens = DesignTokens()

extension EnvironmentValues {
    @Entry var designTokens: DesignTokens = defaultDesignTokens
}
