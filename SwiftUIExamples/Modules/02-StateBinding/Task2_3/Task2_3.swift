import SwiftUI

// MARK: - Task 2.3 — Shared session: `@Observable` vs `ObservableObject`
//
// One `Session` holding `user: User?` and `isSyncing: Bool`, implemented twice:
// `Session` (`@Observable`) and `SessionLegacy` (`ObservableObject` +
// `@Published`). Both are created once at the demo root, handed down as plain
// properties and drawn as two stacked sections; each session feeds two leaves
// that read one property each, and two debug buttons drive both instances at
// once — a random user and a sync toggle.
//
// Hierarchy — the point of the task:
//   SessionsDemo            owns both sessions, reads no property
//   ├─ UserBadge            `let session: Session`       → reads `user`
//   ├─ SyncIndicator        `let session: Session`       → reads `isSyncing`
//   ├─ UserBadgeLegacy      `@ObservedObject` → any `@Published` change
//   └─ SyncIndicatorLegacy  `@ObservedObject` → any `@Published` change
//
// Note: this demo has no `@main App` of its own, so the sessions are created
// once in `SessionsDemo` (`@State` for both — see the comment there), not at
// app launch.
//
// Verify in Xcode:
// 1. Tap "Random user": `UserBadge` pulses and prints `user`; `SyncIndicator`
//    stays silent. In the legacy section both leaves pulse.
// 2. Tap "Toggle sync": `SyncIndicator` pulses and prints `isSyncing`;
//    `UserBadge` stays silent. Legacy: both leaves again.
// 3. `SessionsDemo` never prints — it reads no session property, so the tap
//    does not re-render the root or the sibling section.
// 4. The sessions survive every re-render: `@State` keeps one instance for the
//    root's lifetime (add a `print` in each `init` to see it fire once).
// 5. Trap: wrap the `@Observable` session in `@State` inside a leaf — its
//    lifetime becomes tied to that node and its state is lost on an identity
//    change.
// 6. Comparison: `@Observable` is what you ship today; `ObservableObject` is
//    what iOS 16 forces on you.

struct Task2_3Demo: View {
    var body: some View {
        ExampleContainer(
            title: "2.3 · Shared session",
            description: ExampleDescription(
                what: "One app-wide `Session` with `user: User?` and "
                    + "`isSyncing: Bool`, implemented twice — `Session` "
                    + "(`@Observable`) and `SessionLegacy` (`ObservableObject` + "
                    + "`@Published`) — passed down as plain properties into two "
                    + "stacked sections. Two debug buttons drive both instances "
                    + "at once: **Random user** and **Toggle sync**. The goal of the exercise: "
                    + "changing the user re-renders only the badge, toggling sync "
                    + "only the indicator.",
                principle: "Observation is decided by **which body reads which "
                    + "property**, and lifetime is decided by **who creates the "
                    + "instance**. With `@Observable`, a plain `let session: "
                    + "Session` in a leaf is enough — access at render time "
                    + "registers the dependency, so a property the leaf never "
                    + "reads cannot invalidate it. `ObservableObject` is "
                    + "coarser: `objectWillChange` fires on *every* `@Published` "
                    + "change, so all subscribers re-render. In both cases the "
                    + "session is created **once at the root** — never in a "
                    + "leaf, and never in `@State` where a leaf's identity can "
                    + "recreate it.",
                solution: "`Session` is an `@Observable final class`, "
                    + "`SessionLegacy` an `ObservableObject` with two "
                    + "`@Published` properties. `SessionsDemo` creates both "
                    + "exactly once with `@State` — for the legacy object a "
                    + "`@StateObject` would subscribe the root itself to "
                    + "`objectWillChange` — and reads none of their properties. "
                    + "Each section splits into two leaves: `UserBadge` / "
                    + "`SyncIndicator` take `let session: Session` and touch a "
                    + "single property, so `@Observable` invalidates exactly one "
                    + "view per change; `UserBadgeLegacy` / "
                    + "`SyncIndicatorLegacy` take `@ObservedObject` and re-render "
                    + "on any `@Published` change. `Self._printChanges()` and "
                    + "`.changePulse()` make the difference visible in the "
                    + "console and on screen.",
                useCase: "Session, auth, and sync status shared by unrelated "
                    + "leaves — a tab bar badge, a settings row, a header — "
                    + "where one changing must not invalidate the others.",
                antiPattern: "Two ways to lose the whole point. (1) `@State "
                    + "private var session = Session()` inside a leaf: the "
                    + "model's lifetime is tied to that node, so any identity "
                    + "change recreates the session and drops its state. (2) The "
                    + "**parent** reading `session.isSyncing` for a caption — "
                    + "now the parent depends on the session, re-renders on "
                    + "every change, and drags both leaves with it. The legacy "
                    + "`ObservableObject` variant shows the same collapse "
                    + "without any mistake: `@Published` notifies every "
                    + "subscriber, so both leaves always re-render."
            )
        ) {
            Task2_3.SessionsDemo()
        }
    }
}

#Preview {
    NavigationStack {
        Task2_3Demo()
    }
}

/// Namespace for Task 2.3, so the shared-session demo never collides with the
/// rest of the app.
///
/// The whole app is one module (one synchronized target folder), and generic
/// names like `User` or `Session` are already taken — `User` by Task 1.3, and a
/// second `User.swift` would clash even at the *file* level (`Multiple commands
/// produce 'User.stringsdata'`). Rule for this task:
///
/// - every type except the `Task2_3Demo` entry point is nested in `Task2_3`;
/// - file names must be unique across the target, so a clashing one gets a
///   prefix (`Task2_3User.swift`); the rest keep their plain names
///   (`Session.swift`, `SessionLeaves.swift`, `SessionsDemo.swift`).
enum Task2_3 {}
