import SwiftUI

extension Task5_1 {
    struct AppearancePicker: View {
        @Bindable var state: ChatState

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Label("Button appearance", systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))

                SegmentedControl(
                    selection: $state.appearance,
                    accessibilityLabel: "Button appearance"
                )

                Text(state.appearance.explanation)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
        }
    }
}
