import SwiftUI

/// Demo data and call sites for Task 1.2.
///
/// Every configuration below goes through the same `SettingsRow`, so a finished
/// component should render all of them without per-row `HStack` or `if` code.
struct SettingsDemo: View {
    var body: some View {
        VStack(
            alignment: .leading,
            spacing: 24
        ) {
            section("Account") {
                SettingsRow {
                    Image(systemName: "person.crop.circle")
                } content: {
                    Text("Profile")
                    Text(verbatim: "Alice · alice@example.com")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } trailing: {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }

                Divider()
                    .padding(.leading, 48)

                SettingsRow {
                    Image(systemName: "envelope")
                } content: {
                    Group {
                        Text("Email")
                        Text(verbatim: "alice@example.com")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } trailing: {
                    Text("Change")
                        .font(.subheadline)
                        .foregroundStyle(.tint)
                }
            }

            section("Notifications") {
                SettingsToggleRow(
                    icon: "bell.badge",
                    title: "Product updates",
                    isOn: true
                )

                Divider()
                    .padding(.leading, 48)

                SettingsToggleRow(
                    icon: "envelope.badge",
                    title: "Account summary",
                    subtitle: "A monthly digest of your activity",
                    isOn: false
                )
            }

            section("About") {
                // No leading icon
                SettingsRow(
                    content: {
                        Text("Version")
                    },
                    trailing: {
                        Text("1.0")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                )

                Divider()

                SettingsRow {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                } content: {
                    Text("Sign out")
                        .foregroundStyle(.red)
                } trailing: {
                    EmptyView()
                }
            }

            section("Verify") {
                SettingsVerification()
            }
        }
    }

    private func section<Rows: View>(
        _ title: String,
        @ViewBuilder rows: () -> Rows
    ) -> some View {
        VStack(
            alignment: .leading,
            spacing: 8
        ) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                rows()
            }
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(
                    cornerRadius: 12,
                    style: .continuous
                )
            )
        }
    }
}
