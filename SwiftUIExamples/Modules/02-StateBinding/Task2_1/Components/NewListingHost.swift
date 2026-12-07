import SwiftUI

/// Hosts the wizard and owns the "run identity" used for the *external* reset.
///
/// Option 2 from the manual: a parent keeps a `wizardRunID` and applies
/// `.id(wizardRunID)` to the wizard. Changing the id recreates the entire
/// wizard subtree, resetting every nested `@State` — without the wizard knowing
/// anything about the reset. This is how a deep link ("start a new listing")
/// clears the flow even mid-way through step 2.
struct NewListingHost: View {
    @State private var wizardRunID = UUID()

    var body: some View {
        VStack(spacing: 16) {
            NewListingWizard()
                .id(wizardRunID)

            Divider()

            // External restart control, simulating a deep link or a parent
            // "start new" action that lives outside the wizard.
            Button {
                wizardRunID = UUID()
            } label: {
                Label(
                    "Start new listing (external)",
                    systemImage: "arrow.counterclockwise"
                )
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
