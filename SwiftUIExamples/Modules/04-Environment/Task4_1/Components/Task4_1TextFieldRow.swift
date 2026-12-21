import SwiftUI

extension Task4_1 {
    struct TextFieldRow: View {
        let title: String
        let prompt: String
        @Binding var text: String
        let field: CheckoutForm.Field
        var focused: FocusState<CheckoutForm.Field?>.Binding
        @Environment private var density: FormDensity

        init(
            title: String,
            prompt: String,
            text: Binding<String>,
            field: CheckoutForm.Field,
            focused: FocusState<CheckoutForm.Field?>.Binding,
            densityKeyPath: DensityKeyPath
        ) {
            self.title = title
            self.prompt = prompt
            self._text = text
            self.field = field
            self.focused = focused
            self._density = Environment(densityKeyPath)
        }

        var body: some View {
            HStack(spacing: 10) {
                Text(title)
                    .font(density.font)
                    .foregroundStyle(.secondary)
                    .frame(width: density.labelWidth, alignment: .leading)

                TextField(prompt, text: $text)
                    .font(density.font)
                    .focused(focused, equals: field)
            }
            .padding(.vertical, density.verticalPadding)
        }
    }
}
