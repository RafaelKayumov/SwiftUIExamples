import SwiftUI

/// The anti-pattern branch: three ways the row's width distribution breaks.
///
/// 1. `Spacer()` — its minimum length (the stack spacing) plus the gaps on
///    both sides is taken from the title, whose dashed outline stops short of
///    the chevron and truncates early. The dashed orange outline and warning
///    badge around the spacer are a visibility aid only, not part of the bug.
/// 2. `.frame(maxWidth: .infinity)` without `alignment: .leading` — the
///    default `.center` alignment centers the title.
/// 3. `.fixedSize()` on a long row — the row ignores the parent's proposal,
///    so the title runs to the edge and the chevron is pushed off-screen
///    (clipped).
struct BrokenListRows: View {
    private let longTitle = "Manage billing, invoices, and payment methods across all workspaces"

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            variant("1 · Spacer() — highlighted in orange for visibility: its width plus both gaps stop the title short of the chevron") {
                card {
                    HStack(spacing: 8) {
                        Text(longTitle)
                            .lineLimit(1)
                            .frameGuide()
                        Spacer()
                            .overlay {
                                spacerGuide
                            }
                        chevron
                    }
                }
            }

            variant("2 · .frame(maxWidth: .infinity) — no alignment means the title centers") {
                card {
                    HStack(spacing: 8) {
                        Text("Account")
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .frameGuide()
                        chevron
                    }
                }
            }

            variant("3 · .fixedSize() on the row — a long title pushes the chevron off-screen") {
                card {
                    Color.clear
                        .frame(height: 20)
                        .overlay(alignment: .leading) {
                            HStack(spacing: 8) {
                                Text(longTitle)
                                    .lineLimit(1)
                                    .frameGuide()
                                chevron
                            }
                            .fixedSize(horizontal: true, vertical: false)
                        }
                        .clipped()
                }
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Three ways the row breaks: Spacer() reserves width and its gaps (outlined in orange for visibility), so the title truncates early; frame(maxWidth: .infinity) without alignment centers the title; fixedSize() lets a long title push the chevron past the edge.")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.tertiary)
    }

    /// Visibility aid for variant 1: a shared `.frameGuide(.orange, …)`
    /// dashed outline (no fill, so it reads as a guide, not a control)
    /// covering the `Spacer` (8 pt minimum) and the 8 pt stack gaps on both
    /// sides, with a tiny warning badge pinned to its top-trailing corner.
    /// Drawn centered on the spacer, so it bridges exactly from the title's
    /// outline to the chevron.
    private var spacerGuide: some View {
        Color.clear
            .frame(width: 24, height: 20)
            .frameGuide(.orange, cornerRadius: 5, dash: [3, 2])
            .overlay(alignment: .topTrailing) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.orange)
                    .padding(1.5)
                    .background(Color(.secondarySystemBackground), in: Circle())
                    .offset(x: 4, y: -8)
            }
    }

    private func card<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            )
    }

    private func variant<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            content()
        }
    }
}

#Preview {
    ScrollView {
        BrokenListRows()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
