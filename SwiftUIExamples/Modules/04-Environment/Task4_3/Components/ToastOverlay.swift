import SwiftUI

/// The toast card: tinted icon, message and close button on a material plate.
struct ToastCard: View {
    let toast: Toast
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: toast.kind.symbol)
                .font(.title3)
                .foregroundStyle(toast.kind.tint)

            Text(toast.text)
                .font(.subheadline.weight(.medium))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 26, height: 26)
                    .background(Color(.systemFill), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 14)
        .padding(.trailing, 10)
        .padding(.vertical, 10)
        .background(
            .thickMaterial,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(toast.kind.tint.opacity(0.3), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.12), radius: 9, y: 4)
        .padding(.horizontal, 14)
        .padding(.top, 12)
    }
}

/// iOS 17 overlay: reads the typed `ToastCenter` from the environment.
/// `_printChanges()` logs every update so the variants can be compared.
struct ToastOverlay: View {
    @Environment(ToastCenter.self) private var center

    var body: some View {
        let _ = Self._printChanges()
        ToastLayer(toast: center.currentToast) { center.dismissCurrent() }
    }
}

/// Legacy overlay: reads `ToastCenterLegacy` as an `@EnvironmentObject`.
struct LegacyToastOverlay: View {
    @EnvironmentObject private var center: ToastCenterLegacy

    var body: some View {
        let _ = Self._printChanges()
        ToastLayer(toast: center.currentToast) { center.dismissCurrent() }
    }
}

/// Shared presentation: a new toast removes the old card and inserts its own,
/// so both leave and arrive through `.move(edge: .top)` + `.opacity`.
private struct ToastLayer: View {
    let toast: Toast?
    let dismiss: () -> Void

    var body: some View {
        ZStack {
            if let toast {
                ToastCard(toast: toast, dismiss: dismiss)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .id(toast.id)
            }
        }
        .animation(.snappy(duration: 0.35), value: toast?.id)
    }
}
