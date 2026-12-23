import SwiftUI

/// Anti-pattern branch for Task 4.3: the toast service is owned by the leaf
/// screen instead of the demo root.
///
/// `BrokenLeafScreen` creates its own `@State` centre and keeps the overlay
/// inside itself. Switching screens changes the screen's identity: its
/// service is destroyed with the toast it was showing (cut off mid-life, no
/// exit transition), and the other screen has its own, unrelated service.
struct BrokenLeafToasts: View {
    @State private var screen: DemoScreen = .home

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner
            brokenVariant
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: 4) {
                Text("Service owned by the leaf:")
                    .font(.footnote.weight(.semibold))

                Text(
                    LocalizedStringKey(
                        "the `@State` centre and the overlay live inside the "
                            + "screen. Switching screens destroys the screen's "
                            + "identity — and the toast with it; each screen "
                            + "owns its own, unrelated service."
                    )
                )
                .font(.footnote)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private var brokenVariant: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Label(
                    "1 · Service inside the leaf — lost with the screen",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.system(.caption, design: .monospaced).weight(.semibold))
                .foregroundStyle(.orange)

                Text(
                    LocalizedStringKey(
                        "Enqueue a toast on Home, then switch to Details: the "
                            + "screen is replaced, its service is destroyed "
                            + "and the toast is cut off mid-life — no exit "
                            + "transition. Details has its own service, so a "
                            + "Home toast never appears there."
                    )
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }

            SegmentedControl(
                selection: $screen,
                accessibilityLabel: "Screen",
                style: .pills
            )

            if screen == .home {
                BrokenLeafScreen(screen: .home)
            } else {
                BrokenLeafScreen(screen: .details)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Wrong: owns the service (`@State` centre) and the overlay itself.
private struct BrokenLeafScreen: View {
    let screen: DemoScreen
    @State private var center = ToastCenter()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(screen.rawValue, systemImage: screen.symbol)
                .font(.headline)

            Text("The service (`@State` centre) lives in this screen.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            ToastControls(
                enqueue: { center.enqueue($0) },
                dismiss: { center.dismissCurrent() }
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay(alignment: .top) {
            ToastOverlay()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .environment(center)
    }
}
