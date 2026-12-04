import SwiftUI

// MARK: - Task 1.1 — Inline profile row editing without cursor jumps
//
// Tap a row to edit it; tap another row or tap outside to finish. The point is
// identity: `if isEditing { field } else { text }` recreates the field every
// time the branch flips, so the caret jumps back to the start and the undo
// history is lost. Keeping one TextField alive and only toggling modifiers
// preserves identity.
//
// Verify: the trailing badge counts how many times the TextField was created.
// In "Solution" it stays ×1; in "Anti-pattern" it increments on every edit —
// the field is destroyed and rebuilt each time (badge turns orange).

struct Task1_1Demo: View {
    var body: some View {
        ExampleContainer(
            title: "1.1 · Editable profile row",
            description: ExampleDescription(
                what: "A profile screen where each row is a **label plus a value**. "
                    + "Tapping a row switches it into edit mode; tapping another row "
                    + "or outside finishes editing.",
                principle: "**View identity.** SwiftUI keeps state per node in the render "
                    + "tree. `if/else` creates two different branches, so switching between "
                    + "them recreates the view and drops its state.",
                solution: "Keep a single `TextField` alive and drive the highlight with "
                    + "ternary modifiers (`.background`, `.overlay`) keyed to focus, so the "
                    + "node never changes identity.",
                useCase: "Any inline-editable form — profile fields, contact cards, settings "
                    + "rows — wherever the caret and undo history must survive focus changes.",
                antiPattern: "`if isEditing { TextField } else { Text }` recreates the field "
                    + "on every toggle — watch the badge count up (it turns orange) each time "
                    + "you tap a row. The text survives (it's a binding), but the runtime "
                    + "state is lost: caret, undo history, and focus."
            )
        ) {
            ProfileDemo { title, value in
                EditableProfileRow(
                    title: title,
                    value: value
                )
            }
        } antiPattern: {
            ProfileDemo { title, value in
                BrokenEditableProfileRow(
                    title: title,
                    value: value
                )
            }
        }
    }
}

#Preview {
    NavigationStack {
        Task1_1Demo()
    }
}
