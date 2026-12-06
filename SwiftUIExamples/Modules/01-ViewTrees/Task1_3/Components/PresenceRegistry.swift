import Foundation
import Observation

/// Owns presence polling for every user in the feed. `User` stays a plain
/// value; all mutable runtime state lives here, keyed by `User.ID`.
@Observable @MainActor
final class PresenceRegistry {
    /// Identifies a node that keeps a subscription alive. The same message can
    /// be rendered twice — in the feed and in the pinned header — and each
    /// node must count separately.
    enum Slot: Hashable {
        case row(Message.ID)
        case pinned(Message.ID)
    }

    struct Snapshot {
        var isOnline = false
        var fetchCount = 0
        var subscriberCount = 0
        var isPolling = false
        var nextPollAt: Date?
        var pollInterval: TimeInterval
    }

    private struct Entry {
        var isOnline = false
        var fetchCount = 0
        var subscribers: Set<Slot> = []
        var nextPollAt: Date?
        var task: Task<Void, Never>?
    }

    private let service: any UserOnlineStatusService
    private var entries: [User.ID: Entry] = [:]

    init(service: any UserOnlineStatusService) {
        self.service = service
    }

    /// A single observable registry means any entry change invalidates every
    /// reader. That is fine for a handful of demo users; a large feed would
    /// keep one observable state object per user instead.
    func snapshot(for user: User) -> Snapshot {
        let entry = entries[user.id]

        return Snapshot(
            isOnline: entry?.isOnline ?? false,
            fetchCount: entry?.fetchCount ?? 0,
            subscriberCount: entry?.subscribers.count ?? 0,
            isPolling: entry?.task != nil,
            nextPollAt: entry?.nextPollAt,
            pollInterval: Self.pollInterval
        )
    }

    /// Demo-only: gives a user a starting value before the first fetch, so the
    /// feed does not open with everyone offline.
    func setInitialStatus(_ isOnline: Bool, for user: User) {
        var entry = entries[user.id, default: Entry()]
        entry.isOnline = isOnline
        entries[user.id] = entry
    }

    /// Called from a node's `.task`. Holds the subscription open until SwiftUI
    /// cancels the task, then releases it.
    func track(_ user: User, slot: Slot) async {
        attach(user, slot: slot)

        defer {
            detach(user, slot: slot)
        }

        // Deliberately parked to demonstrate the SwiftUI principle: `.task`
        // lives exactly as long as its node, and the `defer` above runs only
        // when SwiftUI cancels that task. A real app could hold it with
        // `withTaskCancellationHandler` + `AsyncStream`/continuation, or use
        // `onAppear` / `onDisappear` for the subscription instead.
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(60))
        }
    }
}

private extension PresenceRegistry {
    static let pollInterval: TimeInterval = 10

    func attach(_ user: User, slot: Slot) {
        var entry = entries[user.id, default: Entry()]

        guard entry.subscribers.insert(slot).inserted else { return }

        entries[user.id] = entry
        print("Row appeared for \(user.name) — rows: \(entry.subscribers.count)")

        if entry.task == nil {
            startPolling(for: user)
        }
    }

    func detach(_ user: User, slot: Slot) {
        guard var entry = entries[user.id] else { return }

        entry.subscribers.remove(slot)
        entries[user.id] = entry
        print("Row disappeared for \(user.name) — rows: \(entry.subscribers.count)")

        if entry.subscribers.isEmpty {
            stopPolling(for: user)
        }
    }

    func startPolling(for user: User) {
        guard var entry = entries[user.id], entry.task == nil else { return }

        print("Presence polling started for \(user.name)")

        entry.task = Task { [weak self] in
            await self?.runPollingLoop(for: user)
        }
        entries[user.id] = entry
    }

    func stopPolling(for user: User) {
        guard var entry = entries[user.id], let task = entry.task else { return }

        task.cancel()
        entry.task = nil
        entry.nextPollAt = nil
        entries[user.id] = entry
        print("Presence polling cancelled for \(user.name)")
    }

    func runPollingLoop(for user: User) async {
        while !Task.isCancelled {
            do {
                let isOnline = try await service.fetchUserIsOnline(
                    for: user.id
                )

                guard var entry = entries[user.id] else { return }

                entry.isOnline = isOnline
                entry.fetchCount += 1
                // Countdown source for the debug strip: the loop sleeps for
                // exactly one interval after a successful fetch.
                entry.nextPollAt = Date().addingTimeInterval(Self.pollInterval)
                entries[user.id] = entry
            } catch is CancellationError {
                break
            } catch {
                print("Presence fetch failed for \(user.name): \(error)")
            }

            // One fetch every 10 seconds per user, no matter how many rows of
            // that user are currently subscribed.
            try? await Task.sleep(for: .seconds(Self.pollInterval))
        }
    }
}
