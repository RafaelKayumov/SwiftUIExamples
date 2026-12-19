import SwiftUI

/// Demo host for Task 3.9: toggles for alignment guides and a longer
/// timestamp, the tracked-order card (Part A) and the "What's new" card
/// (Part B).
struct DeliveryTimelineShowcase: View {
    @State private var showsGuides = false
    @State private var usesLongTimestamp = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                toggle(
                    "Guides",
                    systemImage: "ruler",
                    isOn: showsGuides
                ) {
                    showsGuides.toggle()
                }
                toggle(
                    "Long timestamp",
                    systemImage: "clock",
                    isOn: usesLongTimestamp
                ) {
                    usesLongTimestamp.toggle()
                }
                Spacer(minLength: 0)
            }

            DeliveryTrackingCard(
                days: TimelineDayGroup.demo(
                    longTimestamp: usesLongTimestamp
                ),
                showsGuides: showsGuides
            )

            WhatsNewCard(showsGuides: showsGuides)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func toggle(
        _ title: String,
        systemImage: String,
        isOn: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.35)) { action() }
        } label: {
            Label(title, systemImage: systemImage)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(
                    isOn ? Color.accentColor : Color(.secondarySystemBackground),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}
