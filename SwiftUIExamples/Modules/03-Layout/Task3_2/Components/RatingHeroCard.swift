import SwiftUI

/// The interactive product-review card: a large `RatingStar` whose fill is
/// driven by the slider, with the rating read out alongside it. It is the
/// "star next to a rating" use case from the task, and the live sweep proves
/// the fill is clipped across the star's full frame.
struct RatingHeroCard: View {
    @Binding var fill: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                RatingStar(
                    fill: fill,
                    outlineColor: .white.opacity(0.28),
                    fillColor: .yellow,
                    lineWidth: 2
                )
                .frame(width: 64, height: 64)
                .shadow(color: .yellow.opacity(0.3), radius: 10)

                VStack(alignment: .leading, spacing: 1) {
                    Text("RATE THIS PRODUCT")
                        .font(.caption2.weight(.bold))
                        .tracking(1.1)
                        .foregroundStyle(.yellow.opacity(0.9))

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(
                            fill * 5,
                            format: .number.precision(.fractionLength(1))
                        )
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)

                        Text("/ 5")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.55))
                    }

                    Text("Slide to sweep the fill")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                }

                Spacer(minLength: 0)
            }

            Slider(value: $fill, in: 0...1)
                .tint(.yellow)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.11, green: 0.13, blue: 0.30),
                            Color(red: 0.27, green: 0.12, blue: 0.38),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
        )
    }
}

#Preview {
    RatingHeroCard(fill: .constant(0.8))
        .padding()
}
