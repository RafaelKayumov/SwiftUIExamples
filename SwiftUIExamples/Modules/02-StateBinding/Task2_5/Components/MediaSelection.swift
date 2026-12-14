import Foundation

/// The section filter and the kind stored on each item. `.all` only makes
/// sense as a filter — no `MediaItem` is ever created with it.
enum MediaSelection: String, CaseIterable {
    case all = "All"
    case audio = "Audio"
    case video = "Video"

    /// SF Symbol drawn on the artwork.
    var symbol: String {
        switch self {
        case .all: "square.grid.2x2"
        case .audio: "waveform"
        case .video: "film"
        }
    }

    func matches(_ item: MediaItem) -> Bool {
        self == .all || item.kind == self
    }
}
