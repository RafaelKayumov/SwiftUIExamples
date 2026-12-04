# SwiftUI Examples

A catalog of small, self-contained SwiftUI examples that drill one concept each —
identity, state & observation, layout, the environment, animations, and custom layout.

Every example is a screen in the app, presented through a shared `ExampleContainer`
that adds a short description and, where relevant, a **Solution / Anti-pattern** switcher
to compare the correct approach against a common mistake.

## Requirements

- Xcode 16 or later
- iOS 18.0+
- Swift 5 language mode

## Run

1. Open `SwiftUIExamples.xcodeproj`.
2. Select an iPhone simulator.
3. Run (⌘R).

Every example also carries its own `#Preview`.

## Structure

```
SwiftUIExamples/                 # source, auto-synchronized into the app target
├── App/                         # @main entry + home screen (NavigationStack)
├── Catalog/                     # Example/Module registry + ExampleContainer
├── Assets.xcassets/
└── Modules/                     # one folder per topic, one file per example
```

Navigation is value-based: a single `NavigationStack` (home → topic → example), driven by
`NavigationLink(value:)` + `.navigationDestination(for:)` — no `AnyView`, no tab bar.

## Adding an example

1. Create `Modules/<NN>-<Topic>/Task<X>_<Y>_<Name>.swift` with the component,
   a `Task<X>_<Y>Demo` screen, and a `#Preview`.
2. Wrap the demo in `ExampleContainer` (title + description, optional anti-pattern branch).
3. Add the example's `Example` entry in `Catalog/Catalog.swift`, plus a `case` in
   `ExampleDetailView` that returns its `Demo` screen.

The source folder is synchronized, so new `.swift` files join the target automatically.

## Notes

- Bundle id is `com.example.SwiftUIExamples` — change it before device builds or publishing.
- Some examples reuse type names (`Toast`, `MediaItem`, …); namespace or prefix them to avoid
  collisions in the single target.
