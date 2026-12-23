import SwiftUI

/// Demo host for the chip style library.
///
/// The pills drive one section-level `.chipStyle(...)` writer: the media
/// card (format + genre chips) and the `Pro` chip in the "Mixed" row follow
/// it; per-chip writers keep `Verified` outlined and `Preview` ghost; and the
/// "Default" row has no writer above, so it renders the `@Entry` default
/// (filled). Tapping a chip toggles selection: filled tints the background,
/// outlined the stroke, ghost underlines the label. "Capsule container"
/// switches `.containerShape` between capsule and rectangle on every chip
/// below — the styles draw with `ContainerRelativeShape()`.
struct ChipStyleShowcase: View {
    /// The section-level style applied below the pills.
    enum SectionStyle: String, CaseIterable {
        case filled = "Filled"
        case outlined = "Outlined"
        case ghost = "Ghost"

        var style: any ChipStyle {
            switch self {
            case .filled: .filled
            case .outlined: .outlined
            case .ghost: .ghost
            }
        }
    }

    @State private var sectionStyle: SectionStyle = .outlined
    @State private var usesCapsuleContainer = true
    @State private var selected: Set<String> = []

    private let formats = ["4K", "HDR", "Dolby"]
    private let genres = ["Action", "Comedy", "Drama"]
    private let defaults = ["New", "Live", "Top 10"]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            controls
            mediaCardBlock
            mixedSection
            defaultSection
        }
    }

    // MARK: - Controls (drive everything below)

    private var controls: some View {
        VStack(alignment: .leading, spacing: 10) {
            SegmentedControl(
                selection: $sectionStyle,
                accessibilityLabel: "Section chip style",
                style: .pills
            )

            HStack(spacing: 8) {
                Button {
                    withAnimation(.snappy(duration: 0.3)) {
                        usesCapsuleContainer.toggle()
                    }
                } label: {
                    Label(
                        "Capsule container",
                        systemImage: usesCapsuleContainer
                            ? "capsule.fill"
                            : "rectangle"
                    )
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(
                        usesCapsuleContainer ? Color.white : Color.primary
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        usesCapsuleContainer
                            ? Color.accentColor
                            : Color(.secondarySystemBackground),
                        in: Capsule()
                    )
                }
                .buttonStyle(.plain)

                Text("Pills restyle the card and Mixed; the shape applies "
                    + "to every chip.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)
            }
        }
    }

    // MARK: - Real-life example (follows the section style)

    private var mediaCardBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            mediaCard

            Text(
                LocalizedStringKey(
                    "Tap a chip to select it — **filled** tints the "
                        + "background, **outlined** the stroke, **ghost** "
                        + "underlines the label."
                )
            )
            .font(.caption2)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var mediaCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                poster

                VStack(alignment: .leading, spacing: 2) {
                    Text("Dune: Part Two")
                        .font(.headline)
                    Text("2024 · Sci-Fi · 2h 46m")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }

            chipRow("Format", items: formats)
            chipRow("Genre", items: genres)
        }
        .padding(14)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
        .chipStyle(sectionStyle.style)
    }

    private func chipRow(_ title: String, items: [String]) -> some View {
        HStack(spacing: 10) {
            Text(title.uppercased())
                .font(
                    .system(.caption2, design: .monospaced)
                        .weight(.semibold)
                )
                .foregroundStyle(.secondary)
                .frame(width: 52, alignment: .leading)

            chipShape(HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    chipButton(item)
                }
            })

            Spacer(minLength: 0)
        }
    }

    private var poster: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [.orange, .pink, .indigo],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 56, height: 56)
            .overlay {
                Image(systemName: "film.fill")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.9))
            }
    }

    // MARK: - Per-chip writers override the section style

    private var mixedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            blockTitle(
                "Mixed",
                blurb: "Per-chip writers beat the section style: `Pro` "
                    + "follows the pills, `Verified` and `Preview` keep "
                    + "their own."
            )

            HStack(alignment: .top, spacing: 14) {
                labeledChip("Verified", caption: ".outlined")
                    .chipStyle(.outlined)

                labeledChip("Pro", caption: "inherits")

                labeledChip("Preview", caption: ".ghost")
                    .chipStyle(.ghost)
            }
            .chipStyle(sectionStyle.style)
        }
    }

    private func labeledChip(
        _ title: String,
        caption: String
    ) -> some View {
        VStack(spacing: 5) {
            chipShape(chipButton(title))

            Text(caption)
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - No writer in scope → the @Entry default (filled)

    private var defaultSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            blockTitle(
                "Default",
                blurb: "No `.chipStyle` above — the `@Entry` default renders "
                    + "filled."
            )

            chipShape(HStack(spacing: 8) {
                ForEach(defaults, id: \.self) { item in
                    Text(item).chip()
                }
            })
        }
    }

    // MARK: - Pieces

    private func blockTitle(_ title: String, blurb: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(
                    .system(.caption, design: .monospaced)
                        .weight(.semibold)
                )
                .foregroundStyle(.secondary)
            Text(LocalizedStringKey(blurb))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func chipShape<Content: View>(_ content: Content) -> some View {
        if usesCapsuleContainer {
            content.containerShape(.capsule)
        } else {
            content.containerShape(Rectangle())
        }
    }

    private func chipButton(_ title: String) -> some View {
        let isSelected = selected.contains(title)
        return Button {
            toggle(title)
        } label: {
            Text(title).chip(isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func toggle(_ title: String) {
        withAnimation(.snappy(duration: 0.2)) {
            if selected.contains(title) {
                selected.remove(title)
            } else {
                selected.insert(title)
            }
        }
    }
}

#Preview {
    ScrollView {
        ChipStyleShowcase()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
