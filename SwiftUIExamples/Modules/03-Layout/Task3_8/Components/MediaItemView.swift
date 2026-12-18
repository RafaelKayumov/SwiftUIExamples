import SwiftUI

extension Task3_8 {
    /// Mock gallery tile: a tinted "photo" with a symbol and caption, 120 pt
    /// tall so it stretches to whatever column width the grid hands it.
    struct MediaItemView: View {
        let item: MediaItem

        var body: some View {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(item.tint.gradient)
                .frame(height: 120)
                .overlay {
                    Image(systemName: item.symbol)
                        .font(.system(size: 36, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .overlay(alignment: .bottomLeading) {
                    Text(item.title)
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.black.opacity(0.25))
                }
                .clipShape(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
        }
    }
}
