import SwiftUI

/// Reusable scaffolding that renders a list of fields through a row builder,
/// so the same demo data can drive both the solution and the anti-pattern.
struct ProfileDemo<Row: View>: View {
    @State private var fields: [ProfileField] = [
        ProfileField(
            title: "Name",
            value: "Alice"
        ),
        ProfileField(
            title: "Email",
            value: "alice@example.com"
        ),
        ProfileField(
            title: "Location",
            value: "Moscow"
        ),
    ]

    private let makeRow: (String, Binding<String>) -> Row

    init(@ViewBuilder makeRow: @escaping (String, Binding<String>) -> Row) {
        self.makeRow = makeRow
    }

    var body: some View {
        VStack(spacing: 4) {
            ForEach($fields) { $field in
                makeRow($field.wrappedValue.title, $field.value)
            }
        }
    }
}
