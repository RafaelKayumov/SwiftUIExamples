import SwiftUI

/// Timeline status node: small filled dot for done, larger ring with a soft
/// halo for the current step, hollow dot for upcoming. Opaque card-coloured
/// backings knock the spine out beneath the nodes so it never shows through
/// a ring or hollow dot. The surrounding 24×24 cell keeps every centre on the
/// same spine despite different sizes.
struct TimelineStatusDot: View {
    let status: TimelineEventItem.Status

    private var backing: Color { Color(.secondarySystemBackground) }

    var body: some View {
        switch status {
        case .done:
            Circle()
                .fill(Color.green)
                .frame(width: 8, height: 8)
        case .current:
            ZStack {
                Circle()
                    .fill(backing)
                    .frame(width: 22, height: 22)
                Circle()
                    .fill(Color.accentColor.opacity(0.14))
                    .frame(width: 22, height: 22)
                Circle()
                    .strokeBorder(Color.accentColor, lineWidth: 2.5)
                    .frame(width: 16, height: 16)
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 6, height: 6)
            }
        case .upcoming:
            ZStack {
                Circle()
                    .fill(backing)
                Circle()
                    .strokeBorder(Color.secondary.opacity(0.6), lineWidth: 1.5)
            }
            .frame(width: 8, height: 8)
        }
    }
}
