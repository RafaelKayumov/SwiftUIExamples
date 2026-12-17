import SwiftUI

/// The three width-adaptive dashboard-header layouts, plus the padding and
/// flexible-width safety net shared by every strategy.
///
/// `wide` puts title + subtitle on the left and the Add button on the right;
/// `medium` puts the button on the title's row and the subtitle below;
/// `narrow` drops to the short "Hi, …" title, the first clause of the subtitle
/// and an icon-only button. `Mode(width:)` maps a width to the fixed 500 / 320
/// pt cutoffs used by the measured strategies — `ViewThatFits` ignores it and
/// compares each candidate's ideal width instead.
struct DashboardHeaderLayout: View {
    enum Mode: Equatable, Sendable {
        case narrow
        case medium
        case wide

        init(width: CGFloat) {
            if width >= 500 {
                self = .wide
            } else if width >= 320 {
                self = .medium
            } else {
                self = .narrow
            }
        }
    }

    let mode: Mode
    let userName: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Group {
            switch mode {
            case .narrow:
                narrowLayout
            case .medium:
                mediumLayout
            case .wide:
                wideLayout
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
    }
}

private extension DashboardHeaderLayout {
    var wideLayout: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Welcome, \(userName)")
                    .font(.title2.bold())
                    .fixedSize()
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize()
            }
            Spacer(minLength: 16)
            addButton(fullLabel: true)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    var mediumLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Welcome, \(userName)")
                    .font(.title2.bold())
                    .lineLimit(1)
                Spacer()
                addButton(fullLabel: true)
            }
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    var narrowLayout: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hi, \(userName)")
                    .font(.headline)
                Text(shortSubtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            addButton(fullLabel: false)
        }
    }

    func addButton(fullLabel: Bool) -> some View {
        Button(action: action) {
            if fullLabel {
                Label("Add", systemImage: "plus")
            } else {
                Image(systemName: "plus")
            }
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.small)
    }

    var shortSubtitle: String {
        subtitle
            .split(separator: ",")
            .first
            .map { $0.trimmingCharacters(in: .whitespaces) } ?? subtitle
    }
}
