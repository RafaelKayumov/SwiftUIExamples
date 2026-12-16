import SwiftUI

/// A fixed-width offer for the step-label lab: the content is proposed exactly
/// `width` points and the caption says what the label did with it. The tile is
/// not clipped, so an overflowing anti-pattern stays visible.
struct WidthOffer<Content: View>: View {
    let width: CGFloat
    let note: String
    let content: Content

    init(
        width: CGFloat,
        note: String,
        @ViewBuilder content: () -> Content
    ) {
        self.width = width
        self.note = note
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("\(Int(width)) pt")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                Text(note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            content
                .frame(width: width, alignment: .leading)
                .padding(.vertical, 9)
                .padding(.horizontal, 10)
                .background {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.primary.opacity(0.04))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(
                            Color.primary.opacity(0.16),
                            style: StrokeStyle(lineWidth: 1, dash: [4, 3])
                        )
                }
        }
    }
}
