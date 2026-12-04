import SwiftUI

/// The correct approach: a single, always-present `TextField` whose identity
/// never changes. The highlight is driven by focus via ternary modifiers, so
/// the node is never recreated and its runtime state survives.
struct EditableProfileRow: View {
    let title: String
    @Binding var value: String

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

            // One always-present node — identity never changes.
            TextField(
                "—",
                text: $value
            )
            .textFieldStyle(.plain)
            .focused($isFocused)
            .onAppear {
                appearanceCount += 1
                print("Solution: TextField appear")
            }
            .onDisappear { print("Solution: TextField disappear") }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(
                Color.accentColor.opacity(isFocused ? 0.12 : 0),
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
                    Color.accentColor.opacity(isFocused ? 0.55 : 0),
                    lineWidth: 1.5
                )
            )

            instanceBadge
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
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
