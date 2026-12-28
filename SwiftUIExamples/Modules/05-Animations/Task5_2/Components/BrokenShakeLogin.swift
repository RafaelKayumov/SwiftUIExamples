import SwiftUI

/// Anti-pattern branch for Task 5.2 — two attempts that fail to produce a
/// continuous shake.
///
/// 1. **No `animatableData`.** `BrokenShakeEffect` conforms to `Animatable`
///    but never forwards `numberOfShakes`, leaving the default
///    `EmptyAnimatableData`. Tapping "Log in" increments `shakes` and fires
///    `.animation(.default, value: shakes)`, yet SwiftUI has nothing to
///    interpolate: the field stays put (`_printChanges()` logs one render per
///    tap instead of a frame stream).
/// 2. **Bool-driven offset.** A plain `.offset(x: isNudged ? 12 : 0)` has only
///    two endpoints: each tap slides the field 12 pt aside and leaves it
///    there — a nudge, not a left → right → back shake.
struct BrokenShakeLogin: View {
    @State private var brokenPassword = ""
    @State private var brokenShakes = 0
    @State private var nudgePassword = ""
    @State private var isNudged = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            explanationBanner

            variant(
                "1 · Missing animatableData — shakes climbs, field does not move",
                note: "`BrokenShakeEffect` has no `animatableData` override, so "
                    + "it inherits `EmptyAnimatableData`. `numberOfShakes` "
                    + "jumps by 3 and `.animation(.default, value: shakes)` "
                    + "runs, but at "
                    + "whole-number shakes `sin(2πk) == 0` at both ends and "
                    + "nothing interpolates in between — `_printChanges()` "
                    + "logs one render per tap, not a stream of frames."
            ) {
                plate {
                    VStack(alignment: .leading, spacing: 12) {
                        passwordInput($brokenPassword)
                            .modifier(
                                BrokenShakeEffect(
                                    numberOfShakes: Double(brokenShakes * 3),
                                    amplitude: 10
                                )
                            )
                            .animation(.default, value: brokenShakes)

                        HStack {
                            Button("Log in") {
                                brokenShakes += 1
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            .buttonBorderShape(.capsule)

                            Spacer()

                            Text("shakes = \(brokenShakes)")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            variant(
                "2 · Bool-driven offset — one hop aside, not a shake",
                note: "A Bool only has two endpoints, so `.offset(x: isNudged "
                    + "? 12 : 0)` slides the field 12 pt right and leaves it "
                    + "displaced; the next tap slides it back. The value never "
                    + "sweeps through zero continuously — use an animatable "
                    + "value driven through `sin` instead."
            ) {
                plate {
                    VStack(alignment: .leading, spacing: 12) {
                        passwordInput($nudgePassword)
                            .offset(x: isNudged ? 12 : 0)
                            .animation(.default, value: isNudged)

                        HStack {
                            Button("Log in") {
                                isNudged.toggle()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .buttonBorderShape(.capsule)

                            Spacer()

                            Text("offset = \(isNudged ? 12 : 0) pt")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Pieces

    private var explanationBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text("Two ways the shake fails. Conforming to Animatable without "
                + "forwarding animatableData leaves the default "
                + "EmptyAnimatableData: the state changes and the animation "
                + "runs, yet nothing interpolates, so the field stays still "
                + "(1). A Bool-driven offset has only two endpoints: the whole "
                + "field hops aside and stays there instead of sweeping left "
                + "→ right → back (2).")
                .font(.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            Color.orange.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func passwordInput(_ text: Binding<String>) -> some View {
        SecureField("Password", text: text)
            .textContentType(.password)
            .textInputAutocapitalization(.never)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(
                Color(.systemBackground),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
            }
    }

    private func variant<Content: View>(
        _ title: String,
        note: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Label(title, systemImage: "exclamationmark.triangle")
                    .font(
                        .system(.caption, design: .monospaced)
                            .weight(.semibold)
                    )
                    .foregroundStyle(.orange)

                Text(LocalizedStringKey(note))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func plate<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Color(.secondarySystemBackground),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
            }
    }
}
