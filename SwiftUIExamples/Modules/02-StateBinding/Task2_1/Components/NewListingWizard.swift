import SwiftUI

/// The solution: a single `@State var draft` owns all three steps' data.
///
/// Each step receives a `Binding` into the same `draft`, so navigating between
/// steps never loses input (there is nothing per-step to destroy). "Start over"
/// reassigns `draft`; an *external* restart (see `NewListingHost`) resets the
/// wizard by changing its identity with `.id`.
struct NewListingWizard: View {
    @State private var step = ListingStep.info
    @State private var draft = ListingDraft()
    @State private var isPublishAlertPresented = false

    var body: some View {
        // Debug only: shows WHY this body re-executed.
        //  - navigating steps / "Start over" → property changes (a re-render)
        //  - external restart → an @self/@identity change (a recreation)
        let _ = Self._printChanges()

        VStack(spacing: 16) {
            stepSelector
            currentStep
            controls
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.easeOut(duration: 0.15), value: step)
        .alert("Listing published", isPresented: $isPublishAlertPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(summary)
        }
    }
}

// MARK: - Subviews

private extension NewListingWizard {
    var stepSelector: some View {
        Picker("Step", selection: $step) {
            ForEach(ListingStep.allCases) { step in
                Text(step.title).tag(step)
            }
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder
    var currentStep: some View {
        switch step {
        case .info:
            StepInfo(info: $draft.info)
        case .pricing:
            StepPricing(price: $draft.price)
        case .description:
            StepDescription(description: $draft.description)
        }
    }

    var controls: some View {
        HStack(spacing: 12) {
            Button("Start over", role: .destructive) {
                // Option 1: reset by reassigning the single source of truth.
                // No identity change — the wizard re-renders, it is not recreated.
                draft = ListingDraft()
                step = .info
            }
            .buttonStyle(.bordered)

            Spacer()

            Button(step.isLast ? "Publish" : "Next") {
                if step.isLast {
                    isPublishAlertPresented = true
                } else if let next = step.next {
                    step = next
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }

    var summary: String {
        let price = draft.price.formatted(.currency(code: "USD"))
        let info = draft.info.isEmpty ? "—" : draft.info
        let description = draft.description.isEmpty ? "—" : draft.description
        return "Info: \(info)\nPrice: \(price)\nDescription: \(description)"
    }
}
