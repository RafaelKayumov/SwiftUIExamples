import SwiftUI

/// The category pill on the card's trailing edge. `.fixedSize(horizontal:)`
/// makes it report its own width, so it never shares the `HStack`'s remainder
/// with the headline — it is served first and takes exactly what it needs.
struct CategoryChip: View {
    let category: String
    var tint: Color = .accentColor

    var body: some View {
        Text(category)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tint.opacity(0.12), in: Capsule())
            .fixedSize(horizontal: true, vertical: false)
    }
}

#Preview {
    HStack {
        CategoryChip(category: "World")
        CategoryChip(category: "Tech")
        CategoryChip(category: "Opinion")
    }
    .padding()
}
