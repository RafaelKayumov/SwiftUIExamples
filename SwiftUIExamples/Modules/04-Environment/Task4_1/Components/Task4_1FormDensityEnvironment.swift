import SwiftUI

/// Modern (iOS 18) approach: `@Entry` synthesizes the key and its default.
extension EnvironmentValues {
    @Entry var formDensity: Task4_1.FormDensity = .comfortable
}

extension View {
    /// Sugar for `.environment(\.formDensity, density)`.
    func formDensity(_ density: Task4_1.FormDensity) -> some View {
        environment(\.formDensity, density)
    }
}
