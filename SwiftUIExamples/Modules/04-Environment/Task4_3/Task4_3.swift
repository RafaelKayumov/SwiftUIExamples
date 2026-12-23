import SwiftUI

// MARK: - Task 4.3 — Toast service (@Environment(Type.self) vs @EnvironmentObject)
//
// An app-wide toast service any screen can enqueue into. The centre owns the
// current message; the demo root creates it once, injects it into the
// environment and applies the toast overlay at the top. Leaves only read the
// centre and call `enqueue` / `dismissCurrent`.
//
// Two parallel implementations, compared with a variant picker:
// - iOS 17: `@Observable final class ToastCenter`, owned with `@State`,
//   injected with `.environment(center)` and read with
//   `@Environment(ToastCenter.self)`.
// - Legacy: `final class ToastCenterLegacy: ObservableObject` with
//   `@Published`, owned with `@StateObject`, injected with
//   `.environmentObject` and read with `@EnvironmentObject`.
//
// Each variant has two screens ("Home" / "Details") with Success, Error,
// Dismiss and "Show sheet" buttons — plus a debug **Random** button that
// enqueues a toast with a random kind and sample text — and `_printChanges()`
// in every consuming view. An incoming toast becomes current at once — a
// visible predecessor slides out while the new one slides in — and the centre
// auto-dismisses the current toast after 3 seconds (a cancellable `Task`).
//
// Verify in Xcode:
// 1. Tap Success, then Error while the toast is still showing: the success
//    card slides out and the error card slides in at once — the
//    `.move(edge: .top).combined(with: .opacity)` transition keyed by
//    `toast.id`. After 3 seconds the current toast dismisses itself;
//    tapping its "×" (or Dismiss) clears it at once.
// 2. With a toast showing, switch Home → Details (and back): the service
//    and its current toast survive and a toast enqueued from either screen
//    appears in the same top overlay — the centre lives at the demo root.
// 3. Console `_printChanges()`: iOS 17 — each enqueue (replacing the
//    current toast) or dismiss logs `ToastOverlay` only; the screen with
//    the buttons and the showcase stay silent. Legacy — `Task4_3Showcase`
//    (`_legacyCenter`), `LegacyToastScreen` and `LegacyToastOverlay` all
//    log on every change: that is the granularity gap.
// 4. Open the sheet and enqueue there: the sheet inherits the environment,
//    so the centre is reachable without re-injection. With "Overlay inside
//    the sheet" off nothing is visible (the demo root's overlay sits behind
//    the sheet; the toast shows on the root if the sheet closes within its
//    3 seconds). On, it also slides in inside the sheet.
// 5. Optional vs non-optional typed read: without a writer above,
//    `@Environment(ToastCenter.self) private var center: ToastCenter?`
//    reads `nil` and `center?.enqueue(...)` silently does nothing; drop the
//    `?` and the app traps at access: "No Observable object of type
//    ToastCenter found. A View.environmentObject(_:) for ToastCenter may be
//    missing as an ancestor of this view." (legacy: "No ObservableObject of
//    type ToastCenterLegacy found. …").
// 6. Switch to "Anti-pattern": the service is created inside the leaf.
//    Enqueue a toast on Home, then switch to Details: the screen's identity
//    changes, its `@State` centre is destroyed and the toast is cut off
//    mid-life (no exit transition); Details has its own service, so the
//    Home toast never appears there.
// 7. Tap **Random** (debug) repeatedly: each tap replaces the current toast
//    with one of a random kind (success / error / info) and sample text,
//    restarting its 3-second timer; the transition matches step 1.

