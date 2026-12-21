import SwiftUI

/// Reusable picker for any string-backed `CaseIterable` enum.
///
/// Takes a plain `Binding` rather than `@Binding`: the owner of the binding
/// already redraws to hand the new value down. Two styles are available: the
/// system segmented control and a row of capsule pills.
struct SegmentedControl<Value>: View
where
    Value: RawRepresentable & CaseIterable & Hashable,
    Value.RawValue == String,
    Value.AllCases: RandomAccessCollection
{
    enum Style {
        case segmented
        case pills
    }

    let selection: Binding<Value>
    let accessibilityLabel: String
    let style: Style

    init(
        selection: Binding<Value>,
        accessibilityLabel: String = "Section",
        style: Style = .segmented
    ) {
        self.selection = selection
        self.accessibilityLabel = accessibilityLabel
        self.style = style
    }

    var body: some View {
        switch style {
        case .segmented:
            Picker(selection: selection) {
                ForEach(Value.allCases, id: \.self) { value in
                    Text(value.rawValue).tag(value)
                }
            } label: {
                EmptyView()
            }
            .pickerStyle(.segmented)
            .accessibilityLabel(accessibilityLabel)

        case .pills:
            HStack(spacing: 6) {
                ForEach(Value.allCases, id: \.self) { value in
                    let isSelected = value == selection.wrappedValue
                    Button {
                        selection.wrappedValue = value
                    } label: {
                        Text(value.rawValue)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(
                                isSelected ? Color.white : Color.primary
                            )
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                isSelected
                                    ? Color.accentColor
                                    : Color(.secondarySystemBackground),
                                in: Capsule()
                            )
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .animation(
                        .snappy(duration: 0.2),
                        value: selection.wrappedValue
                    )
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(accessibilityLabel)
        }
    }
}
