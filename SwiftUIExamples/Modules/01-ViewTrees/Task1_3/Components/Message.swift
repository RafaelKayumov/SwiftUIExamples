import Foundation

struct Message: Identifiable {
    let id = UUID()

    let text: String
    let createdAt: Date
    let user: User
}
