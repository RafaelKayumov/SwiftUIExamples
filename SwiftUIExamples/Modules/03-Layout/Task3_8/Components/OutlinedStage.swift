import SwiftUI

extension Task3_8 {
    /// Lays `content` out at a fixed `frameWidth` and draws both outlines at
    /// their **exact** bounds:
    ///
    /// - solid red on the enclosing frame (the proposal),
    /// - dashed purple on the width the content reports in layout — drawn on
    ///   top, so both stay visible when the two rings coincide.
    ///
    /// The grid can report or draw wider than the frame; that overflow is
    /// left visible on purpose.
    struct OutlinedStage<Content: View>: View {
        let frameWidth: CGFloat
        let content: Content
        @State private var reportedSize: CGSize = .zero

        init(
            frameWidth: CGFloat,
            @ViewBuilder content: () -> Content
        ) {
            self.frameWidth = frameWidth
            self.content = content()
        }

        var body: some View {
            content
                .onGeometryChange(for: CGSize.self) { proxy in
                    proxy.size
                } action: { size in
                    reportedSize = size
                }
                .frame(width: frameWidth)
                .overlay {
                    ZStack {
                        RoundedRectangle(
                            cornerRadius: 14,
                            style: .continuous
                        )
                        .strokeBorder(
                            Color.red,
                            style: StrokeStyle(lineWidth: 2.5)
                        )
                        .frame(
                            width: frameWidth,
                            height: reportedSize.height > 0
                                ? reportedSize.height
                                : nil
                        )

                        if reportedSize.width > 0 {
                            RoundedRectangle(
                                cornerRadius: 10,
                                style: .continuous
                            )
                            .strokeBorder(
                                Color.purple,
                                style: StrokeStyle(
                                    lineWidth: 2,
                                    dash: [6, 4]
                                )
                            )
                            .frame(
                                width: reportedSize.width,
                                height: reportedSize.height
                            )
                        }
                    }
                }
        }
    }
}
