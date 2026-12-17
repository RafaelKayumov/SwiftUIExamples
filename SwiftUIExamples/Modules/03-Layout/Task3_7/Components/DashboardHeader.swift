import SwiftUI

/// Declarative width-adaptive dashboard header.
///
/// `ViewThatFits(in: .horizontal)` evaluates its three candidates in
/// preference order — wide, medium, narrow — and lays out the first one whose
/// **ideal width** fits the proposal. No width is measured and no state is
/// stored: the switch happens where a layout's natural content width crosses
/// the offered width.
struct DashboardHeader: View {
    let userName: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            layout(.wide)
            layout(.medium)
            layout(.narrow)
        }
    }
}

private extension DashboardHeader {
    func layout(_ mode: DashboardHeaderLayout.Mode) -> some View {
        DashboardHeaderLayout(
            mode: mode,
            userName: userName,
            subtitle: subtitle,
            action: action
        )
    }
}
