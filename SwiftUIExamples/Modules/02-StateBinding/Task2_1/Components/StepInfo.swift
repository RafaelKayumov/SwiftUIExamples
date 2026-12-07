import SwiftUI

/// Info step — a `Binding` straight into the wizard's single `draft`.
struct StepInfo: View {
    @Binding var info: String

    var body: some View {
        StepField("Info") {
            TextField("What are you listing?", text: $info)
        }
    }
}
