import SwiftUI

extension Task2_3 {
    /// Demo root: owns both sessions once — `@State` for each — hands them down
    /// as plain properties and drives them from two debug buttons.
    ///
    /// Its body reads **no** session property, so this view never re-renders on
    /// a session change: only the leaf that read the changed property does.
    struct SessionsDemo: View {
        @State private var session = Session()

        // `@State`, not `@StateObject`: a `StateObject` subscribes its owner to
        // `objectWillChange`, so this root would re-render on *every* legacy
        // change. The leaves subscribe themselves via `@ObservedObject`.
        @State private var legacy = SessionLegacy()

        var body: some View {
            let _ = Self._printChanges()

            VStack(spacing: 18) {
                section(
                    "iOS 17+ · @Observable",
                    detail: "plain property"
                ) {
                    UserBadge(session: session)

                    Divider()

                    SyncIndicator(session: session)
                }

                section(
                    "iOS 16 · ObservableObject",
                    detail: "@ObservedObject"
                ) {
                    UserBadgeLegacy(session: legacy)

                    Divider()

                    SyncIndicatorLegacy(session: legacy)
                }

                controls
            }
        }

        // MARK: - Controls

        private var controls: some View {
            HStack(spacing: 8) {
                Button {
                    let name = Self.names
                        .filter { $0 != session.user?.name }
                        .randomElement() ?? "Guest"
                    session.user = User(name: name)
                    legacy.user = User(name: name)
                } label: {
                    Label(
                        "Random user",
                        systemImage: "shuffle"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                Button {
                    session.isSyncing.toggle()
                    legacy.isSyncing.toggle()
                } label: {
                    Label(
                        "Toggle sync",
                        systemImage: "arrow.triangle.2.circlepath"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .font(.subheadline)
        }

        // MARK: - Section chrome

        private func section<Content: View>(
            _ title: String,
            detail: String,
            @ViewBuilder content: () -> Content
        ) -> some View {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(title)

                    Spacer(minLength: 0)

                    Text(detail)
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 2)

                VStack(spacing: 0) {
                    content()
                }
                .background(
                    .quaternary,
                    in: RoundedRectangle(
                        cornerRadius: 14,
                        style: .continuous
                    )
                )
            }
        }

        // MARK: - Data

        private static let names = [
            "Alice",
            "Bob",
            "Mia",
            "Noah",
            "Zoe",
        ]
    }
}
