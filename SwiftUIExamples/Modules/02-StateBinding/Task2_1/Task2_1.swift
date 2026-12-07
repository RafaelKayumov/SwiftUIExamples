import SwiftUI

// MARK: - Task 2.1 — Wizard whose steps keep their drafts
//
// A "New Listing" wizard with three steps (Info, Pricing, Description). The
// wizard holds a single `draft` (option 1) so navigating steps never loses
// input, and "Start over" reassigns it. A host view (option 2) resets the
// wizard from the outside by changing its identity with `.id`.
//
// Verify in Xcode:
// 1. Type in a step, move on, come back — the draft is still there.
// 2. "Start over" clears all three steps (a re-render: `draft`/`step` changed,
//    not a recreation).
// 3. "Start new listing (external)" clears everything even mid-step — the
//    wizard is recreated (identity changed).
// 4. Watch `_printChanges()`: navigation and "Start over" log property
//    changes only; the external restart logs a structural/identity change.
// 5. Switch to "Anti-pattern": type, then "Start over" — the parent draft
//    clears, but the fields keep their own `@State` copies.

struct Task2_1Demo: View {
    var body: some View {
        ExampleContainer(
            title: "2.1 · Wizard keeping drafts",
            description: ExampleDescription(
                what: "A **New Listing** wizard with three steps — **Info**, "
                    + "**Pricing**, **Description** — each with its own inputs. "
                    + "You can step forward and back; going back must keep "
                    + "everything typed on that step. **Start over** (and an "
                    + "external restart) must clear all three steps at once.",
                principle: "`@State` is tied to the **node's identity** in the "
                    + "render tree, not to the view struct. The "
                    + "`State(initialValue:)` you pass is used **only the first "
                    + "time** the node is created and is ignored on later "
                    + "re-renders. So `if step == 1 { StepInfo() } else { "
                    + "StepPricing() }` **destroys** the other step's node — "
                    + "and its draft — every time the step changes.",
                solution: "This demo combines two of the three escape hatches. "
                    + "**Inside** the wizard, one `@State var draft` is the "
                    + "single source of truth, passed to each step as a "
                    + "`Binding`; \"Start over\" just reassigns it. **Outside**, "
                    + "a host view keeps a `wizardRunID` and applies "
                    + "`.id(wizardRunID)` to the wizard — changing it recreates "
                    + "the subtree and resets every nested `@State`, which is "
                    + "how a deep link clears the flow mid-way. The third "
                    + "option, `.onChange(of:)` to sync a reset token, is left "
                    + "as an exercise.",
                useCase: "Multi-step forms — checkout, onboarding, \"new "
                    + "listing\" — where drafts must survive navigation but "
                    + "reset on a deliberate restart.",
                antiPattern: "Each step owning its own `@State`, initialized "
                    + "from a value the parent passes in (`init(draft:) { "
                    + "_draft = State(initialValue: draft) }`). The initial "
                    + "value is read only once, so changing the parent's draft "
                    + "re-runs `init` but never resets the step: \"Start over\" "
                    + "clears the parent, and the fields keep their old text."
            )
        ) {
            NewListingHost()
        } antiPattern: {
            BrokenNewListingWizard()
        }
    }
}

#Preview {
    NavigationStack {
        Task2_1Demo()
    }
}
