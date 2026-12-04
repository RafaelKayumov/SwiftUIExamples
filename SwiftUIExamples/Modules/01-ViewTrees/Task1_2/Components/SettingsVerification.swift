import SwiftUI

/// The `.background`-on-a-`Group` check from `Task1_2`, rendered as a live sample.
///
/// Why it exists: the check used to be a comment telling the reader to hand-edit
/// `SettingsDemo` in Xcode. The per-line background is boxed into this "lab" card
/// and painted with a faint tint on purpose: the trap must be showable without
/// making the product rows above look broken.
struct SettingsVerification: View {
    private let pill = Color.accentColor.opacity(0.12)

    var body: some View {
        backgroundCheck
    }

    // MARK: - Modifier on a Group

    /// Why: verify step 2. `Group` forwards modifiers to every child, so the same
    /// `.background` paints two shapes on the left and one on the right. The tint
    /// stays faint so the chips read as a deliberate contrast, not as a glitch.
    private var backgroundCheck: some View {
        check(
            title: "Modifier on a Group",
            caption: "`Group` forwards `.background` to each line, so a call site that "
                + "styles the slot paints **two** shapes. Wrapping the lines in a `VStack` "
                + "first leaves **one** shape to style."
        ) {
            HStack(alignment: .top, spacing: 12) {
                column("Group + .background") {
                    SettingsRow(
                        content: {
                            Group {
                                Text("Title")
                                Text("Subtitle")
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(pill, in: pillShape)
                        },
                        trailing: {
                            EmptyView()
                        }
                    )
                }

                column("VStack + .background") {
                    SettingsRow(
                        content: {
                            VStack(alignment: .leading) {
                                Text("Title")
                                Text("Subtitle")
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(pill, in: pillShape)
                        },
                        trailing: {
                            EmptyView()
                        }
                    )
                }
            }
        }
    }

    // MARK: - Shared pieces

    @ViewBuilder
    private func check<Sample: View>(
        title: String,
        caption: String,
        @ViewBuilder sample: () -> Sample
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline.weight(.semibold))

            sample()

            Text(LocalizedStringKey(caption))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )
        }
        .padding(12)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    private func column<Content: View>(
        _ label: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.tertiary)

            content()
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    private var pillShape: RoundedRectangle {
        RoundedRectangle(
            cornerRadius: 6,
            style: .continuous
        )
    }
}
