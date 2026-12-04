import Foundation

/// One profile field (title + editable value) used as demo data.
struct ProfileField: Identifiable {
    let id = UUID()
    var title: String
    var value: String
}
