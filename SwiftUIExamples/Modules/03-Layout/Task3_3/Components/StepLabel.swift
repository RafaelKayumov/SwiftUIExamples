import SwiftUI

/// "Step 3 of 10" as a single-line header label that fits into whatever width
/// it is offered: tighten tracking first, shrink down to a 75% floor before
/// any ellipsis, and truncate in the middle so both the step and the total
/// stay readable.
struct StepLabel: View {
    let current: Int
    let total: Int

    var body: some View {
        Text("Step \(current) of \(total)")
            .font(.headline)
            .lineLimit(1)
            .allowsTightening(true)
            .minimumScaleFactor(0.75)
            .truncationMode(.middle)
    }
}
