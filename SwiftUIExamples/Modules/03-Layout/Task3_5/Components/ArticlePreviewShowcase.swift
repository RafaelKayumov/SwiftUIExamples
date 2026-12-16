import SwiftUI

/// Demo host for `ArticlePreviewCard`: the width lab. The same headline at the
/// three widths the card meets in production, each at its true size in a
/// horizontal scroll so the 800 pt card is not squeezed into a phone column.
///
/// The dashed outline is the headline's frame — card width minus the 4 pt bar,
/// the chip and the two 12 pt gaps. The "Frame" toggle hides the guides to show
/// the card as it ships.
struct ArticlePreviewShowcase: View {
    @State private var showsTitleBounds = true

    private let headline = "Apple reports record quarterly earnings on strong services growth"

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 16) {
                    fixture(width: 280, context: "split-screen")
                    fixture(width: 400, context: "iPhone")
                    fixture(width: 800, context: "iPad")
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Article preview")
                    .font(.headline)
                Text("The dashed outline is the headline's frame: card − 4 pt bar − chip − two 12 pt gaps.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Button {
                withAnimation(.snappy(duration: 0.2)) {
                    showsTitleBounds.toggle()
                }
            } label: {
                Label(
                    "Frame",
                    systemImage: showsTitleBounds ? "rectangle.dashed" : "rectangle"
                )
                .font(.caption2.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.mini)
            .tint(showsTitleBounds ? .accentColor : .secondary)
        }
    }

    private func fixture(width: CGFloat, context: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Text("\(Int(width)) pt")
                    .font(.caption2.weight(.semibold).monospaced())
                Text("· \(context)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            ArticlePreviewCard(
                title: headline,
                category: "Tech",
                showsTitleBounds: showsTitleBounds
            )
            .frame(width: width)
        }
        .frame(width: width, alignment: .leading)
    }
}

#Preview {
    ScrollView {
        ArticlePreviewShowcase()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
