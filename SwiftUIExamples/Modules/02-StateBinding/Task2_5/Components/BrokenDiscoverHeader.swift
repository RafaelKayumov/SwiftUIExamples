import SwiftUI

/// Anti-pattern 2: the header receives the model "just in case it needs
/// something later" and reads `isLoading` for a badge — so it redraws every
/// time the loading flag flips.
struct BrokenDiscoverHeader: View {
    let model: DiscoverViewModel

    var body: some View {
        let _ = Self._printChanges()

        HStack(alignment: .firstTextBaseline) {
            Text("Discover")
                .font(.largeTitle.bold())

            Spacer()

            if model.isLoading {
                Text("Updating…")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .changePulse("Header")
    }
}
