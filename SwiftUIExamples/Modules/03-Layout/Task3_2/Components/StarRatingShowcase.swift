import SwiftUI

/// The demo host: owns the interactive fill and stacks the review card over the
/// layout proofs.
struct StarRatingShowcase: View {
    @State private var fill = 0.8

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            RatingHeroCard(fill: $fill)
            SquareProofs()
        }
    }
}

#Preview {
    ScrollView {
        StarRatingShowcase()
            .padding()
    }
    .background(Color(.systemGroupedBackground))
}
