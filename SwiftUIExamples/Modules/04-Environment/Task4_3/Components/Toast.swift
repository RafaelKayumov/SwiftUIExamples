import SwiftUI

/// One transient message the toast service can show.
struct Toast: Identifiable, Equatable {
    enum Kind: CaseIterable {
        case success, error, info
    }

    let id = UUID()
    let kind: Kind
    let text: String
}

extension Toast {
    /// A toast of `kind` with one of its sample texts.
    init(_ kind: Kind) {
        self.init(kind: kind, text: kind.samples.randomElement() ?? "")
    }

    /// A toast with a random kind and sample text (debug button).
    static func random() -> Toast {
        Toast(Kind.allCases.randomElement() ?? .info)
    }
}

extension Toast.Kind {
    var symbol: String {
        switch self {
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        case .info: "info.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .success: .green
        case .error: .red
        case .info: .blue
        }
    }

    var samples: [String] {
        switch self {
        case .success: ["Saved", "Order placed", "Draft published"]
        case .error: ["Upload failed", "Payment declined", "Offline — will retry"]
        case .info: ["Synced 3 items", "New message from Alex", "Low stock: 2 left"]
        }
    }
}
