import Foundation

/// One day section of the delivery timeline, ordered newest-first.
struct TimelineDayGroup: Identifiable {
    let title: String
    let events: [TimelineEventItem]

    var id: String { title }

    /// Demo data: Today sits above Yesterday and newer events sit above
    /// older ones. `longTimestamp` swaps 12:40 for a longer label to
    /// exercise the content-driven timestamp column.
    static func demo(longTimestamp: Bool) -> [Self] {
        [
            Self(title: "Today", events: [
                TimelineEventItem(
                    time: "16:00",
                    title: "Estimated delivery",
                    detail: "Arriving by 18:00",
                    status: .upcoming
                ),
                TimelineEventItem(
                    time: longTimestamp ? "Earlier today, 12:40" : "12:40",
                    title: "Out for delivery",
                    detail: "Courier: Alex",
                    status: .current
                ),
                TimelineEventItem(
                    time: "09:15",
                    title: "Order placed",
                    detail: "Payment confirmed",
                    status: .done
                )
            ]),
            Self(title: "Yesterday", events: [
                TimelineEventItem(
                    time: "Yesterday, 18:40",
                    title: "Packed",
                    detail: "Left the warehouse",
                    status: .done
                ),
                TimelineEventItem(
                    time: "Yesterday, 16:05",
                    title: "Label created",
                    detail: "Parcel prepared",
                    status: .done
                )
            ])
        ]
    }
}
