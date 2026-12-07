import SwiftUI

/// Pricing step — edits the same `Decimal` in the wizard's `draft`.
struct StepPricing: View {
    @Binding var price: Decimal

    var body: some View {
        StepField("Pricing") {
            TextField("0.00", value: $price, format: .currency(code: "USD"))
                .keyboardType(.decimalPad)
        }
    }
}
