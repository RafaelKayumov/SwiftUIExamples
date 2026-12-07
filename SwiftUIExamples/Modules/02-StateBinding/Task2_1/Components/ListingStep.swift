import Foundation

/// The wizard's three steps. `CaseIterable` + `Identifiable` drive the
/// segmented picker and the Next-button progression.
enum ListingStep: String, CaseIterable, Identifiable {
    case info
    case pricing
    case description

    var id: String { rawValue }

    /// The next step, or `nil` on the last one.
    var next: ListingStep? {
        let all = Self.allCases
        guard let index = all.firstIndex(of: self) else { return nil }
        let nextIndex = all.index(after: index)
        return nextIndex < all.endIndex ? all[nextIndex] : nil
    }

    var isLast: Bool { next == nil }

    var title: String {
        switch self {
        case .info: "Info"
        case .pricing: "Pricing"
        case .description: "Description"
        }
    }
}
