import SwiftUI

/// iOS 17 sheet: reads the typed `ToastCenter` inherited from the demo root.
struct ModernToastSheet: View {
    @Environment(ToastCenter.self) private var center

    var body: some View {
        let _ = Self._printChanges()
        ToastSheetBody(
            enqueue: { center.enqueue($0) },
            dismiss: { center.dismissCurrent() },
            overlay: { ToastOverlay() }
        )
    }
}

/// Legacy sheet: reads `ToastCenterLegacy` as an `@EnvironmentObject`.
struct LegacyToastSheet: View {
    @EnvironmentObject private var center: ToastCenterLegacy

    var body: some View {
        let _ = Self._printChanges()
        ToastSheetBody(
            enqueue: { center.enqueue($0) },
            dismiss: { center.dismissCurrent() },
            overlay: { LegacyToastOverlay() }
        )
    }
}

/// Shared sheet layout with a switch for an overlay of its own: the demo
/// root's overlay sits behind the sheet, so a toast enqueued here is only
/// visible while this overlay is on.
struct ToastSheetBody<Overlay: View>: View {
    let enqueue: (Toast) -> Void
    let dismiss: () -> Void
    @ViewBuilder let overlay: () -> Overlay

    @State private var showsOverlay = true

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Label("Sheet", systemImage: "rectangle.bottomhalf.inset.filled")
                    .font(.headline)

                Text("The sheet inherits the environment, so enqueueing works "
                    + "here without re-injection. The demo root's overlay "
                    + "stays behind the sheet — this switch adds one inside.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ToastControls(enqueue: enqueue, dismiss: dismiss)

            Toggle("Overlay inside the sheet", isOn: $showsOverlay)
                .font(.subheadline)

            Spacer(minLength: 0)
        }
        .padding(20)
        // Room for the drag indicator and the sheet's own toast overlay.
        .padding(.top, 56)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.systemGroupedBackground))
        .overlay(alignment: .top) {
            if showsOverlay {
                overlay().padding(.top, 12)
            }
        }
        .clipped()
    }
}
