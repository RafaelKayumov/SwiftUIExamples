import SwiftUI

/// Demo root for Task 4.3: owns both toast services, injects them through the
/// environment and applies the overlay shared by the screens below.
struct Task4_3Showcase: View {
    enum Variant: String, CaseIterable {
        case modern = "iOS 17"
        case legacy = "Legacy"

        var wiring: String {
            switch self {
            case .modern: ".environment(center) → @Environment(ToastCenter.self)"
            case .legacy: ".environmentObject(center) → @EnvironmentObject"
            }
        }
    }

    @State private var variant: Variant = .modern
    @State private var screen: DemoScreen = .home
    @State private var showsSheet = false

    @State private var center = ToastCenter()
    @StateObject private var legacyCenter = ToastCenterLegacy()

    var body: some View {
        let _ = Self._printChanges()
        VStack(alignment: .leading, spacing: 12) {
            SegmentedControl(
                selection: $variant,
                accessibilityLabel: "Implementation",
                style: .pills
            )

            Text(variant.wiring)
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)

            SegmentedControl(
                selection: $screen,
                accessibilityLabel: "Screen",
                style: .pills
            )

            plate
        }
        .sheet(isPresented: $showsSheet) {
            sheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .environment(center)
        .environmentObject(legacyCenter)
    }

    /// The screen plate and the one overlay both screens share.
    private var plate: some View {
        Group {
            switch variant {
            case .modern:
                ModernToastScreen(screen: screen) { showsSheet = true }
            case .legacy:
                LegacyToastScreen(screen: screen) { showsSheet = true }
            }
        }
        .overlay(alignment: .top) {
            switch variant {
            case .modern: ToastOverlay()
            case .legacy: LegacyToastOverlay()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var sheet: some View {
        switch variant {
        case .modern: ModernToastSheet()
        case .legacy: LegacyToastSheet()
        }
    }
}
