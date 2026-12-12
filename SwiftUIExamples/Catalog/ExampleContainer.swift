import SwiftUI

/// Reusable wrapper that presents a single example across three clearly
/// separated zones:
///
/// 1. A collapsible **description** card (task, principle, solution, use case,
///    anti-pattern) that expands into a sheet using the native zoom transition
///    (`matchedTransitionSource` + `.navigationTransition(.zoom)`).
/// 2. A **variant** switcher (Solution / Anti-pattern) when an anti-pattern
///    branch is provided.
/// 3. The **demo** content itself.
struct ExampleContainer<Solution: View, AntiPattern: View>: View {

    enum Branch: Hashable {
        case solution
        case antiPattern
    }

    /// Where the Solution / Anti-pattern switcher lives: in the card's flow
    /// above the content, or floating over it as a glass overlay — the content
    /// then runs underneath, like a screen under a translucent nav bar.
    enum VariantPickerPlacement: Equatable {
        case inline
        case overlay
    }

    private let title: String
    private let description: ExampleDescription
    private let hasAntiPattern: Bool
    private let solution: Solution
    private let antiPattern: AntiPattern
    private let contentPadding: CGFloat
    private let pickerPlacement: VariantPickerPlacement

    @State private var branch: Branch = .solution
    @State private var isDescriptionExpanded = false
    @Namespace private var descriptionNamespace
    @Namespace private var pickerNamespace

    init(
        title: String,
        description: ExampleDescription,
        contentPadding: CGFloat = 16,
        variantPicker: VariantPickerPlacement = .inline,
        @ViewBuilder solution: () -> Solution,
        @ViewBuilder antiPattern: () -> AntiPattern
    ) {
        self.title = title
        self.description = description
        self.hasAntiPattern = true
        self.contentPadding = contentPadding
        self.pickerPlacement = variantPicker
        self.solution = solution()
        self.antiPattern = antiPattern()
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            ScrollView {
                VStack(
                    alignment: .leading,
                    spacing: 20
                ) {
                    collapsedCard
                        .matchedTransitionSource(
                            id: "description",
                            in: descriptionNamespace
                        )

                    demoCard
                }
                .padding(20)
            }
            // The keyboard must leave when the page scrolls; this modifier
            // configures the scrollable container, so it lives here and covers
            // every example with a text input.
            .scrollDismissesKeyboard(.immediately)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isDescriptionExpanded) {
            ExpandedDescriptionView(description: description)
                .navigationTransition(
                    .zoom(
                        sourceID: "description",
                        in: descriptionNamespace
                    )
                )
        }
    }

    // MARK: - Description card (collapsed)

    private var collapsedCard: some View {
        VStack(
            alignment: .leading,
            spacing: 14
        ) {
            cardHeader

            DescriptionSections(description: description)
                .frame(
                    maxHeight: 240,
                    alignment: .top
                )
                .clipped()
                .overlay(alignment: .bottom) {
                    LinearGradient(
                        colors: [
                            .clear,
                            Color(.systemBackground),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 96)
                    .allowsHitTesting(false)
                }

            Button {
                isDescriptionExpanded = true
            } label: {
                HStack(spacing: 3) {
                    Text("Show more")
                    Image(systemName: "chevron.down")
                }
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(cardBackground)
        .overlay(cardBorder)
    }

    // MARK: - Demo zone

    private var demoCard: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                if hasAntiPattern, pickerPlacement == .inline {
                    variantPicker
                        .padding(12)

                    Divider()
                }

                content
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(contentPadding)
            }

            if hasAntiPattern, pickerPlacement == .overlay {
                overlayVariantPicker
            }
        }
        .background(cardBackground)
        .overlay(cardBorder)
        .clipShape(
            RoundedRectangle(
                cornerRadius: 20,
                style: .continuous
            )
        )
        .shadow(
            color: .black.opacity(0.05),
            radius: 10,
            y: 3
        )
    }

    /// A glass bar for the overlay placement: the native segmented control
    /// paints an opaque track, and the whole point here is the scene showing
    /// through the panel. Square bottom corners so it reads as a bar pinned to
    /// the top edge, not as a floating card.
    private var overlayVariantPicker: some View {
        HStack(spacing: 2) {
            segment(.solution, "Solution")
            segment(.antiPattern, "Anti-pattern")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .modifier(
            GlassSurface(
                cornerRadius: 20,
                bottomCornersSquare: true
            )
        )
        .colorScheme(.dark)
    }

    private func segment(_ value: Branch, _ title: String) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.25)) {
                branch = value
            }
        } label: {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(
                    branch == value
                        ? Color.black
                        : Color.white.opacity(0.85)
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background {
                    if branch == value {
                        Capsule()
                            .fill(.white)
                            .matchedGeometryEffect(
                                id: "variantPill",
                                in: pickerNamespace
                            )
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private var variantPicker: some View {
        Picker(
            "Variant",
            selection: $branch
        ) {
            Text("Solution").tag(Branch.solution)
            Text("Anti-pattern").tag(Branch.antiPattern)
        }
        .pickerStyle(.segmented)
    }

    @ViewBuilder
    private var content: some View {
        switch branch {
        case .solution:
            solution
        case .antiPattern:
            antiPattern
        }
    }

    // MARK: - Shared pieces

    private var cardHeader: some View {
        Label(
            "About this example",
            systemImage: "info.circle"
        )
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.secondary)
    }

    private var cardBackground: some View {
        RoundedRectangle(
            cornerRadius: 20,
            style: .continuous
        )
        .fill(Color(.systemBackground))
    }

    private var cardBorder: some View {
        RoundedRectangle(
            cornerRadius: 20,
            style: .continuous
        )
        .strokeBorder(
            Color.secondary.opacity(0.12),
            lineWidth: 1
        )
    }
}

// MARK: - Sheet description (zoom-transition destination)

struct ExpandedDescriptionView: View {
    let description: ExampleDescription
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(
            alignment: .leading,
            spacing: 0
        ) {
            HStack {
                Label(
                    "About this example",
                    systemImage: "info.circle"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .padding(.top, 6)

            Divider()

            ScrollView {
                DescriptionSections(description: description)
                    .padding(16)
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .top
        )
        .background(Color(.systemBackground))
    }
}

// MARK: - Solution-only convenience (no anti-pattern branch)

extension ExampleContainer where AntiPattern == EmptyView {
    init(
        title: String,
        description: ExampleDescription,
        contentPadding: CGFloat = 16,
        variantPicker: VariantPickerPlacement = .inline,
        @ViewBuilder solution: () -> Solution
    ) {
        self.title = title
        self.description = description
        self.hasAntiPattern = false
        self.contentPadding = contentPadding
        self.pickerPlacement = variantPicker
        self.solution = solution()
        self.antiPattern = EmptyView()
    }
}
