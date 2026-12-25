import SwiftUI

/// Live scroll state of an `ExampleContainer`'s page scroll, handed to the
/// example content closures of its scroll-aware initializers.
///
/// The concrete state object is internal to the container: examples depend on
/// this protocol only — read `geometry` to derive scroll-dependent state, and
/// call `scrollTo(edge:)` to scroll the page (wrap in `withAnimation` to
/// animate).
protocol ScrollState: AnyObject {
    /// Latest geometry of the container's scroll view; `nil` before layout.
    var geometry: ScrollGeometry? { get }

    /// Scrolls the container's page scroll to `edge`.
    func scrollTo(edge: Edge)
}
