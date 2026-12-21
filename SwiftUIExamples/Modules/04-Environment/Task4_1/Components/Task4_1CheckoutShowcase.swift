import SwiftUI

extension Task4_1 {
    struct CheckoutShowcase: View {
        @State private var density: FormDensity = .comfortable
        @State private var showsQuickEdit = false

        var body: some View {
            VStack(spacing: 18) {
                SegmentedControl(
                    selection: $density,
                    accessibilityLabel: "Form density",
                    style: .pills
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                labeledForm(
                    "Legacy · EnvironmentKey",
                    systemImage: "key.horizontal",
                    blurb: "Enum: `EnvironmentKey` with `defaultValue` + "
                        + "`EnvironmentValues` subscript."
                ) {
                    CheckoutForm(densityKeyPath: \.formDensityLegacy)
                        .environment(\.formDensityLegacy, density)
                }

                labeledForm(
                    "Modern · @Entry",
                    systemImage: "sparkles",
                    blurb: "`@Entry` macro — key and default in one line "
                        + "(iOS 18+)."
                ) {
                    CheckoutForm()
                        .formDensity(density)
                }

                Button {
                    showsQuickEdit = true
                } label: {
                    Label("Quick edit", systemImage: "square.and.pencil")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
            }
            .animation(.snappy(duration: 0.25), value: density)
            .sheet(isPresented: $showsQuickEdit) {
                QuickEditSheet()
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }

        private func labeledForm<Content: View>(
            _ title: String,
            systemImage: String,
            blurb: String,
            @ViewBuilder form: () -> Content
        ) -> some View {
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Label(title, systemImage: systemImage)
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
                form()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
