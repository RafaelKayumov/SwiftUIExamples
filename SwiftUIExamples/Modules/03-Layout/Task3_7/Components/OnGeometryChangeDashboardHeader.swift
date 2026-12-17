import SwiftUI

/// Modern imperative width-adaptive dashboard header using
/// `onGeometryChange`.
///
/// The modifier observes the header's size outside the layout system — no
/// `GeometryReader` view in the hierarchy. `onChange`-style state updates only
/// when a 500 / 320 pt cutoff is crossed, not on every pixel of a resize.
struct OnGeometryChangeDashboardHeader: View {
    let userName: String
    let subtitle: String
    let action: () -> Void

    @State private var mode: DashboardHeaderLayout.Mode = .wide

    var body: some View {
        DashboardHeaderLayout(
            mode: mode,
            userName: userName,
            subtitle: subtitle,
            action: action
        )
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            let newMode = DashboardHeaderLayout.Mode(width: width)
            if newMode != mode {
                mode = newMode
            }
        }
    }
}
