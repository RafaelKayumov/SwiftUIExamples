import Foundation

/// One milestone in the delivery timeline.
struct TimelineEventItem: Identifiable {
    enum Status {
        case done
        case current
        case upcoming
    }

    let time: String
    let title: String
    let detail: String
    let status: Status

    /// Titles are unique in the demo data, so they double as stable ids.
    var id: String { title }
}
