import SwiftUI

/// iOS 17 toast service: `@Observable`, owned at the demo root and read
/// through the typed `@Environment(ToastCenter.self)`.
@Observable
final class ToastCenter {
    private(set) var currentToast: Toast?
    @ObservationIgnored private var dismissTask: Task<Void, Never>?

    /// Makes `toast` current at once — replacing a visible toast — and
    /// restarts its 3-second auto-dismiss.
    func enqueue(_ toast: Toast) {
        present(toast)
    }

    /// Clears the current toast and cancels its auto-dismiss.
    func dismissCurrent() {
        present(nil)
    }

    /// Makes `toast` current and schedules its 3-second auto-dismiss.
    private func present(_ toast: Toast?) {
        currentToast = toast
        dismissTask?.cancel()
        guard toast != nil else { return }
        dismissTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self.dismissCurrent()
        }
    }
}

/// Legacy toast service: `ObservableObject` + `@Published`, owned with
/// `@StateObject` and read through `@EnvironmentObject`.
final class ToastCenterLegacy: ObservableObject {
    @Published private(set) var currentToast: Toast?
    private var dismissTask: Task<Void, Never>?

    /// Makes `toast` current at once — replacing a visible toast — and
    /// restarts its 3-second auto-dismiss.
    func enqueue(_ toast: Toast) {
        present(toast)
    }

    /// Clears the current toast and cancels its auto-dismiss.
    func dismissCurrent() {
        present(nil)
    }

    /// Makes `toast` current and schedules its 3-second auto-dismiss.
    private func present(_ toast: Toast?) {
        currentToast = toast
        dismissTask?.cancel()
        guard toast != nil else { return }
        dismissTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            self.dismissCurrent()
        }
    }
}
