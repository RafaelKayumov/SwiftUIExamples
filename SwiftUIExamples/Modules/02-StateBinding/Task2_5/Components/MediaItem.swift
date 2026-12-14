import Foundation

/// One card in the results grid. A value type with no behaviour: the grid
/// passes it down and `MediaCard` reads `title`, `subtitle`, `kind` and `hue`.
struct MediaItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let kind: MediaSelection
    /// 0…1, drives the artwork gradient. Cheap stand-in for real cover art.
    let hue: Double
}
