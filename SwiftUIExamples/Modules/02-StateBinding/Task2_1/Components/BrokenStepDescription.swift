import SwiftUI

/// Anti-pattern description step — same trap, for a `String`.
struct BrokenStepDescription: View {
    @State private var draft: String

    init(draft: String) {
        _draft = State(initialValue: draft)
    }

    var body: some View {
        StepField("Description") {
            TextField(
                "Describe your listing",
                text: $draft,
                axis: .vertical
            )
            .lineLimit(3...6)
        }
    }
}
