import Foundation

/// Placeholder catalogue: deterministic, no network, no random seed, so every
/// launch and every preview looks the same. `reload()` is the seam a real
/// service call would replace.
enum MockMediaCatalog {
    static func items(matching query: String) -> [MediaItem] {
        let needle = query
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        guard !needle.isEmpty else { return all }
        return all.filter {
            $0.title.lowercased().contains(needle)
                || $0.subtitle.lowercased().contains(needle)
        }
    }

    /// Interleaved so the default "All" section does not read as two blocks.
    private static let all: [MediaItem] = {
        let audio = makeAudio()
        let video = makeVideo()
        return audio.enumerated().flatMap { index, item in
            index < video.count ? [item, video[index]] : [item]
        }
    }()

    private static func makeAudio() -> [MediaItem] {
        audioTitles.enumerated().map { index, title in
            MediaItem(
                title: title,
                subtitle: "Album · \(5 + index % 6) tracks",
                kind: .audio,
                hue: hue(for: index)
            )
        }
    }

    private static func makeVideo() -> [MediaItem] {
        videoTitles.enumerated().map { index, title in
            MediaItem(
                title: title,
                subtitle: "Film · \(48 + index * 7 % 60) min",
                kind: .video,
                hue: hue(for: index + 7)
            )
        }
    }

    /// Golden-ratio-ish steps: adjacent cards never sit on the same hue, and
    /// the sum wraps inside 0…1.
    private static func hue(for index: Int) -> Double {
        (Double(index) * 0.137).truncatingRemainder(dividingBy: 1)
    }

    private static let audioTitles = [
        "Midnight Static",
        "Analog Hearts",
        "Velvet Transit",
        "Coastal Radio",
        "Low Tide",
        "Neon Cathedral",
        "Paper Planes",
        "Sunday Loop",
        "Glass Harbor",
        "Northern Signal",
        "Soft Focus",
        "Warehouse Tapes",
        "Slow Weather",
        "Borrowed Light",
    ]

    private static let videoTitles = [
        "The Long Exposure",
        "Salt & Steel",
        "Monsoon Diaries",
        "Kite Season",
        "Undertow",
        "Second Sunrise",
        "The Cartographer",
        "Train to Nowhere",
        "Blue Hour",
        "A Quiet Room",
        "Paper City",
        "Signal Lost",
        "Dry Season",
        "Afterglow",
    ]
}
