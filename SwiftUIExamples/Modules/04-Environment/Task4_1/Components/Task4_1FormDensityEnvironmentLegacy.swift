import SwiftUI

/// Legacy (pre-iOS 18) approach: an `EnvironmentKey` enum with a default value
/// plus an `EnvironmentValues` subscript.
extension Task4_1 {
    enum FormDensityLegacyKey: EnvironmentKey {
        static let defaultValue: FormDensity = .comfortable
    }
}

extension EnvironmentValues {
    var formDensityLegacy: Task4_1.FormDensity {
        get {
            self[Task4_1.FormDensityLegacyKey.self]
        }
        set {
            self[Task4_1.FormDensityLegacyKey.self] = newValue
        }
    }
}
