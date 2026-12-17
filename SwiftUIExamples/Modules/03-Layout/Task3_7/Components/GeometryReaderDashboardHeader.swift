import SwiftUI

/// Imperative width-adaptive dashboard header using `GeometryReader` +
/// `onChange`.
///
/// `GeometryReader` sits in `.background` so it measures the header's width
/// without becoming a greedy layout container (wrapped around the content, it
/// would accept the proposed height). `onChange(of:initial: true)` reads the
/// width on first layout and again whenever the frame resizes, mapping it to
/// a mode with fixed 500 / 320 pt cutoffs.
struct GeometryReaderDashboardHeader: View {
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
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onChange(of: proxy.size.width, initial: true) { _, width in
                        mode = .init(width: width)
                    }
            }
        }
    }
}
