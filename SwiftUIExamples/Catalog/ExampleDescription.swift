import SwiftUI

/// Structured description of one example, shown in the collapsible header.
///
/// Each field is rendered as a labeled section; `antiPattern` is optional and
/// omitted when `nil`. Bodies support lightweight Markdown (`**bold**`,
/// `*italic*`, `` `inline code` ``) for API names and emphasis.
struct ExampleDescription {
    var what: String
    var principle: String
    var solution: String
    var useCase: String
    var antiPattern: String?

    init(
        what: String,
        principle: String,
        solution: String,
        useCase: String,
        antiPattern: String? = nil
    ) {
        self.what = what
        self.principle = principle
        self.solution = solution
        self.useCase = useCase
        self.antiPattern = antiPattern
    }
}

/// The labeled section list, shared by the collapsed card and the expanded modal.
struct DescriptionSections: View {
    let description: ExampleDescription

    var body: some View {
        VStack(
            alignment: .leading,
            spacing: 18
        ) {
            // The task is the hero — larger so it is immediately readable.
            VStack(
                alignment: .leading,
                spacing: 5
            ) {
                Label(
                    "The task",
                    systemImage: "doc.text"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.tint)

                Text(LocalizedStringKey(description.what))
                    .font(.body)
                    .foregroundStyle(.primary)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )

            section(
                icon: "lightbulb",
                title: "The principle",
                body: description.principle
            )
            section(
                icon: "checkmark.circle",
                title: "The solution",
                body: description.solution
            )
            section(
                icon: "briefcase",
                title: "Use case",
                body: description.useCase
            )
            if let antiPattern = description.antiPattern {
                section(
                    icon: "xmark.circle",
                    title: "The anti-pattern",
                    body: antiPattern
                )
            }
        }
    }

    @ViewBuilder
    private func section(
        icon: String,
        title: String,
        body: String
    ) -> some View {
        if !body.isEmpty {
            VStack(
                alignment: .leading,
                spacing: 5
            ) {
                Label(
                    title,
                    systemImage: icon
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.tint)

                Text(LocalizedStringKey(body))
                    .font(.callout)
                    .foregroundStyle(.primary)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
    }
}
