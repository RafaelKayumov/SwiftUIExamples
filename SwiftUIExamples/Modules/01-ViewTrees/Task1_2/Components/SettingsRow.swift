import SwiftUI

/// Task 1.2 — the reusable settings row.
///
/// The three slots are fixed by the task; the layout in `body` is yours to
/// write. The row must work with an icon or `EmptyView()` in `leading`,
/// one or more views in `content`, and any single view in `trailing`.

struct SettingsRow<Leading: View, Content: View, Trailing: View>: View {
    @ViewBuilder var leading: Leading
    @ViewBuilder var content: Content
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack() {
            Group(subviews: leading) { subviews in
                if !subviews.isEmpty {
                    subviews
                        .foregroundStyle(.secondary)
                        .frame(width: 24)
                        .padding(.trailing, 8)
                }
            }

            VStack(alignment: .leading) {
                content
            }
            .foregroundStyle(.primary)

            Spacer()

            trailing
        }
        .font(.body)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

extension SettingsRow where Leading == EmptyView {
    init(@ViewBuilder content: () -> Content, @ViewBuilder trailing: () -> Trailing) {
        self.init(leading: { EmptyView() }, content: content, trailing: trailing)
    }
}
