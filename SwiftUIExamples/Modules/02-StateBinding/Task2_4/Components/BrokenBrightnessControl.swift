import SwiftUI

/// The anti-pattern: the same card, the same scene, the same dock — with the
/// two mapping mistakes the manual warns about: an unscaled slider setter and
/// no clamping anywhere.
///
/// The line in the dock says what to do; `ModelInspector` and the scene say
/// what actually happened. No console needed.
struct BrokenBrightnessControl: View {
    @State private var model = DisplaySettings()
    @FocusState private var isEditing: Bool

    var body: some View {
        let _ = Self._printChanges()

        ZStack(alignment: .bottom) {
            // Raw value, deliberately unclamped: the scene breaks visibly when
            // the model leaves `0…100`.
            SkyPreview(level: Double(model.brightnessPercent) / 100)

            dock
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
        }
        .frame(height: 300)
        .colorScheme(.dark)
        .animation(
            .easeOut(duration: 0.15),
            value: model.brightnessPercent
        )
    }

    // MARK: - Dock

    private var dock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.caption)

                Text("Slider writes only 0 or 1; typing 150 is never clamped.")
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.orange)

            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Brightness")
                        .font(.subheadline.weight(.semibold))

                    ModelInspector(
                        model: model,
                        compact: true
                    )
                }

                Spacer(minLength: 0)

                percentField
            }

            HStack(spacing: 12) {
                Slider(
                    value: slider,
                    in: 0...1
                )
                .tint(.white)

                Button {
                    model.brightnessPercent = DisplaySettings.defaultBrightness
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

    /// Wrong #2: a converting binding with no buffer and no clamp. It fights
    /// the cursor while typing, and `150` goes straight into the model.
    private var percentField: some View {
        HStack(spacing: 3) {
            TextField(
                "0…100",
                text: Binding(
                    get: { String(model.brightnessPercent) },
                    set: { model.brightnessPercent = Int($0) ?? model.brightnessPercent }
                )
            )
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .font(.body.monospacedDigit().weight(.semibold))
            .frame(width: 46)
            .focused($isEditing)

            Text("%")
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            Color.white.opacity(0.15),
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
                Color.white.opacity(0.4),
                lineWidth: 1
            )
        )
        .tint(.white)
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

    /// Wrong #1: `Int($0)` drops the `× 100`. Every position below `1.0`
    /// becomes `0`, so the slider only ever writes `0` or `1`.
    private var slider: Binding<Double> {
        Binding(
            get: { Double(model.brightnessPercent) / 100 },
            set: { model.brightnessPercent = Int($0) }
        )
    }
}
