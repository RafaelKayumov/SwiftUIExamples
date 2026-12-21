import SwiftUI

extension Task4_1 {
    enum FormDensity: String, CaseIterable, Hashable {
        case comfortable = "Comfortable"
        case compact = "Compact"
    }
}

extension Task4_1.FormDensity {
    var verticalPadding: CGFloat {
        switch self {
        case .comfortable: return 14
        case .compact: return 7
        }
    }

    var labelWidth: CGFloat {
        switch self {
        case .comfortable: return 112
        case .compact: return 88
        }
    }

    var headerTopPadding: CGFloat {
        switch self {
        case .comfortable: return 18
        case .compact: return 10
        }
    }

    var font: Font {
        switch self {
        case .comfortable: return .body
        case .compact: return .callout
        }
    }
}
