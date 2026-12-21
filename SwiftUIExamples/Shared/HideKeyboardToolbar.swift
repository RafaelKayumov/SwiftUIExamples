import SwiftUI

/// Adds the "Hide keyboard" button to the keyboard accessory bar.
///
/// Two overloads cover the two focus styles used across the app: a single
/// `Bool` focus flag for one field, and an optional enum focus value for forms
/// with several fields. When several views in the same hierarchy share one
/// keyboard bar, pass `isActive:` (e.g. `focusedField != nil`) so only the
/// focused one contributes the button.
extension View {
    func hideKeyboardToolbar<Value: Hashable>(
        _ focus: FocusState<Value?>.Binding,
        isActive: Bool = true
    ) -> some View {
        modifier(
            HideKeyboardToolbarModifier(isActive: isActive) {
                focus.wrappedValue = nil
            }
        )
    }

    func hideKeyboardToolbar(
        _ focus: FocusState<Bool>.Binding,
        isActive: Bool = true
    ) -> some View {
        modifier(
            HideKeyboardToolbarModifier(isActive: isActive) {
                focus.wrappedValue = false
            }
        )
    }
}

private struct HideKeyboardToolbarModifier: ViewModifier {
    var isActive = true
    let hide: () -> Void

    func body(content: Content) -> some View {
        content.toolbar {
            if isActive {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()

                    Button(action: hide) {
                        Label(
                            "Hide keyboard",
                            systemImage: "keyboard.chevron.compact.down"
                        )
                    }
                }
            }
        }
    }
}
