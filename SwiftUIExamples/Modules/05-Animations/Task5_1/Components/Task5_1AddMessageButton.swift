import SwiftUI

extension Task5_1 {
    struct AddMessageButton: View {
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor, in: Circle())
                    .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add message")
        }
    }
}
