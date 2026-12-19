import SwiftUI

/// Product chrome around `DeliveryTimeline`: an order header with a status
/// pill and the timeline card. `DeliveryTimeline` owns the custom axis.
struct DeliveryTrackingCard: View {
    let days: [TimelineDayGroup]
    let showsGuides: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)

            DeliveryTimeline(days: days, showsGuides: showsGuides)
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 12)

            caption(
                "All node centres and day chips share one spine. The "
                    + "longest timestamp sets the column; timestamps "
                    + "right-align toward it and descriptions start after it."
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.accentColor,
                                Color.accentColor.opacity(0.65)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: "shippingbox.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("Order #4821")
                    .font(.headline)
                Text("Arriving by 18:00")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 6)

            Text("Out for delivery")
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.accentColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.accentColor.opacity(0.14), in: Capsule())
                .overlay(
                    Capsule().strokeBorder(
                        Color.accentColor.opacity(0.25),
                        lineWidth: 0.5
                    )
                )
                .fixedSize()
        }
    }

    private func caption(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "info.circle")
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
}
