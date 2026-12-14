import SwiftUI

/// Reusable segmented picker for any string-backed `CaseIterable` enum.
///
/// Takes a plain `Binding` rather than `@Binding`: the control never reads the
/// value itself, so it should not become a subscriber of it — the owner of the
/// binding already redraws to hand the new value down.
struct SegmentedControl<Value>: View
where
    Value: RawRepresentable & CaseIterable & Hashable,
    Value.RawValue == String,
    Value.AllCases: RandomAccessCollection
{
    let selection: Binding<Value>

    var body: some View {
        Picker(selection: selection) {
            ForEach(Value.allCases, id: \.self) { value in
                Text(value.rawValue).tag(value)
            }
        } label: {
            EmptyView()
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Section")
    }
}
