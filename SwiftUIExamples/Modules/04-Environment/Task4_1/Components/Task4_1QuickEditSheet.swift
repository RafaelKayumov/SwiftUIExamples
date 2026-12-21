import SwiftUI

extension Task4_1 {
    struct QuickEditSheet: View {
        @Environment(\.dismiss) private var dismiss

        var body: some View {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(
                            "compact · .formDensity(.compact)",
                            systemImage: "slider.horizontal.3"
                        )
                        .font(
                            .system(.caption, design: .monospaced)
                                .weight(.semibold)
                        )
                        .foregroundStyle(.secondary)

                        CheckoutForm()
                            .formDensity(.compact)
                    }
                    .padding(20)
                }
                .scrollDismissesKeyboard(.immediately)
                .background(Color(.systemBackground))
                .navigationTitle("Quick edit")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
