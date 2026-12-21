import SwiftUI

extension Task4_1 {
    typealias DensityKeyPath = KeyPath<EnvironmentValues, FormDensity>

    struct CheckoutForm: View {
        enum Field: Hashable {
            case fullName
            case email
        }

        let densityKeyPath: DensityKeyPath
        @Environment private var density: FormDensity
        @FocusState private var focusedField: Field?
        @State private var fullName = ""
        @State private var email = ""
        @State private var saveAddress = true

        init(densityKeyPath: DensityKeyPath = \.formDensity) {
            self.densityKeyPath = densityKeyPath
            self._density = Environment(densityKeyPath)
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(
                    title: "Contact",
                    densityKeyPath: densityKeyPath
                )
                TextFieldRow(
                    title: "Full name",
                    prompt: "Jane Appleseed",
                    text: $fullName,
                    field: .fullName,
                    focused: $focusedField,
                    densityKeyPath: densityKeyPath
                )
                Divider()
                    .padding(.leading, density.labelWidth + 10)
                TextFieldRow(
                    title: "Email",
                    prompt: "jane@example.com",
                    text: $email,
                    field: .email,
                    focused: $focusedField,
                    densityKeyPath: densityKeyPath
                )
                SectionHeader(
                    title: "Preferences",
                    densityKeyPath: densityKeyPath
                )
                ToggleRow(
                    title: "Save address",
                    isOn: $saveAddress,
                    densityKeyPath: densityKeyPath
                )
            }
            .padding(.horizontal, 16)
            .padding(.bottom, density.verticalPadding)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            }
            .hideKeyboardToolbar(
                $focusedField,
                isActive: focusedField != nil
            )
        }
    }
}
