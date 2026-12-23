import SwiftUI

/// The two screens every variant can show; switching keeps the service alive
/// because both centres live at the demo root.
enum DemoScreen: String, CaseIterable {
    case home = "Home"
    case details = "Details"

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .details: "list.bullet.rectangle.fill"
        }
    }

    var caption: String {
        switch self {
        case .home:
            "Enqueue a toast here, then switch to Details — the service and "
                + "its current toast stay at the demo root."
        case .details:
            "The same service, reached through the environment — a toast "
                + "enqueued here appears on Home too."
        }
    }
}

/// Shared screen plate: header with the sheet button, a caption and the toast
/// buttons.
struct ToastScreenContent: View {
    let screen: DemoScreen
    let enqueue: (Toast) -> Void
    let dismiss: () -> Void
    let showSheet: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Label(screen.rawValue, systemImage: screen.symbol)
                    .font(.headline)

                Spacer()

                Button(
                    "Show sheet",
                    systemImage: "rectangle.bottomhalf.inset.filled",
                    action: showSheet
                )
                .font(.footnote.weight(.semibold))
                .buttonStyle(.plain)
                .foregroundStyle(.tint)
            }

            Text(screen.caption)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            ToastControls(enqueue: enqueue, dismiss: dismiss)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }
}

/// Success / Error / Dismiss buttons plus the debug Random toast button.
struct ToastControls: View {
    let enqueue: (Toast) -> Void
    let dismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Button("Success") { enqueue(Toast(.success)) }
                    .tint(.green)
                Button("Error") { enqueue(Toast(.error)) }
                    .tint(.red)
                Button("Dismiss", action: dismiss)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            Button {
                enqueue(.random())
            } label: {
                Label("Random toast", systemImage: "dice")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
    }
}

/// iOS 17 screen: reads the typed `ToastCenter` from the environment.
struct ModernToastScreen: View {
    @Environment(ToastCenter.self) private var center
    let screen: DemoScreen
    let showSheet: () -> Void

    var body: some View {
        let _ = Self._printChanges()
        ToastScreenContent(
            screen: screen,
            enqueue: { center.enqueue($0) },
            dismiss: { center.dismissCurrent() },
            showSheet: showSheet
        )
    }
}

/// Legacy screen: reads `ToastCenterLegacy` as an `@EnvironmentObject`.
struct LegacyToastScreen: View {
    @EnvironmentObject private var center: ToastCenterLegacy
    let screen: DemoScreen
    let showSheet: () -> Void

    var body: some View {
        let _ = Self._printChanges()
        ToastScreenContent(
            screen: screen,
            enqueue: { center.enqueue($0) },
            dismiss: { center.dismissCurrent() },
            showSheet: showSheet
        )
    }
}
