import SwiftUI

/// Manual search field, for teaching purposes: a real app would use
/// `.searchable`.
///
/// The typed text lives in `@State` here and reaches the model only on submit,
/// on clear, or after a 300 ms debounce. That is the whole trick of the
/// example: a keystroke changes nothing the grid can observe, so it redraws
/// this bar and nothing else.
///
/// Passing `model` (a reference) creates no dependency — a dependency is only
/// created by *reading* an `@Observable` property inside `body`, and this body
/// reads none. `query` is touched inside `commit()`, which runs from a
/// callback, not from `body`.
struct SearchBar: View {
    let model: DiscoverViewModel

    @State private var text = ""
    @State private var debounceTask: Task<Void, Never>?
    @FocusState private var isEditing: Bool

    var body: some View {
        let _ = Self._printChanges()

        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search audio and films", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isEditing)
                .onSubmit(commit)
                .onChange(of: text) { _, _ in scheduleCommit() }

            if !text.isEmpty {
                Button {
                    text = ""
                    commit()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color(.secondarySystemBackground), in: Capsule())
        .changePulse("Search bar")
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()

                Button {
                    isEditing = false
                } label: {
                    Label(
                        "Hide keyboard",
                        systemImage: "keyboard.chevron.compact.down"
                    )
                }
            }
        }
    }

    /// Cancels any pending debounce and commits immediately. The guard keeps a
    /// submit right after a debounce from reloading the same query twice.
    private func commit() {
        debounceTask?.cancel()
        guard text != model.query else { return }
        model.setQuery(text)
    }

    private func scheduleCommit() {
        debounceTask?.cancel()
        debounceTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            commit()
        }
    }
}
