import SwiftUI

/// One result card: a generated gradient stand-in for cover art, the kind's
/// symbol, and the item's title and subtitle. It reads nothing but its own
/// `item`, so it re-renders only when *that* item changes.
struct MediaCard: View {
    let item: MediaItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            artwork
            Text(item.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            Text(item.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    private var artwork: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(
                            hue: item.hue,
                            saturation: 0.55,
                            brightness: 0.98
                        ),
                        Color(
                            hue: (item.hue + 0.12)
                                .truncatingRemainder(dividingBy: 1),
                            saturation: 0.85,
                            brightness: 0.55
                        ),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: 104)
            .overlay(alignment: .center) {
                Image(systemName: item.kind.symbol)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .rotationEffect(.degrees(-8))
            }
            .overlay(alignment: .topTrailing) {
                Image(systemName: "play.fill")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(7)
                    .background(.black.opacity(0.22), in: Circle())
                    .padding(8)
            }
            .overlay(alignment: .bottomLeading) {
                Text(item.kind.rawValue.uppercased())
                    .font(.system(size: 9, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(.black.opacity(0.2), in: Capsule())
                    .padding(8)
            }
    }
}
