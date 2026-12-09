import Observation

extension Task2_3 {
    @Observable
    final class Session {
        var user: User?
        var isSyncing = false
    }
}
