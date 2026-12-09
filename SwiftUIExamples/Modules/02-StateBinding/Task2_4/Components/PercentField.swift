import SwiftUI

/// The `String` end of the brightness value: formats the `Int` model, parses
/// and clamps what the user types.
///
/// The typing buffer lives here, not in `BrightnessControl`, so a keystroke
/// re-renders this leaf and nothing else — the same granularity rule as 2.2.
struct PercentField: View {
    /// A plain property is enough: the model's lifetime belongs to the demo
    /// root, and `@Observable` tracks the read where it happens.
    let model: DisplaySettings

    @State private var textBuffer = ""
    @FocusState private var isEditing: Bool

    var body: some View {
        let _ = Self._printChanges()

        HStack {
            TextField(
                "0…100",
                text: $textBuffer
            )
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .frame(width: 56)
            .focused($isEditing)
            .onSubmit(commit)
            .onChange(of: isEditing) { _, editing in
                if !editing {
                    commit()
                }
            }

            Text("%")
                .foregroundStyle(.secondary)
        }
        .onAppear { textBuffer = "\(model.clampedPercent)" }
        // The value can also move from outside (slider, reset).
        .onChange(of: model.brightnessPercent) { _, _ in
            textBuffer = "\(model.clampedPercent)"
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()

                Button {
                    isEditing = false
                } label: {
                    Label(
                        "Hide keyboard",
                        systemImage: "keyboard.chevron.compact.down"
                    )
                }
            }
        }
    }

    /// Parse → clamp → resync. The resync is what reverts "abc".
    private func commit() {
        if let value = Int(textBuffer) {
            model.setClamped(value)
        }
        textBuffer = "\(model.clampedPercent)"
    }
}
