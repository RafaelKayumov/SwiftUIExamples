import SwiftUI

/// The anti-pattern: the same control with the two mapping mistakes the manual
/// warns about — an unscaled slider setter and no clamping anywhere.
///
/// Tap "Anti-pattern" above and the orange banner says what to do; the badge
/// below says what actually happened. The console is not needed: the stored
/// value goes red while the controls keep looking plausible.
struct BrokenBrightnessControl: View {
    @State private var model = DisplaySettings()

    var body: some View {
        VStack(
            alignment: .leading,
            spacing: 16
        ) {
            explanationBanner

            HStack {
                Text("Brightness")

                Spacer()

                TextField(
                    "0…100",
                    text: textBinding
                )
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 56)

                Text("%")
                    .foregroundStyle(.secondary)
            }

            Slider(
                value: slider,
                in: 0...1
            )

            ModelInspector(model: model)

            Button("Reset to default") {
                model.brightnessPercent = DisplaySettings.defaultBrightness
            }
        }
    }

    /// Wrong #1: `Int($0)` drops the `× 100`. Every position below `1.0`
    /// becomes `0`, so the slider only ever writes `0` or `1`.
    private var slider: Binding<Double> {
        Binding(
            get: { Double(model.brightnessPercent) / 100 },
            set: { model.brightnessPercent = Int($0) }
        )
    }

    /// Wrong #2: a converting binding with no buffer and no clamp. It fights
    /// the cursor while typing, and `150` goes straight into the model.
    private var textBinding: Binding<String> {
        Binding(
            get: { String(model.brightnessPercent) },
            set: { model.brightnessPercent = Int($0) ?? model.brightnessPercent }
        )
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Try it: drag the slider — the value stays at 0 until the far right, because `Int($0)` forgot `× 100`. Then type 150 and dismiss the keyboard: nothing clamps it, and the badge below turns red while the controls still look reasonable.")
                .font(.footnote)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(
                cornerRadius: 12,
                style: .continuous
            )
        )
    }
}
