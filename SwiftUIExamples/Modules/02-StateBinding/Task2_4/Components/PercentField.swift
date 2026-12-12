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

        HStack(spacing: 3) {
            TextField(
                "0…100",
                text: $textBuffer
            )
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .font(.body.monospacedDigit().weight(.semibold))
            .frame(width: 46)
            .focused($isEditing)
            .onSubmit(commit)
            .onChange(of: isEditing) { _, editing in
                if !editing {
                    commit()
                }
            }

            Text("%")
                .foregroundStyle(.white.opacity(0.7))
        }
        // The chrome is the affordance: a filled, bordered box reads as an
        // input even before you tap it; the border brightens while editing.
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            Color.white.opacity(isEditing ? 0.26 : 0.15),
            in: RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
        )
        .overlay(
            RoundedRectangle(
                cornerRadius: 10,
                style: .continuous
            )
            .strokeBorder(
                Color.white.opacity(isEditing ? 0.9 : 0.4),
                lineWidth: 1
            )
        )
        .tint(.white)
        .animation(
            .easeOut(duration: 0.15),
            value: isEditing
        )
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
