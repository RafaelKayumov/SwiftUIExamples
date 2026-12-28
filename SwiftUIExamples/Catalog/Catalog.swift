import SwiftUI

/// One example, identified by a stable id ("1.1", "2.3", …).
struct Example: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String
}

/// A topic area (module) of related examples.
struct Module: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let systemImage: String
    let summary: String
    let examples: [Example]
}

/// The example catalog, decoded once from `catalog.json` in the app bundle.
///
/// Navigation is value-based: `NavigationLink(value:)` pushes an `Example` or
/// `Module`, and `ExampleDetailView` builds the concrete destination via a
/// type-safe `@ViewBuilder` switch — no `AnyView`.
///
/// JSON stores only data (`id`, titles, subtitles, icons, summaries); the `id`
/// links each entry to its screen in `ExampleDetailView`.
enum Catalog {
    static let modules: [Module] = load()

    private static func load() -> [Module] {
        do {
            guard let url = Bundle.main.url(
                forResource: "catalog",
                withExtension: "json"
            ) else {
                throw URLError(.fileDoesNotExist)
            }
            return try JSONDecoder().decode(
                [Module].self,
                from: Data(contentsOf: url)
            )
        } catch {
            // The catalog ships in the bundle; reaching here means a broken build.
            assertionFailure("Failed to load the example catalog: \(error)")
            return []
        }
    }
}

/// Builds the concrete screen for an example, type-safely (no `AnyView`).
///
/// Add a `case` here when you solve a new example.
struct ExampleDetailView: View {
    let example: Example

    @ViewBuilder
    var body: some View {
        switch example.id {
        case "1.1": Task1_1Demo()
        case "1.2": Task1_2Demo()
        case "1.3": Task1_3Demo()
        case "2.1": Task2_1Demo()
        case "2.2": Task2_2Demo()
        case "2.3": Task2_3Demo()
        case "2.4": Task2_4Demo()
        case "2.5": Task2_5Demo()
        case "3.1": Task3_1Demo()
        case "3.2": Task3_2Demo()
        case "3.3": Task3_3Demo()
        case "3.4": Task3_4Demo()
        case "3.5": Task3_5Demo()
        case "3.6": Task3_6Demo()
        case "3.7": Task3_7Demo()
        case "3.8": Task3_8Demo()
        case "3.9": Task3_9Demo()
        case "4.1": Task4_1Demo()
        case "4.2": Task4_2Demo()
        case "4.3": Task4_3Demo()
        case "4.4": Task4_4Demo()
        case "5.1": Task5_1Demo()
        case "5.2": Task5_2Demo()
        default: PlaceholderExampleView(id: example.id)
        }
    }
}

/// Shown for examples that are registered but not implemented yet.
struct PlaceholderExampleView: View {
    let id: String

    var body: some View {
        ContentUnavailableView(
            "Example \(id)",
            systemImage: "hammer",
            description: Text("Not implemented yet. Solve it, then add a case in `ExampleDetailView`.")
        )
    }
}
