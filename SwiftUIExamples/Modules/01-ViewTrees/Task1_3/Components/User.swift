import Foundation

/// Plain data only: identity and display name. Presence state belongs to
/// `PresenceRegistry`, never to this type.
struct User: Identifiable {
    let id = UUID()
    let name: String
}