struct Task4_3Demo: View {
    var body: some View {
        ExampleContainer(
            title: "4.3 · Toast service",
            description: ExampleDescription(
                what: "An app-wide **toast service** owned by the demo root: "
                    + "any screen enqueues a **success**, **error** or "
                    + "**info** message, the root draws the current toast at "
                    + "the top with a move-fade transition, and it dismisses "
                    + "itself after 3 seconds — or at once via its **×**. A "
                    + "new toast replaces the visible one immediately: the "
                    + "old card slides out while the new one slides in. Two "
                    + "implementations are compared through a variant "
                    + "picker: **iOS 17** — `@Observable "
                    + "final class ToastCenter`, injected with "
                    + "`.environment(center)` and read with "
                    + "`@Environment(ToastCenter.self)`; **Legacy** — "
                    + "`final class ToastCenterLegacy: ObservableObject` "
                    + "with `@Published`, owned with `@StateObject`, "
                    + "injected with `.environmentObject` and read with "
                    + "`@EnvironmentObject`. Each variant has two screens "
                    + "(**Home** / **Details**) with **Success / Error / "
                    + "Dismiss** buttons, a **Show sheet** button and a "
                    + "**Random** debug button; the sheet has a switch for "
                    + "an overlay of its own, and `_printChanges()` sits in "
                    + "every consuming view.",
                principle: "An app-wide service belongs to the **highest view "
                    + "that must keep it alive** — the app root, here the "
                    + "demo root — and reaches every leaf through the "
                    + "**environment**, never as an init parameter. iOS 17 "
                    + "keys the environment by **type** "
                    + "(`@Environment(ToastCenter.self)`); the legacy path "
                    + "needs `ObservableObject` + `@EnvironmentObject`. The "
                    + "two differ in update granularity: `@Observable` "
                    + "re-runs only the body that **read** the changed "
                    + "property (the toast view), while `@EnvironmentObject` "
                    + "invalidates **every view holding it** when any "
                    + "`@Published` property changes. The typed read can be "
                    + "optional — a missing injection reads `nil`, silently "
                    + "— or non-optional, which traps at access; the legacy "
                    + "wrapper has no optional form. Presentations "
                    + "(`.sheet`, `.fullScreenCover`) **inherit** the "
                    + "environment, but are painted above the root, so the "
                    + "root's overlay is covered by them.",
                solution: "`Toast` (`Identifiable`, `Kind` + text, sample "
                    + "texts per kind) and two centres with the same API: "
                    + "`enqueue(_:)` makes the incoming toast current at "
                    + "once — replacing a visible one — and "
                    + "`dismissCurrent()` clears it. Each centre schedules "
                    + "the current toast's 3-second auto-dismiss in a "
                    + "cancellable `Task`, restarted on every replacement — "
                    + "one timer per service, so several overlays never "
                    + "double-dismiss. "
                    + "The demo root creates the centres once (`@State` for "
                    + "`@Observable`, `@StateObject` for the legacy class — "
                    + "kept above the variant and screen switchers), injects "
                    + "them and applies `.overlay(alignment: .top)` on the "
                    + "shared screen plate with a variant overlay "
                    + "(`ToastOverlay` / `LegacyToastOverlay`) that reads "
                    + "the centre **itself** and owns the `if let`, the "
                    + "`.move(edge: .top)` + `.opacity` transition, "
                    + "`.id(toast.id)` and `.animation(_:value:)`. Each "
                    + "variant has two screens plus a sheet; the sheet "
                    + "inherits the environment and has a switch that adds "
                    + "an overlay inside it. The debug **Random** button "
                    + "enqueues a Toast with a random kind and sample text.",
                useCase: "App-wide transient feedback — saved, upload failed, "
                    + "offline — enqueued from any screen or sheet and "
                    + "painted from one root-owned service; also the "
                    + "migration path from `@EnvironmentObject` to the "
                    + "iOS 17 typed `@Environment`.",
                antiPattern: "**Service inside the leaf** (in the branch): the "
                    + "screen owns the service — `@State` centre and the "
                    + "overlay live inside it. Switching screens replaces the "
                    + "screen's identity: its service is destroyed and the "
                    + "toast is cut off mid-life (no exit transition); each "
                    + "screen has its own, unrelated service. Other traps "
                    + "(not built): **centre built in `body`** — "
                    + "`.environment(ToastCenter())` inline creates a new "
                    + "service on every re-render of the host, so any state "
                    + "change drops the toast; **optional read without a "
                    + "writer** — `@Environment(ToastCenter.self) private var "
                    + "center: ToastCenter?` reads `nil` above a subtree with "
                    + "no `.environment(center)`, so `center?.enqueue(...)` "
                    + "silently does nothing (the non-optional form traps at "
                    + "access); **eager read in the host** — the host itself "
                    + "reads `currentToast` and passes it down, so every "
                    + "toast change re-renders the whole host instead of only "
                    + "`ToastOverlay`; **fresh centre in the sheet** — "
                    + "`.environment(ToastCenter())` inside `.sheet` gives "
                    + "the sheet its own service: toasts enqueued there never "
                    + "reach the root overlay and die with the sheet (a sheet "
                    + "inherits the environment — it only needs its own "
                    + "overlay, not a new centre)."
            )
        ) {
            Task4_3Showcase()
        } antiPattern: {
            BrokenLeafToasts()
        }
    }
}

#Preview {
    NavigationStack {
        Task4_3Demo()
    }
}
