import SwiftUI

extension Task3_8 {
    /// The media gallery grid: two equal/adaptive columns with a 10 pt column
    /// gap (column spacing lives on `GridItem`; `LazyVGrid(spacing:)` sets the
    /// gap between rows) and a 10 pt row gap.
    ///
    /// Each tile carries its own dimensions badge so you can read the column
    /// width the grid handed it.
    struct MediaGallery: View {
        enum Layout {
            /// Two `flexible(minimum: 140)` columns.
            case twoFlexible
            /// As many `minimum: 140` columns as the proposal fits.
            case adaptive
        }

        let items: [MediaItem]
        var layout: Layout = .twoFlexible

        private var columns: [GridItem] {
            switch layout {
            case .twoFlexible:
                [
                    GridItem(.flexible(minimum: 140), spacing: 10),
                    GridItem(.flexible(minimum: 140))
                ]
            case .adaptive:
                [GridItem(.adaptive(minimum: 140), spacing: 10)]
            }
        }

        var body: some View {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(items) { item in
                    MediaItemView(item: item)
                        .frameGuide(
                            .clear,
                            cornerRadius: 8,
                            debugInfo: [.dimensions],
                            capsulePosition: .insideTop
                        )
                }
            }
        }
    }
}
