import SwiftUI

/// On-screen stand-in for an assertion: shows the value the model actually
/// stores and whether it is inside the range the UI promises to render.
///
/// The correct control keeps it green; the broken one turns it red the moment
/// an unclamped write lands — no Xcode console needed.
struct ModelInspector: View {
    let model: DisplaySettings

    private var isInRange: Bool {
        DisplaySettings.validRange.contains(model.brightnessPercent)
    }

    var body: some View {
        HStack(spacing: 8) {
            Text("stored \(model.brightnessPercent)")
                .monospacedDigit()

            Label(
                isInRange ? "in range" : "OUT OF RANGE",
                systemImage: isInRange
                    ? "checkmark.circle.fill"
                    : "exclamationmark.octagon.fill"
            )
            .foregroundStyle(isInRange ? Color.green : Color.red)
        }
        .font(.caption.weight(.medium))
    }
}
