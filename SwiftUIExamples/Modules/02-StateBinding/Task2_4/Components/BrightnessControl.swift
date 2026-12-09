import SwiftUI

/// The `Double` end of the brightness value: a continuous `0…1` slider over a
/// whole-percentage model, plus the reset that writes the same field.
struct BrightnessControl: View {
    /// A plain property is enough: the model's lifetime belongs to the demo
    /// root, and `@Observable` tracks the read where it happens. No `@Bindable`
    /// either — it would only project the identity `Binding<Int>`, and both
    /// controls need a converted `Binding<Double>` / `Binding<String>`.
    let model: DisplaySettings

    var body: some View {
        let _ = Self._printChanges()

        VStack(
            alignment: .leading,
            spacing: 16
        ) {
            HStack {
                Text("Brightness")

                Spacer()

                PercentField(model: model)
            }

            Slider(
                value: slider,
                in: 0...1
            )

            HStack {
                ModelInspector(model: model)

                Spacer()

                Text(
                    "slider "
                        + slider.wrappedValue.formatted(
                            .number.precision(.fractionLength(2))
                        )
                )
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
            }

            Button("Reset to default") {
                model.setClamped(DisplaySettings.defaultBrightness)
            }
        }
    }

    /// `Int` ⇄ `Double`: a continuous track over 100 whole steps.
    private var slider: Binding<Double> {
        Binding(
            get: { Double(model.clampedPercent) / 100 },
            set: { model.setClamped(Int(($0 * 100).rounded())) }
        )
    }
}
