import Foundation

/// The single source of truth for the whole wizard.
///
/// Option 1 from the manual: one `@State var draft` at the wizard level, passed
/// down to each step as a `Binding`. Because every step reads and writes the
/// same `draft`, navigating between steps can never lose data, and "Start over"
/// is a single `draft = ListingDraft()`.
struct ListingDraft: Equatable {
    var info = ""
    var price = Decimal()
    var description = ""
}
