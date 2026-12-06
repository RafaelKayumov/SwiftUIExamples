import Foundation

protocol UserOnlineStatusService {
    func fetchUserIsOnline(for userID: User.ID) async throws -> Bool
}

final class MockUserOnlineStatusService: UserOnlineStatusService {
    func fetchUserIsOnline(for userID: User.ID) async throws -> Bool {
        try await Task.sleep(
            for: .seconds(
                TimeInterval.random(in: 1..<3)
            )
        )

        return Bool.random()
    }
}
