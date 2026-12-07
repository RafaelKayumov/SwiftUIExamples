import SwiftUI

/// Anti-pattern pricing step — same trap as `BrokenStepInfo`, for a `Decimal`.
struct BrokenStepPricing: View {
    @State private var draft: Decimal

    init(draft: Decimal) {
        _draft = State(initialValue: draft)
    }

    var body: some View {
        StepField("Pricing") {
            TextField("0.00", value: $draft, format: .currency(code: "USD"))
                .keyboardType(.decimalPad)
        }
    }
}
