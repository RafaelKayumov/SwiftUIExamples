import SwiftUI

/// Custom horizontal guide shared by the timeline's rows and nested day
/// sections. The default value also centres views without an explicit guide
/// (the day chips) on the same spine.
enum DeliveryTimelineAlignment: AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat {
        context[HorizontalAlignment.center]
    }
}

extension HorizontalAlignment {
    /// Vertical spine that every timeline node and day chip shares.
    static let deliveryTimeline = HorizontalAlignment(
        DeliveryTimelineAlignment.self
    )
}
