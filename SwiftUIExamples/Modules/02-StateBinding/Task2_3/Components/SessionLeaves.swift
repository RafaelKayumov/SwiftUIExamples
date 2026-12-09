import SwiftUI

extension Task2_3 {
    // MARK: - iOS 17+ (`@Observable`)

    /// Reads only `user`, so toggling sync never re-renders this view.
    struct UserBadge: View {
        let session: Session

        var body: some View {
            let _ = Self._printChanges()

            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle.fill")
                    .foregroundStyle(.secondary)

                Text(session.user?.name ?? "guest")
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .sessionRow()
            .changePulse("Badge")
        }
    }

    /// Reads only `isSyncing`, so changing the user never re-renders this view.
    struct SyncIndicator: View {
        let session: Session

        var body: some View {
            let _ = Self._printChanges()

            HStack(spacing: 10) {
                if session.isSyncing {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Image(systemName: "checkmark.icloud.fill")
                        .foregroundStyle(.secondary)
                }

                Text(session.isSyncing ? "Syncing…" : "Idle")
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .sessionRow()
            .changePulse("Sync")
        }
    }

    // MARK: - Legacy (`ObservableObject`)

    /// `@ObservedObject` subscribes to `objectWillChange`, so **any**
    /// `@Published` change re-renders this view — even a change to `isSyncing`,
    /// a property it never reads.
    struct UserBadgeLegacy: View {
        @ObservedObject var session: SessionLegacy

        var body: some View {
            let _ = Self._printChanges()

            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle.fill")
                    .foregroundStyle(.secondary)

                Text(session.user?.name ?? "guest")
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .sessionRow()
            .changePulse("Badge")
        }
    }

    /// Same coarseness in the other direction: a user change re-renders it too.
    struct SyncIndicatorLegacy: View {
        @ObservedObject var session: SessionLegacy

        var body: some View {
            let _ = Self._printChanges()

            HStack(spacing: 10) {
                if session.isSyncing {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Image(systemName: "checkmark.icloud.fill")
                        .foregroundStyle(.secondary)
                }

                Text(session.isSyncing ? "Syncing…" : "Idle")
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .sessionRow()
            .changePulse("Sync")
        }
    }
}

// MARK: - Row chrome

private extension View {
    /// One plain list row: no capsule, no card of its own.
    func sessionRow() -> some View {
        font(.subheadline)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
    }
}
