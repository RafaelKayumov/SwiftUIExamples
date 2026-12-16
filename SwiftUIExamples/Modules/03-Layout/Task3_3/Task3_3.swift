import SwiftUI

// MARK: - Task 3.3 — Step label that adapts gracefully without wrapping
//
// A multi-step form header shows "Step 3 of 10". It must stay on one line at
// every width: prefer the full label, tighten or shrink slightly before
// truncating, and when truncation becomes unavoidable cut in the middle so
// both ends stay readable. The showcase puts the label in a form-header mock
// and in fixed 280 / 160 / 120 / 40 pt boxes.
//
// The point is how `Text` fits itself into the width it is offered:
// `.lineLimit(1)` stops wrapping and enables shrinking on one line;
// `.allowsTightening(true)` tightens tracking first;
// `.minimumScaleFactor(0.75)` scales the text down to a 75% floor before any
// ellipsis; `.truncationMode(.middle)` applies only below what the 75% scale
// can fit, keeping the start and the end visible. The whole fitting chain
// belongs on the label's own `Text`.
//
// Verify in Xcode:
// 1. The "New listing" header shows "Step 3 of 10" at full natural size above
//    a 3/10 progress bar.
// 2. 280 / 160 / 120 pt tiles show the full label, left-aligned inside the
//    dashed offer, on one line — at `.headline` the label is ~95 pt wide.
// 3. 40 pt tile: the label shrinks to the 0.75 floor, then truncates in the
//    middle — both ends stay readable ("St…10").
// 4. Raise Dynamic Type: every tile still holds one line inside its width and
//    follows the same tighten → shrink → middle-truncate order; nothing wraps
//    or overflows.
// 5. Switch to "Anti-pattern": 40 pt with `.fixedSize()` spills past the
//    offer; 70 pt without `.lineLimit(1)` wraps onto two lines; 76 pt with
//    `.lineLimit(1)` only cuts at the tail ("Step 3…"), hiding the total.

struct Task3_3Demo: View {
    var body: some View {
        ExampleContainer(
            title: "3.3 · Step label",
            description: ExampleDescription(
                what: "A multi-step form header label — "
                    + "`StepLabel(current: Int, total: Int)` rendering "
                    + "**Step N of M** on one line — shown in a \"New "
                    + "listing\" header with a 3/10 progress bar, then offered "
                    + "four fixed widths: 280 / 160 / 120 / 40 pt. It must "
                    + "never wrap or overflow: the full label at wide widths, "
                    + "tightened or shrunk as the box narrows, and a middle "
                    + "ellipsis that keeps both ends readable once the width "
                    + "is too small for the scaled text.",
                principle: "`Text` fits itself into the width the parent "
                    + "proposes: it wraps, truncates or clips, and reports "
                    + "its rendered size (at least one line height). "
                    + "`.lineLimit(1)` rules out wrapping and enables "
                    + "single-line shrinking; `.allowsTightening(true)` "
                    + "tightens letter spacing first; "
                    + "`.minimumScaleFactor(0.75)` scales the text down to a "
                    + "75% floor before truncating; `.truncationMode(.middle)` "
                    + "decides how the remaining text is cut, keeping the "
                    + "start and the end visible.",
                solution: "`StepLabel(current:total:)` renders one `Text` — "
                    + "\"Step N of M\" — with the whole fitting chain on it: "
                    + "`.font(.headline)`, `.lineLimit(1)`, "
                    + "`.allowsTightening(true)`, `.minimumScaleFactor(0.75)` "
                    + "and `.truncationMode(.middle)`. `StepLabelShowcase` "
                    + "pairs a form-header mock with a width lab: each "
                    + "`WidthOffer` tile proposes exactly 280 / 160 / 120 / "
                    + "40 pt and captions what happened — full, full, still "
                    + "full at `.headline`, and 0.75× floor plus middle "
                    + "ellipsis.",
                useCase: "Form step headers, toolbar titles, badges and any "
                    + "single-line label in a narrow or adaptive slot where "
                    + "the full text is preferred, the total at the end must "
                    + "stay visible, and wrapping is unacceptable.",
                antiPattern: "`.fixedSize()` on the label: it ignores the "
                    + "parent's width proposal and overflows the 40 pt offer "
                    + "instead of adapting. Omitting `.lineLimit(1)` so the "
                    + "label wraps onto a second line. Keeping `.lineLimit(1)` "
                    + "without `.minimumScaleFactor` and with the default "
                    + "`.tail` truncation: the label jumps straight from full "
                    + "to \"Step 3…\", hiding the total; `.middle` keeps both "
                    + "ends readable."
            )
        ) {
            StepLabelShowcase()
        } antiPattern: {
            BrokenStepLabels()
        }
    }
}

#Preview {
    NavigationStack {
        Task3_3Demo()
    }
}
