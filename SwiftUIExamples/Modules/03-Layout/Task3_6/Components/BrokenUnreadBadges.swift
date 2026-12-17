import SwiftUI

/// The anti-pattern branch: three ways the unread badge breaks the row.
///
/// 1. **Badge in the avatar's `ZStack`.** A `ZStack` reports the union of its
///    children; a badge larger than the 40 pt avatar widens the avatar
///    column, pushes the text column right and grows the row.
/// 2. **Overlay without `.fixedSize()`.** The overlay hands the badge only
///    the avatar's 40×40 proposal; a pill wider than that is squeezed and its
///    count truncates instead of keeping its ideal width.
/// 3. **`.offset` instead of alignment guides.** `offset` only moves the
///    painted pixels — layout keeps the badge at the inset corner, so the
///    plate's clip cuts the painted badge.
struct BrokenUnreadBadges: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            variant("1 · ZStack instead of overlay — the bigger 99+ badge joins the layout, pushes the text column right and grows the row") {
                plate {
                    VStack(spacing: 10) {
                        row(
                            name: "Alice Chen",
                            preview: "The badge is larger than the avatar.",
                            showsGuide: true
                        ) {
                            ZStack(alignment: .topTrailing) {
                                avatar("AC")
                                badge(
                                    "99+",
                                    font: .title3.weight(.bold),
                                    padding: 10
                                )
                            }
                        }

                        row(
                            name: "Bob Martinez",
                            preview: "No badge: the avatar column is 40 pt.",
                            showsGuide: true
                        ) {
                            avatar("BM")
                        }
                    }
                }
            }

            variant("2 · overlay without .fixedSize() — the avatar's 40×40 proposal squeezes the 99+ pill and the count truncates") {
                plate {
                    row(
                        name: "Alice Chen",
                        preview: "The pill is capped at the avatar's box."
                    ) {
                        avatar("AC")
                            .overlay(alignment: .topTrailing) {
                                badge(
                                    "99+",
                                    font: .body.weight(.bold),
                                    padding: 6
                                )
                                .alignmentGuide(.top) { $0.height / 2 }
                                .alignmentGuide(.trailing) { $0.width / 2 }
                            }
                    }
                }
            }

            variant("3 · .offset instead of alignment guides — painted outside, laid out inside, clipped by the plate") {
                plate(padding: 4) {
                    row(
                        name: "Alice Chen",
                        preview: "Layout keeps the badge at the inset corner."
                    ) {
                        avatar("AC")
                            .overlay(alignment: .topTrailing) {
                                badge(
                                    "3",
                                    font: .caption2.weight(.bold),
                                    padding: 4
                                )
                                .fixedSize()
                                .offset(x: 10, y: -10)
                            }
                    }
                }
            }
        }
    }

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Three ways the badge breaks the row: in a ZStack its size joins the layout, so a bigger badge shifts the text column and grows the row (1); an overlay without .fixedSize() squeezes a wider 99+ pill into the avatar's 40×40 box and truncates its count (2); .offset only moves the painted pixels, leaving the layout bounds behind so the clip cuts the badge (3).")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func avatar(_ initials: String) -> some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [Color.teal.opacity(0.7), .teal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 40, height: 40)
            .overlay {
                Text(initials)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }
    }

    private func badge(
        _ text: String,
        font: Font,
        padding: CGFloat
    ) -> some View {
        Text(text)
            .font(font)
            .monospacedDigit()
            .foregroundStyle(.white)
            .padding(padding)
            .frame(minWidth: 20, minHeight: 20)
            .background(Capsule().fill(Color.orange.gradient))
            .overlay {
                Capsule()
                    .strokeBorder(Color(.systemBackground), lineWidth: 2)
            }
    }

    private func row<Avatar: View>(
        name: String,
        preview: String,
        showsGuide: Bool = false,
        @ViewBuilder avatar: () -> Avatar
    ) -> some View {
        HStack(spacing: 16) {
            avatar()

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.headline)
                    .lineLimit(1)
                Text(preview)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frameGuide(showsGuide ? .orange : .clear, cornerRadius: 8)
    }

    private func plate<Content: View>(
        padding: CGFloat = 16,
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(padding)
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
        BrokenUnreadBadges()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
