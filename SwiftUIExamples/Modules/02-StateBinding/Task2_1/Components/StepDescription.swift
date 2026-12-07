import SwiftUI

/// Description step — a multi-line field bound into the wizard's `draft`.
struct StepDescription: View {
    @Binding var description: String

    var body: some View {
        StepField("Description") {
            TextField(
                "Describe your listing",
                text: $description,
                axis: .vertical
            )
            .lineLimit(3...6)
        }
    }
}
