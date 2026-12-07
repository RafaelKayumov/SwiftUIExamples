import SwiftUI

/// The anti-pattern: the step owns its draft in its own `@State`, initialized
/// from a value the parent passes in.
struct BrokenStepInfo: View {
    @State private var draft: String

    // The trap is here: `State(initialValue:)` is read only the first time the
    // node is created. Every later re-render re-runs this init, but SwiftUI
    // keeps the already-created storage, so the new value is silently ignored.
    init(draft: String) {
        _draft = State(initialValue: draft)
    }

    var body: some View {
        StepField("Info") {
            TextField("What are you listing?", text: $draft)
        }
    }
}
