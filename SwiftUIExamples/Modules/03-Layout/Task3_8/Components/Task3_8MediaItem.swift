import SwiftUI

extension Task3_8 {
    /// A mock gallery item: a title, SF Symbol and tint for the placeholder
    /// artwork.
    struct MediaItem: Identifiable {
        let id = UUID()
        let title: String
        let symbol: String
        let tint: Color

        static let mocks: [MediaItem] = [
            MediaItem(title: "Coastline", symbol: "beach.umbrella.fill", tint: .blue),
            MediaItem(title: "Ridgeline", symbol: "mountain.2.fill", tint: .teal),
            MediaItem(title: "Meadow", symbol: "leaf.fill", tint: .green),
            MediaItem(title: "Dunes", symbol: "sun.max.fill", tint: .orange),
            MediaItem(title: "Harbor", symbol: "sailboat.fill", tint: .cyan),
            MediaItem(title: "Forest", symbol: "tree.fill", tint: .indigo),
            MediaItem(title: "Skyline", symbol: "building.2.fill", tint: .purple),
            MediaItem(title: "Nightfall", symbol: "moon.stars.fill", tint: .brown),
            MediaItem(title: "Trail map", symbol: "map.fill", tint: .pink),
            MediaItem(title: "Close-up", symbol: "camera.macro", tint: .mint)
        ]
    }
}
