import SwiftUI

extension Task3_8 {
    /// One lab example: a Correct / Broken badge with the numbers, the demo
    /// stage, and a plain-language caption explaining why it is broken or
    /// correct.
    struct LabCard<Stage: View>: View {
        let status: StatusBadge.Status
        let title: String
        let detail: String
        let caption: String
        let stage: Stage

        init(
            status: StatusBadge.Status,
            title: String,
            detail: String,
            caption: String,
            @ViewBuilder stage: () -> Stage
        ) {
            self.status = status
            self.title = title
            self.detail = detail
            self.caption = caption
            self.stage = stage()
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    StatusBadge(status: status)
                    Text(title)
                        .font(.caption.weight(.semibold))
                        .fixedSize()
                    Spacer(minLength: 4)
                    detailTag
                }

                stage

                Text(caption)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
        }

        private var detailTag: some View {
            Text(detail)
                .font(.caption2.weight(.semibold).monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.primary.opacity(0.06), in: Capsule())
                .fixedSize()
        }
    }
}
