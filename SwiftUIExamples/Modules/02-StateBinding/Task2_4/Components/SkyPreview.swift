import SwiftUI

/// A night-landscape preview of the stored brightness: the sun sets as the
/// value drops, stars come out, the valley goes dark.
///
/// `level` arrives already normalised (`0…1`) — the scene is a projection of
/// the model, not a second source of truth.
struct SkyPreview: View {
    let level: Double

    private static let stars = makeStars()

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let horizon = size.height * 0.64
            let night = max(0, 1 - 2 * level)
            let dusk = 1 - abs(2 * level - 1)
            let sunColor = Color(
                hue: 0.10 - 0.035 * level,
                saturation: 0.92 - 0.78 * level,
                brightness: 1
            )
            let sunSize = size.height * 0.15
            let sunTop = size.height * 0.26
            // Eased descent: the sun stays high through the mid range and only
            // dives behind the mountains near the bottom, instead of spending
            // half the track behind the control dock.
            let sunRest = horizon + sunSize * 0.6
            let sunCenter = CGPoint(
                x: size.width * 0.72,
                y: sunRest - (sunRest - sunTop) * pow(level, 0.6)
            )

            ZStack(alignment: .topLeading) {
                sky(dusk: dusk, night: night)

                horizonGlow(
                    size: size,
                    horizon: horizon,
                    color: sunColor,
                    intensity: dusk * 0.7
                )

                starLayer(
                    size: size,
                    horizon: horizon,
                    alpha: pow(max(0, 1 - 1.6 * level), 2)
                )

                moon(size: size, alpha: night)
                sun(center: sunCenter, diameter: sunSize, color: sunColor, glow: 0.3 + 0.6 * level)
                mountains(size: size, horizon: horizon)
            }
            .animation(.easeOut(duration: 0.15), value: level)
        }
        .accessibilityLabel("Brightness preview")
    }
}

// MARK: - Layers

private extension SkyPreview {
    /// Day is the base layer; dusk and night fade in over it, so the weights
    /// (0 → 1 → 0) cross-fade instead of dimming.
    func sky(dusk: Double, night: Double) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.30, green: 0.60, blue: 0.95),
                    Color(red: 0.55, green: 0.79, blue: 0.99),
                    Color(red: 0.82, green: 0.92, blue: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            LinearGradient(
                colors: [
                    Color(red: 0.20, green: 0.24, blue: 0.50),
                    Color(red: 0.60, green: 0.36, blue: 0.50),
                    Color(red: 0.98, green: 0.62, blue: 0.36)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .opacity(dusk)

            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.04, blue: 0.11),
                    Color(red: 0.05, green: 0.08, blue: 0.19),
                    Color(red: 0.11, green: 0.15, blue: 0.29)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .opacity(night)
        }
    }

    func horizonGlow(size: CGSize, horizon: CGFloat, color: Color, intensity: Double) -> some View {
        LinearGradient(
            colors: [.clear, color.opacity(0.55), .clear],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(width: size.width, height: size.height * 0.34)
        .position(x: size.width * 0.72, y: horizon - size.height * 0.02)
        .opacity(intensity)
        .blur(radius: 18)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    func starLayer(size: CGSize, horizon: CGFloat, alpha: Double) -> some View {
        if alpha > 0.01 {
            ZStack(alignment: .topLeading) {
                ForEach(Self.stars.indices, id: \.self) { index in
                    let star = Self.stars[index]
                    Circle()
                        .fill(.white)
                        .frame(width: star.radius * 2, height: star.radius * 2)
                        .position(x: star.x * size.width, y: star.y * horizon)
                        .opacity(0.55 + 0.45 * star.brightness)
                }
            }
            .opacity(alpha)
            .allowsHitTesting(false)
        }
    }

    func moon(size: CGSize, alpha: Double) -> some View {
        Circle()
            .fill(Color.white.opacity(0.92))
            .frame(width: size.height * 0.095, height: size.height * 0.095)
            .shadow(color: .white.opacity(0.5), radius: 8)
            .position(x: size.width * 0.24, y: size.height * 0.26)
            .opacity(alpha)
    }

    func sun(center: CGPoint, diameter: CGFloat, color: Color, glow: Double) -> some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.45))
                .frame(width: diameter * 3.4, height: diameter * 3.4)
                .blur(radius: diameter * 0.9)
                .opacity(glow)

            Circle()
                .fill(color)
                .frame(width: diameter, height: diameter)
                .shadow(color: color.opacity(0.85), radius: diameter * 0.55)
        }
        .position(center)
        .allowsHitTesting(false)
    }

    func mountains(size: CGSize, horizon: CGFloat) -> some View {
        ZStack {
            ridge(
                size: size,
                crest: [
                    (0.00, 0.02), (0.16, -0.16), (0.34, 0.01), (0.56, -0.24),
                    (0.74, -0.02), (0.88, -0.13), (1.00, 0.00)
                ],
                horizon: horizon
            )
            .fill(blend((0.10, 0.13, 0.24), (0.38, 0.47, 0.57), level))

            ridge(
                size: size,
                crest: [
                    (0.00, 0.08), (0.12, 0.00), (0.30, 0.09), (0.48, -0.06),
                    (0.66, 0.07), (0.84, -0.02), (1.00, 0.06)
                ],
                horizon: horizon + size.height * 0.1
            )
            .fill(blend((0.04, 0.06, 0.13), (0.22, 0.30, 0.35), level))
        }
    }

    /// A closed silhouette from a normalised crest line, dropped to the bottom.
    func ridge(size: CGSize, crest: [(CGFloat, CGFloat)], horizon: CGFloat) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: size.height))
            path.addLine(to: CGPoint(x: 0, y: horizon + crest[0].1 * size.height))

            for point in crest.dropFirst() {
                path.addLine(to: CGPoint(x: point.0 * size.width, y: horizon + point.1 * size.height))
            }

            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.closeSubpath()
        }
    }
}

// MARK: - Helpers

private extension SkyPreview {
    struct Star {
        let x: Double
        let y: Double
        let radius: Double
        let brightness: Double
    }

    /// Fixed star field: a seeded generator, because `Double.random` in `body`
    /// would reshuffle the sky on every re-render.
    static func makeStars() -> [Star] {
        var state: UInt64 = 0x2545_F491_4F6C_DD1D

        func next() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(state >> 11) / Double(1 << 53)
        }

        return (0..<46).map { _ in
            Star(x: next(), y: 0.12 + next() * 0.5, radius: 0.5 + next() * 1.1, brightness: next())
        }
    }

    func blend(_ night: (Double, Double, Double), _ day: (Double, Double, Double), _ t: Double) -> Color {
        Color(
            red: night.0 + (day.0 - night.0) * t,
            green: night.1 + (day.1 - night.1) * t,
            blue: night.2 + (day.2 - night.2) * t
        )
    }
}
