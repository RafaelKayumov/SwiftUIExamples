import SwiftUI

/// The `Double` end of the brightness value: a continuous `0…1` slider over a
/// whole-percentage model, laid over the scene it controls.
///
/// The scene is the card itself — the container clips it and floats the
/// Solution / Anti-pattern picker above it. The controls draw together in one
/// compact dock at the bottom, so the scene keeps most of the height.
struct BrightnessControl: View {
    /// A plain property is enough: the model's lifetime belongs to the demo
    /// root, and `@Observable` tracks the read where it happens. No `@Bindable`
    /// either — it would only project the identity `Binding<Int>`, and both
    /// controls need a converted `Binding<Double>` / `Binding<String>`.
    let model: DisplaySettings

    var body: some View {
        let _ = Self._printChanges()

        ZStack(alignment: .bottom) {
            SkyPreview(level: level)

            dock
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
        }
        .frame(height: 300)
        // White text on smoked glass: readable on a noon sky and at midnight
        // alike, so the controls never melt into the scene.
        .colorScheme(.dark)
        .animation(
            .easeOut(duration: 0.15),
            value: level
        )
    }

    // MARK: - Dock

    private var dock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                // Title and its metadata stack vertically: the row stays narrow
                // and `in range` never truncates next to the trailing field.
                VStack(alignment: .leading, spacing: 6) {
                    Text("Brightness")
                        .font(.subheadline.weight(.semibold))

                    ModelInspector(
                        model: model,
                        compact: true
                    )
                }

                Spacer(minLength: 0)

                PercentField(model: model)
            }

            HStack(spacing: 12) {
                Slider(
                    value: slider,
                    in: 0...1
                )
                .tint(.white)

                Button {
                    model.setClamped(DisplaySettings.defaultBrightness)
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(
                            Color.white.opacity(0.16),
                            in: Circle()
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Reset to default")
            }
        }
        .padding(12)
        .modifier(GlassSurface(cornerRadius: 20))
    }

    // MARK: - Bindings

    /// `Int` ⇄ `Double`: a continuous track over 100 whole steps.
    private var slider: Binding<Double> {
        Binding(
            get: { level },
            set: { model.setClamped(Int(($0 * 100).rounded())) }
        )
    }

    private var level: Double {
        Double(model.clampedPercent) / 100
    }
}
