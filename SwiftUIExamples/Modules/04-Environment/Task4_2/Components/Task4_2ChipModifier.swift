import SwiftUI

/// The bridge between the environment and a `ChipStyle`: a `ViewModifier` is
/// a View boundary, so `@Environment(\.chipStyle)` installs here — a style
/// value is not a view and would always see the default (the 4.1 trap).
///
/// It owns the erasure and the per-chip input; the style owns the chrome.
struct ChipModifier: ViewModifier {
    let isSelected: Bool
    @Environment(\.chipStyle) private var style

    func body(content: Content) -> some View {
        let _ = Self._printChanges()
        AnyView(style.makeBody(AnyView(content), isSelected: isSelected))
    }
}

extension View {
    /// Renders the view as a chip in the ambient `\.chipStyle` — filled
    /// unless a `.chipStyle(...)` above says otherwise.
    func chip(isSelected: Bool = false) -> some View {
        modifier(ChipModifier(isSelected: isSelected))
    }
}
