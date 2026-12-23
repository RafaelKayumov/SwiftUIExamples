import SwiftUI

// The three chip styles. All draw with `ContainerRelativeShape()` so they
// follow the `.containerShape(...)` on their chip block — the "Capsule
// container" toggle switches it between `.capsule` and `Rectangle()`.

/// Solid tint capsule; the default (`@Entry` value).
struct FilledChipStyle: ChipStyle {
    func makeBody(_ content: AnyView, isSelected: Bool) -> some View {
        content
            .font(.caption.weight(.semibold))
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                isSelected ? Color.accentColor : Color(.secondarySystemFill),
                in: ContainerRelativeShape()
            )
    }
}

/// Stroke only — tint when selected, secondary otherwise.
struct OutlinedChipStyle: ChipStyle {
    var lineWidth: CGFloat = 1

    func makeBody(_ content: AnyView, isSelected: Bool) -> some View {
        content
            .font(.caption.weight(.semibold))
            .foregroundStyle(
                isSelected ? Color.accentColor : Color.secondary
            )
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background {
                ContainerRelativeShape()
                    .strokeBorder(
                        isSelected
                            ? Color.accentColor
                            : Color.secondary.opacity(0.4),
                        lineWidth: lineWidth
                    )
            }
    }
}

/// Label only; underlined while selected.
struct GhostChipStyle: ChipStyle {
    func makeBody(_ content: AnyView, isSelected: Bool) -> some View {
        content
            .font(.caption.weight(.semibold))
            .foregroundStyle(
                isSelected ? Color.accentColor : Color.secondary
            )
            .underline(isSelected, color: .accentColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
    }
}
