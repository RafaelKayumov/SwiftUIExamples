import SwiftUI

/// The anti-pattern from the manual's "twist": each step keeps its own `@State`
/// copy of the draft, initialized from a value the parent passes in.
///
/// The parent's draft is **seeded non-empty** on purpose, so "Start over" has a
/// visible effect on the parent (the readout below goes empty). The fields keep
/// their copies: typing writes into the step's `@State`, never into the parent's,
/// and `State(initialValue:)` is read only the first time the node exists.
///
/// The three steps are stacked rather than navigated to isolate the
/// init-injection bug from the related "`if/else` destroys the other step's node
/// on navigation" bug.
struct BrokenNewListingWizard: View {
    @State private var draft = ListingDraft(
        info: "Cozy corner cafe",
        price: Decimal(250),
        description: "Great coffee and pastries."
    )

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            explanationBanner

            BrokenStepInfo(draft: draft.info)
            BrokenStepPricing(draft: draft.price)
            BrokenStepDescription(draft: draft.description)

            Button("Start over", role: .destructive) {
                // The parent clears its own copy — the steps do not follow.
                draft = ListingDraft()
            }
            .buttonStyle(.bordered)

            parentDraftReadout
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Try it: type in any field, then tap \"Start over\". The parent's draft below resets to (empty), but the fields keep their own copies — each step copied the value into its own @State, which ignores later changes.")
                .font(.footnote)
        }
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private var parentDraftReadout: some View {
        LabeledContent {
            Text(parentDraftText)
                .foregroundStyle(draft == ListingDraft() ? Color.orange : Color.secondary)
        } label: {
            Text("Parent draft")
                .foregroundStyle(.secondary)
        }
        .font(.caption)
        .padding(10)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
    }

    private var parentDraftText: String {
        guard draft != ListingDraft() else { return "(empty)" }
        let price = draft.price.formatted(.currency(code: "USD"))
        return "\(draft.info) · \(price) · \(draft.description)"
    }
}
