import Combine

extension Task2_3 {
    final class SessionLegacy: ObservableObject {
        @Published var user: User?
        @Published var isSyncing = false
    }
}
