import Foundation

extension MessagesFeedMockData {
    enum DomainError: Error {
        case invalidBundleURL
    }
}

struct MessagesFeedMockData: Decodable {
    let names: [String]
    let messages: [String]

    static func loadFromBundle() async throws -> Self {
        guard let url = Bundle.main.url(
            forResource: "MessagesFeedMockData",
            withExtension: "json"
        ) else {
            throw DomainError.invalidBundleURL
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(MessagesFeedMockData.self, from: data)
    }
}
