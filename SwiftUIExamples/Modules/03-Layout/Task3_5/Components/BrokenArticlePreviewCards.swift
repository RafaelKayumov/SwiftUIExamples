import SwiftUI

/// The anti-pattern branch: three ways the card's width distribution breaks.
///
/// 1. **Bare accent bar.** A `Shape` has no preferred width, so the `HStack`
///    hands it a full share of the remainder — about half the plate (151 of
///    400 pt) — and the headline gets the same half and wraps into four lines
///    instead of two. This is the reported bug.
/// 2. **`layoutPriority(1)` placed before `.frame(maxWidth: .infinity, …)`.**
///    The frame becomes the stack's child and the priority is silently dropped,
///    so the "key line" changes nothing: the card looks exactly like 1. (The
///    inline `.fixedSize(vertical:)` only cancels a height squeeze from
///    `ExampleContainer`'s multi-child `ZStack`; it does not affect width.)
/// 3. **`.fixedSize()` on the whole card.** It ignores the parent's proposal,
///    the headline takes its full single-line width and the row runs past the
///    plate (clipped).
struct BrokenArticlePreviewCards: View {
    private let headline = "Apple reports record quarterly earnings on strong services growth"

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            variant("1 · Bare accent bar — no preferred width, so it takes about half the plate and the headline wraps") {
                plate {
                    HStack(alignment: .top, spacing: 12) {
                        accentBar
                        Text(headline)
                            .font(.headline)
                            .frameGuide()
                        CategoryChip(category: "Tech")
                    }
                }
            }

            variant("2 · .layoutPriority(1) before .frame(maxWidth: .infinity) — the frame becomes the stack's child and the priority is dropped") {
                plate {
                    HStack(alignment: .top, spacing: 12) {
                        accentBar
                        Text(headline)
                            .font(.headline)
                            // `ExampleContainer.demoCard` is a `ZStack` with a
                            // second (inactive) branch. A multi-child `ZStack`
                            // re-proposes its resolved height, the outer
                            // `VStack` divides it, and the `Text` would honour
                            // that finite height and tail-truncate its last
                            // line ("growth" → "gro…"). `fixedSize(vertical:)`
                            // makes it report its full wrapped height instead,
                            // so this variant shows only the dropped priority.
                            .fixedSize(horizontal: false, vertical: true)
                            .layoutPriority(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frameGuide()
                        CategoryChip(category: "Tech")
                    }
                }
            }

            variant("3 · .fixedSize() on the card — it ignores the proposal and runs past the plate (clipped)") {
                plate {
                    // The fixed-size row is mounted in an overlay so its
                    // ideal width cannot propagate into the surrounding
                    // layout — only the plate's own size counts.
                    Color.clear
                        .frame(height: 24)
                        .overlay(alignment: .leading) {
                            HStack(alignment: .top, spacing: 12) {
                                accentBar
                                    .frame(width: 4)
                                Text(headline)
                                    .font(.headline)
                                    .frameGuide()
                                CategoryChip(category: "Tech")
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

            Text("Three ways the card's width breaks: a bare accent bar has no preferred width, so the stack hands it half the plate (1); .layoutPriority(1) placed before a .frame(…) is dropped by that frame (2); .fixedSize() on the card ignores the proposal and runs past the plate (3).")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    /// The accent bar without `.frame(width: 4)`: a plain filled shape, free to
    /// accept any width the stack offers it.
    private var accentBar: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(accent)
    }

    private var accent: LinearGradient {
        LinearGradient(
            colors: [.accentColor, .accentColor.opacity(0.55)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func plate<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
        BrokenArticlePreviewCards()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
