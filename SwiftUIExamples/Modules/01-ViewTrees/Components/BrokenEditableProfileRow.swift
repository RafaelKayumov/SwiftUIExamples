import SwiftUI

/// The anti-pattern: `if isEditing { TextField } else { Text }` swaps the field
/// out of the tree on every toggle, so it is recreated and loses its runtime
/// state (caret, undo history, focus).
struct BrokenEditableProfileRow: View {
    let title: String
    @Binding var value: String

    @State private var isEditing = false
    @FocusState private var isFocused: Bool
    @State private var appearanceCount = 0

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .foregroundStyle(.secondary)
                .frame(
                    width: 88,
                    alignment: .leading
                )

            // Two different branches → two different identities. The TextField
            // is recreated on every edit/finish cycle: caret resets, undo lost.
            if isEditing {
                TextField(
                    "—",
                    text: $value
                )
                .textFieldStyle(.plain)
                .focused($isFocused)
                .onAppear {
                    appearanceCount += 1
                    print("Anti-pattern: TextField appear")
                }
                .onDisappear { print("Anti-pattern: TextField disappear") }
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(
                    Color.accentColor.opacity(0.12),
                    in: RoundedRectangle(
                        cornerRadius: 10,
                        style: .continuous
                    )
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: 10,
                        style: .continuous
                    )
                    .strokeBorder(
                        Color.accentColor.opacity(0.55),
                        lineWidth: 1.5
                    )
                )
            } else {
                Text(value.isEmpty ? "—" : value)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .contentShape(Rectangle())
            }

            instanceBadge
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            isEditing = true
            DispatchQueue.main.async {
                isFocused = true
            }
        }
        .onChange(of: isFocused) { _, focused in
            if !focused { isEditing = false }
        }
    }

    private var instanceBadge: some View {
        Text("×\(appearanceCount)")
            .font(.caption2.monospacedDigit().weight(.semibold))
            .foregroundStyle(appearanceCount > 1 ? Color.orange : Color.secondary)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(
                (appearanceCount > 1 ? Color.orange : Color.secondary).opacity(0.12),
                in: Capsule()
            )
    }
}
