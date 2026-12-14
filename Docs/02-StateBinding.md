# Module 02 — State & Binding

Module on state, observation, and bindings.

**What this module drills.** `@State` is per-node, not per-struct; the iOS 17 `@Observable` macro
replaces `ObservableObject` + `@StateObject`/`@ObservedObject`; bindings are getter/setter wrappers;
and update granularity is decided by *which body reads which property*.

## Tasks

| # | Task | What it drills | Status |
|---|------|----------------|--------|
| 2.1 | Wizard keeping drafts | `@State` initial value applies only on node creation | ✅ scaffold |
| 2.2 | Chat thread granularity | `@Observable` fine-grained updates for free | ✅ scaffold |
| 2.3 | Shared session | `@Observable` plain property vs `ObservableObject`'s coarse `@Published` | ✅ scaffold |
| 2.4 | Brightness control | `Binding(get:set:)` for `Int` ⇄ `Double` / `String`, clamping, buffer on commit | ✅ scaffold |
| 2.5 | Discover search | Keep typing local; commit on debounce/submit | ✅ scaffold |

## Key ideas

- The `State(initialValue:)` you pass is used **only the first time the node is created**.
- With `@Observable`, reading a property inside a view's `body` creates the dependency; a parent that
  reads the property collapses the granularity of the whole subtree.
- `@Observable` models need `@Bindable`/`Bindable(_:)` to get `$model.property` syntax.
