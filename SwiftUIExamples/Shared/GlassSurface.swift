import SwiftUI

/// Glass backing for controls that float over a scene.
///
/// Uses Liquid Glass on iOS 26 and a thin material on 18–25, so the demo builds
/// and reads well on both. `bottomCornersSquare` turns it into a bar that sits
/// flush against the top edge, like a translucent nav bar.
struct GlassSurface: ViewModifier {
    var cornerRadius: CGFloat = 14
    var bottomCornersSquare = false

    func body(content: Content) -> some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: cornerRadius,
            bottomLeadingRadius: bottomCornersSquare ? 0 : cornerRadius,
            bottomTrailingRadius: bottomCornersSquare ? 0 : cornerRadius,
            topTrailingRadius: cornerRadius,
            style: .continuous
        )

        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
        }
    }
}
