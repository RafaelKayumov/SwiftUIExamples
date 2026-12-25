import SwiftUI

/// A type-erased modification an example contributes to the container's host
/// view (its page scroll). Carried upward from the example content to
/// `ExampleContainer` through `containerHostModifier(_:)`.
struct ContainerHostModifier: Equatable {
    private let id: UUID
    let apply: (AnyView) -> AnyView

    init<M: ViewModifier>(_ modifier: M) {
        self.id = UUID()
        self.apply = { content in
            AnyView(content.modifier(modifier))
        }
    }

    init(apply: @escaping (AnyView) -> AnyView) {
        self.id = UUID()
        self.apply = apply
    }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }
}

/// Preference channel for `ContainerHostModifier`s.
struct ContainerHostModifierKey: PreferenceKey {
    static let defaultValue: ContainerHostModifier? = nil

    static func reduce(
        value: inout ContainerHostModifier?,
        nextValue: () -> ContainerHostModifier?
    ) {
        value = nextValue() ?? value
    }
}

extension View {
    /// Declares a modification of the container's host view (e.g. an overlay
    /// pinned above the page scroll) from inside the example content.
    func containerHostModifier<Modified: View>(
        @ViewBuilder _ modify: @escaping (AnyView) -> Modified
    ) -> some View {
        preference(
            key: ContainerHostModifierKey.self,
            value: ContainerHostModifier { content in
                AnyView(modify(content))
            }
        )
    }

    /// Declares a concrete `ViewModifier` to apply to the container's host.
    func containerHostModifier<M: ViewModifier>(_ modifier: M) -> some View {
        preference(
            key: ContainerHostModifierKey.self,
            value: ContainerHostModifier(modifier)
        )
    }
}
