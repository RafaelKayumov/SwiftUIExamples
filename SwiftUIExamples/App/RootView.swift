import SwiftUI

/// Root of the catalog: a single `NavigationStack` driven by value-based
/// navigation (no `AnyView`, no tab bar, no "More" nesting).
struct RootView: View {
    var body: some View {
        NavigationStack {
            HomeView()
                .navigationDestination(for: Module.self) { module in
                    ModuleDetailView(module: module)
                }
                .navigationDestination(for: Example.self) { example in
                    ExampleDetailView(example: example)
                }
        }
    }
}

/// Home screen: collection header + topic selector.
struct HomeView: View {
    var body: some View {
        List {
            Section {
                CollectionHeader()
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section("Topics") {
                ForEach(Catalog.modules) { module in
                    NavigationLink(value: module) {
                        ModuleRow(module: module)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("SwiftUI Examples")
    }
}

/// Beautifully formatted header describing the collection.
struct CollectionHeader: View {
    private var exampleCount: Int {
        Catalog.modules.reduce(0) { $0 + $1.examples.count }
    }

    var body: some View {
        VStack(
            alignment: .leading,
            spacing: 10
        ) {
            Text("A catalog of small, self-contained SwiftUI examples. Each one drills a single concept — identity, state, layout, the environment, animations, and custom layout — with a short explanation and a live, runnable demo.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            HStack {
                Image(systemName: "square.grid.2x2")
                Text("\(Catalog.modules.count) topics · \(exampleCount) examples")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.tint)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
}

/// A topic row in the home screen selector.
struct ModuleRow: View {
    let module: Module

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: module.systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(
                    width: 36,
                    height: 36
                )
                .background(
                    Color.accentColor.opacity(0.12),
                    in: RoundedRectangle(
                        cornerRadius: 10,
                        style: .continuous
                    )
                )

            VStack(
                alignment: .leading,
                spacing: 3
            ) {
                Text(module.title)
                    .font(.headline)

                Text(module.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Text("\(module.examples.count)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

/// The list of examples inside a single topic.
struct ModuleDetailView: View {
    let module: Module

    var body: some View {
        List {
            ForEach(module.examples) { example in
                NavigationLink(value: example) {
                    VStack(
                        alignment: .leading,
                        spacing: 3
                    ) {
                        Text(example.id)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)

                        Text(example.title)
                            .font(.headline)

                        Text(example.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .navigationTitle(module.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    RootView()
}
