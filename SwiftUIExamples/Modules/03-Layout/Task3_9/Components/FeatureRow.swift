import SwiftUI

/// A "What's new" feature row. The symbol's baseline is overridden to its
/// own vertical centre, so its centre sits on the title's first baseline
/// instead of the default typographic baseline anchor.
struct FeatureRow: View {
    let symbol: String
    let tint: Color
    let title: String
    let description: String
    let showsGuides: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)
                .alignmentGuide(.firstTextBaseline) {
                    $0[VerticalAlignment.center]
                }
                .frameGuide(
                    showsGuides ? Color.accentColor.opacity(0.6) : .clear,
                    cornerRadius: 5,
                    dash: [3, 2]
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .frameGuide(
                        showsGuides ? Color.accentColor.opacity(0.45) : .clear,
                        cornerRadius: 4,
                        dash: [3, 2]
                    )
                Text(description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
