import SwiftUI

extension Task4_1 {
    struct ToggleRow: View {
        let title: String
        @Binding var isOn: Bool
        @Environment private var density: FormDensity

        init(
            title: String,
            isOn: Binding<Bool>,
            densityKeyPath: DensityKeyPath
        ) {
            self.title = title
            self._isOn = isOn
            self._density = Environment(densityKeyPath)
        }

        var body: some View {
            HStack(spacing: 10) {
                Text(title)
                    .font(density.font)
                Spacer(minLength: 8)
                Toggle("", isOn: $isOn)
                    .labelsHidden()
            }
            .padding(.vertical, density.verticalPadding)
        }
    }
}
