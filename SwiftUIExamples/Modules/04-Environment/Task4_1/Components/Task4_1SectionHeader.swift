import SwiftUI

extension Task4_1 {
    struct SectionHeader: View {
        let title: String
        @Environment private var density: FormDensity

        init(title: String, densityKeyPath: DensityKeyPath) {
            self.title = title
            self._density = Environment(densityKeyPath)
        }

        var body: some View {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(.secondary)
                .padding(.top, density.headerTopPadding)
                .padding(.bottom, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
