import Observation

/// Single source of truth for the brightness demo.
///
/// The value is an `Int` on a `0…100` scale because a legacy service persists
/// it as JSON; every control derives from it. The only copy anywhere is the
/// text field's typing buffer, which is discarded on commit.
@Observable
final class DisplaySettings {
    static let validRange = 0...100
    static let defaultBrightness = 50

    var brightnessPercent = defaultBrightness

    /// Write side: every control funnels through here, so the stored value
    /// never leaves the range even if a caller forgets to clamp.
    func setClamped(_ percent: Int) {
        brightnessPercent = Self.clamp(percent)
    }

    /// Read side: a legacy payload could still arrive out of range, and the UI
    /// must not render what it cannot represent.
    var clampedPercent: Int {
        Self.clamp(brightnessPercent)
    }

    private static func clamp(_ value: Int) -> Int {
        min(
            max(
                value,
                validRange.lowerBound
            ),
            validRange.upperBound
        )
    }
}
