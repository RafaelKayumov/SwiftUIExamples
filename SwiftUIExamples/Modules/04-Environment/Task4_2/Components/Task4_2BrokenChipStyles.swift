import SwiftUI

/// Anti-pattern branch for the chip style library — two ways the style
/// pipeline breaks.
///
/// 1. **Reading the style outside a View boundary.** `BrokenChipModifier`
///    evaluates `Environment(\.chipStyle).wrappedValue` in `init`: before
///    SwiftUI installs the environment, so it always returns the default
///    filled style and logs the runtime warning. `.chipStyle(.ghost)` on the
///    row is ignored.
/// 2. **Reading the style upstream** (book's Twist 4). A readout above the
///    `.chipStyle(.ghost)` writer reads `@Environment(\.chipStyle)` itself
///    and reports the default **Filled** — environment writes go down only,
///    so only views inside the writer's subtree see `Ghost`.
struct BrokenChipStyles: View {
    private let labels = ["Action", "Comedy", "Drama"]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner
            readInInit
            upstreamRead
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 4) {
                Text("Two ways the chip style pipeline breaks:")
                    .font(.footnote.weight(.semibold))

                Text(
                    LocalizedStringKey(
                        "The modifier reads `\\.chipStyle` in `init` — the "
                            + "writer is ignored and the default filled style "
                            + "renders (1). A readout above the writer sees "
                            + "**Filled (default)** while the chips below are "
                            + "ghost — environment writes go down only (2)."
                    )
                )
                .font(.footnote)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    // MARK: - 1. Read in init

    private var readInInit: some View {
        variant(
            "1 · Read in init — .chipStyle(.ghost) above is ignored",
            note: "`BrokenChipModifier` reads `Environment(\\.chipStyle)` in "
                + "`init`, before the environment is installed: it always "
                + "gets the default **filled** and logs “Accessing "
                + "Environment's value outside of being installed on a "
                + "View”."
        ) {
            HStack(spacing: 8) {
                ForEach(labels, id: \.self) { label in
                    Text(label).modifier(BrokenChipModifier())
                }
            }
            .chipStyle(.ghost)          // ← the writer is ignored
            .containerShape(.capsule)
        }
    }

    // MARK: - 2. Read upstream

    private var upstreamRead: some View {
        variant(
            "2 · Read upstream — a parent cannot see a child's writer",
            note: "The parent readout sits above the `.chipStyle(.ghost)` "
                + "writer and reads `@Environment(\\.chipStyle)` itself: it "
                + "reports **Filled (default)**. Inside the writer's subtree "
                + "the same readout reports **Ghost**, matching the chips. "
                + "Environment writes go down only — show the style from "
                + "inside the subtree or pass the chosen value explicitly."
        ) {
            VStack(alignment: .leading, spacing: 10) {
                readout("Parent readout")

                VStack(alignment: .leading, spacing: 8) {
                    readout("Inside writer")

                    HStack(spacing: 8) {
                        Text("Action").chip(isSelected: true)
                        Text("Comedy").chip()
                        Text("Drama").chip()
                    }
                }
                .chipStyle(.ghost)
                .containerShape(.capsule)
            }
        }
    }

    // MARK: - Pieces

    private func readout(_ title: String) -> some View {
        HStack(spacing: 6) {
            Text("\(title):")
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(.secondary)
            AmbientStyleReadout()
        }
    }

    private func variant<Content: View>(
        _ title: String,
        note: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Label(title, systemImage: "exclamationmark.triangle")
                    .font(
                        .system(.caption, design: .monospaced)
                            .weight(.semibold)
                    )
                    .foregroundStyle(.orange)

                Text(LocalizedStringKey(note))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Broken pieces

    /// Wrong: reads the environment in `init` (not a View boundary), so it
    /// always sees the default `FilledChipStyle()`.
    private struct BrokenChipModifier: ViewModifier {
        private let style: any ChipStyle

        init() {
            style = Environment(\.chipStyle).wrappedValue
        }

        func body(content: Content) -> some View {
            AnyView(style.makeBody(AnyView(content), isSelected: false))
        }
    }

    /// Reports the ambient `\.chipStyle` from wherever it is placed.
    private struct AmbientStyleReadout: View {
        @Environment(\.chipStyle) private var style

        var body: some View {
            Text(name)
                .font(
                    .system(.caption2, design: .monospaced)
                        .weight(.semibold)
                )
                .foregroundStyle(
                    style is GhostChipStyle ? Color.accentColor : Color.secondary
                )
        }

        private var name: String {
            if style is GhostChipStyle { return "Ghost" }
            if style is OutlinedChipStyle { return "Outlined" }
            return "Filled (default)"
        }
    }
}

#Preview {
    ScrollView {
        BrokenChipStyles()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
