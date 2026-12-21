import SwiftUI

extension Task4_1 {
    /// Anti-pattern: rows read density in `init`, before SwiftUI installs the
    /// environment on the view. The read returns the default `.comfortable`
    /// and logs a runtime warning; `.formDensity(.compact)` above changes
    /// nothing for these rows.
    struct BrokenDensityForm: View {
        private enum Field: Hashable {
            case fullName
            case email
        }

        @FocusState private var focusedField: Field?

        var body: some View {
            VStack(alignment: .leading, spacing: 14) {
                title

                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 3) {
                        Label(
                            "Broken · read in init",
                            systemImage: "exclamationmark.triangle"
                        )
                        .font(
                            .system(.caption, design: .monospaced)
                                .weight(.semibold)
                        )
                        .foregroundStyle(.orange)

                        Text(
                            LocalizedStringKey(
                                "`.formDensity(.compact)` is applied above — "
                                    + "the rows still stay comfortable."
                            )
                        )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(alignment: .leading, spacing: 0) {
                        InitReadRow(
                            title: "Full name",
                            prompt: "Jane Appleseed",
                            field: .fullName,
                            focused: $focusedField
                        )
                        Divider()
                        InitReadRow(
                            title: "Email",
                            prompt: "jane@example.com",
                            field: .email,
                            focused: $focusedField
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                    .background(
                        Color(.secondarySystemBackground),
                        in: RoundedRectangle(
                            cornerRadius: 18,
                            style: .continuous
                        )
                    )
                    .overlay {
                        RoundedRectangle(
                            cornerRadius: 18,
                            style: .continuous
                        )
                        .strokeBorder(
                            Color.primary.opacity(0.06),
                            lineWidth: 1
                        )
                    }
                    .hideKeyboardToolbar(
                        $focusedField,
                        isActive: focusedField != nil
                    )
                }
                .formDensity(.compact)
            }
        }

        private var title: some View {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Reading the environment in `init`:")
                        .font(.footnote.weight(.semibold))

                    Text(
                        LocalizedStringKey(
                            "`Environment(\\.formDensity).wrappedValue` "
                                + "inside a row's `init` runs before the "
                                + "environment is installed: it always returns "
                                + "`.comfortable` and logs a runtime warning. "
                                + "Move the read to `body` and the same "
                                + "compact modifier works."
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

        private struct InitReadRow: View {
            let title: String
            let prompt: String
            let field: Field
            var focused: FocusState<Field?>.Binding
            private let density: FormDensity
            @State private var text = ""

            init(
                title: String,
                prompt: String,
                field: Field,
                focused: FocusState<Field?>.Binding
            ) {
                self.title = title
                self.prompt = prompt
                self.field = field
                self.focused = focused
                // Wrong: this runs before the environment is installed on
                // the view, so it always reads the default `.comfortable`.
                self.density = Environment(\.formDensity).wrappedValue
            }

            var body: some View {
                HStack(spacing: 10) {
                    Text(title)
                        .font(density.font)
                        .foregroundStyle(.secondary)
                        .frame(
                            width: density.labelWidth,
                            alignment: .leading
                        )

                    TextField(prompt, text: $text)
                        .font(density.font)
                        .focused(focused, equals: field)
                }
                .padding(.vertical, density.verticalPadding)
            }
        }
    }
}
