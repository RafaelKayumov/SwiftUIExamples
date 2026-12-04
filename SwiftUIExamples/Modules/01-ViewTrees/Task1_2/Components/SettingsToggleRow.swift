import SwiftUI

/// Settings row with a switch that owns its own state.
///
/// Why: keeping the switch state in the row confines invalidation to one row —
/// with `@State` in `SettingsDemo`, every flip would invalidate the whole demo
/// and re-render its neighbours.
struct SettingsToggleRow: View {
    private let icon: String
    private let title: String
    private let subtitle: String?

    @State private var isOn: Bool

    init(
        icon: String,
        title: String,
        subtitle: String? = nil,
        isOn: Bool = false
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self._isOn = State(initialValue: isOn)
    }

    var body: some View {
        SettingsRow {
            Image(systemName: icon)
        } content: {
            Text(title)
            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } trailing: {
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
    }
}
