import SwiftUI

/// A "Welcome back" login card whose password field shakes on a wrong
/// password, plus a "Shake lab" card for the shake's parameters. `swiftui`
/// unlocks the card (the lock opens, the gradient warms to green and the
/// status line confirms); any other password locks it back and increments
/// `shakes`, which drives the field's `.animation(.default, value: shakes)`.
///
/// The variant pills switch the modifier applied to the field:
/// - **Shake** — `ShakeEffect`, whose `animatableData` is just the shake
///   count (`Double`), so only `numberOfShakes` interpolates;
/// - **Shake + tilt** — `ShakeTiltEffect`, whose
///   `AnimatablePair<CGFloat, Double>` carries amplitude and shakes together
///   and adds a ±4° rotation to the offset.
struct LoginForm: View {
    enum Variant: String, CaseIterable {
        case shake = "Shake"
        case tilt = "Shake + tilt"

        var caption: String {
            switch self {
            case .shake:
                return "ShakeEffect · animatableData: Double — only "
                    + "numberOfShakes interpolates through the sine wave."
            case .tilt:
                return "ShakeTiltEffect · AnimatablePair<CGFloat, Double> — "
                    + "amplitude and shakes interpolate together, plus a "
                    + "±4° tilt."
            }
        }
    }

    @State private var password = ""
    @State private var shakes = 0
    @State private var amplitude: CGFloat = 10
    @State private var shakesPerTap = 3
    @State private var variant: Variant = .shake
    @State private var isUnlocked = false
    @FocusState private var isPasswordFocused: Bool

    private let secret = "swiftui"

    var body: some View {
        VStack(spacing: 14) {
            loginCard
            tuningCard
        }
        .hideKeyboardToolbar($isPasswordFocused)
    }

    // MARK: - Login card

    private var loginCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            VStack(alignment: .leading, spacing: 10) {
                shakeableField
                statusLine
            }

            logInButton
        }
        .padding(18)
        .background {
            ZStack {
                LinearGradient(
                    colors: cardColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Circle()
                    .fill(.white.opacity(0.14))
                    .frame(width: 170, height: 170)
                    .blur(radius: 18)
                    .offset(x: 110, y: -100)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .colorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: isUnlocked ? "lock.open.fill" : "lock.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(
                    isUnlocked
                        ? Color(red: 0.66, green: 1, blue: 0.8)
                        : Color.white
                )
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text("Welcome back")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                Text(
                    isUnlocked
                        ? "You're signed in"
                        : "Enter your password to continue"
                )
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.72))
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var shakeableField: some View {
        switch variant {
        case .shake:
            passwordField
                .modifier(
                    ShakeEffect(
                        numberOfShakes: numberOfShakes,
                        amplitude: amplitude
                    )
                )
                .animation(.default, value: shakes)
        case .tilt:
            passwordField
                .modifier(
                    ShakeTiltEffect(
                        numberOfShakes: numberOfShakes,
                        amplitude: amplitude
                    )
                )
                .animation(.default, value: shakes)
        }
    }

    private var passwordField: some View {
        HStack(spacing: 10) {
            Image(systemName: "key.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.7))

            SecureField("Password", text: $password)
                .textContentType(.password)
                .textInputAutocapitalization(.never)
                .submitLabel(.go)
                .focused($isPasswordFocused)
                .onSubmit(logIn)
                .foregroundStyle(.white)
                .tint(.white)

            if !password.isEmpty {
                Button {
                    password = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.55))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear password")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(
            .white.opacity(0.13),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    hasError
                        ? Color(red: 1, green: 0.58, blue: 0.58)
                        : Color.white.opacity(0.22),
                    lineWidth: hasError ? 1.5 : 1
                )
        }
    }

    private var statusLine: some View {
        Label(status.text, systemImage: status.icon)
            .font(.caption.weight(.medium))
            .foregroundStyle(status.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var logInButton: some View {
        Button(action: logIn) {
            HStack(spacing: 8) {
                Text(isUnlocked ? "Unlocked" : "Log in")
                Image(systemName: isUnlocked ? "lock.open.fill" : "arrow.right")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .foregroundStyle(
                isUnlocked
                    ? Color(red: 0.08, green: 0.5, blue: 0.32)
                    : Color(red: 0.23, green: 0.23, blue: 0.78)
            )
            .background(
                .white,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tuning card

    private var tuningCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Shake lab", systemImage: "waveform.path")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(shakesPerTap) × \(Int(amplitude)) pt")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            SegmentedControl(
                selection: $variant,
                accessibilityLabel: "Shake variant",
                style: .pills
            )

            Text(variant.caption)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            Stepper(
                "Shakes per tap: \(shakesPerTap)",
                value: $shakesPerTap,
                in: 1...6
            )
            .font(.subheadline.weight(.medium))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Amplitude")
                    Spacer()
                    Text("\(Int(amplitude)) pt")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline.weight(.medium))

                Slider(value: $amplitude, in: 0...40, step: 1)
            }
        }
        .padding(14)
        .background(
            Color(.secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }

    // MARK: - State helpers

    private var numberOfShakes: Double {
        Double(shakes * shakesPerTap)
    }

    private var hasError: Bool {
        shakes > 0 && !isUnlocked
    }

    private var cardColors: [Color] {
        isUnlocked
            ? [
                Color(red: 0.12, green: 0.62, blue: 0.42),
                Color(red: 0.10, green: 0.44, blue: 0.82),
            ]
            : [
                Color(red: 0.34, green: 0.27, blue: 0.89),
                Color(red: 0.14, green: 0.46, blue: 0.94),
            ]
    }

    private var status: (text: String, icon: String, color: Color) {
        if isUnlocked {
            return (
                "Correct password — unlocked!",
                "checkmark.circle.fill",
                Color(red: 0.62, green: 1, blue: 0.75)
            )
        }
        if hasError {
            return (
                "Incorrect password — hint: \(secret)",
                "exclamationmark.triangle.fill",
                Color(red: 1, green: 0.66, blue: 0.62)
            )
        }
        return (
            "Hint: the password is \(secret)",
            "info.circle.fill",
            .white.opacity(0.75)
        )
    }

    private func logIn() {
        if password == secret {
            isPasswordFocused = false
            withAnimation(.easeInOut(duration: 0.25)) {
                isUnlocked = true
            }
        } else {
            isUnlocked = false
            shakes += 1
        }
    }
}
