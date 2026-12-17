import SwiftUI

/// Unread count badge: an orange capsule that stays round for short counts
/// and widens for multi-digit ones; hidden when `count` is zero.
struct UnreadBadge: View {
    let count: Int

    var body: some View {
        if count > 0 {
            Text(count > 99 ? "99+" : "\(count)")
                .font(.caption2.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .padding(.horizontal, 4)
                .frame(minWidth: 20, minHeight: 20)
                .background(Capsule().fill(Color.orange.gradient))
                .overlay {
                    Capsule()
                        .strokeBorder(
                            Color(.systemBackground),
                            lineWidth: 2
                        )
                }
                .fixedSize()
        }
    }
}

extension View {
    /// Draws a count badge centred on the view's top-trailing corner.
    ///
    /// The badge lives in an `overlay`, so it never enters the primary
    /// view's layout. Moving the badge's own `.top` and `.trailing`
    /// alignment guides to its centre makes `overlay(alignment:
    /// .topTrailing)` land that centre on the primary's corner — half of
    /// the badge sits outside the primary's bounds without an `.offset`.
    ///
    /// The `count > 0` condition lives inside `UnreadBadge`, not in the
    /// overlay closure: a conditional wrapper around the badge would drop
    /// its custom alignment guides.
    func unreadBadge(_ count: Int) -> some View {
        overlay(alignment: .topTrailing) {
            UnreadBadge(count: count)
                .alignmentGuide(.top) { $0.height / 2 }
                .alignmentGuide(.trailing) { $0.width / 2 }
        }
    }
}
