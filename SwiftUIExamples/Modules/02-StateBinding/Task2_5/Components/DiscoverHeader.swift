import SwiftUI

/// Title row and the loading toggle. It receives a closure, not the model, so
/// it cannot read the catalogue or `isLoading` by accident.
struct DiscoverHeader: View {
    let onSimulateLoading: () -> Void

    var body: some View {
        let _ = Self._printChanges()

        HStack(alignment: .firstTextBaseline) {
            Text("Discover")
                .font(.largeTitle.bold())

            Spacer()

            Button(action: onSimulateLoading) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)
            .accessibilityLabel("Toggle loading")
        }
        .changePulse("Header")
    }
}
