import SwiftUI

/// A full-width row button: title on the leading edge, chevron on the
/// trailing edge. The title claims all remaining width with its own flexible
/// frame — no `Spacer`, whose minimum length would eat into the title and
/// truncate it early. `showsTitleBounds` marks the title's frame with a
/// dashed measurement guide.
struct ListRowButton: View {
    let title: String
    var showsTitleBounds = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frameGuide(showsTitleBounds ? Color.primary.opacity(0.28) : .clear)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
