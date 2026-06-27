import SwiftUI

enum PulsePath {
    static func make(shape: PulseShape, center: CGPoint, radius: CGFloat, useShapes: Bool) -> Path {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        return PulseMarkShape(shape: useShapes ? shape : .circle, useShapes: useShapes).path(in: rect)
    }
}

struct GameFieldView: View {
    var engine: GameEngine
    var theme: ResolvedTheme
    var useShapes: Bool
    var reducedMotion: Bool

    var body: some View {
        Canvas { context, _ in
            drawFakeCores(&context)
            drawPulses(&context)
            drawCore(&context)
            drawBursts(&context)
            drawFloatingScores(&context)
        }
        .allowsHitTesting(false)
    }

    private func drawPulses(_ context: inout GraphicsContext) {
        let core = engine.coreCenter
        for pulse in engine.pulses {
            let tint = theme.color(for: pulse.color)
            let trailStart = CGPoint(
                x: pulse.origin.x - pulse.unit.x * engine.pulseRadius * 3.2,
                y: pulse.origin.y - pulse.unit.y * engine.pulseRadius * 3.2)
            var trail = Path()
            trail.move(to: trailStart)
            trail.addLine(to: pulse.origin)
            context.stroke(trail, with: .color(tint.opacity(0.28 + 0.3 * pulse.progress)), style: StrokeStyle(lineWidth: engine.pulseRadius * 0.9, lineCap: .round))

            let radius = engine.pulseRadius * (1 + 0.12 * sin(pulse.wobblePhase + engine.corePulsePhase * 4))
            let path = PulsePath.make(shape: pulse.color.shape, center: pulse.origin, radius: radius, useShapes: useShapes)

            var glow = context
            glow.addFilter(.shadow(color: tint.opacity(0.8), radius: 8))
            glow.fill(path, with: .radialGradient(
                Gradient(colors: [.white, tint]),
                center: pulse.origin,
                startRadius: 0,
                endRadius: radius))
            glow.stroke(path, with: .color(.white.opacity(0.85)), lineWidth: 1)

            if pulse.requiresChameleonShimmer {
                let ring = PulsePath.make(shape: pulse.color.shape, center: pulse.origin, radius: radius * 1.5, useShapes: useShapes)
                context.stroke(ring, with: .color(.white.opacity(0.5 + 0.4 * sin(engine.corePulsePhase * 8))), lineWidth: 1.5)
            }
            _ = core
        }
    }

    private func drawCore(_ context: inout GraphicsContext) {
        let center = engine.coreCenter
        let beat = reducedMotion ? 0.55 : (0.5 + 0.5 * sin(engine.corePulsePhase * 3.0))
        let baseRadius = engine.coreRadius * (0.92 + 0.12 * beat)
        let colors = engine.core.displayColors

        let auraRadius = baseRadius * (1.9 + 0.3 * beat)
        let aura = Path(ellipseIn: CGRect(x: center.x - auraRadius, y: center.y - auraRadius, width: auraRadius * 2, height: auraRadius * 2))
        context.fill(aura, with: .radialGradient(
            Gradient(colors: [theme.coreGlow.opacity(0.28), .clear]),
            center: center,
            startRadius: baseRadius,
            endRadius: auraRadius))

        if engine.shiftFlash > 0.01 {
            let flashRadius = baseRadius * (2 + Double(1 - engine.shiftFlash) * 2)
            let flash = Path(ellipseIn: CGRect(x: center.x - flashRadius, y: center.y - flashRadius, width: flashRadius * 2, height: flashRadius * 2))
            context.stroke(flash, with: .color(theme.color(for: engine.core.color).opacity(engine.shiftFlash * 0.7)), lineWidth: 3)
        }

        if colors.count == 1 {
            drawCoreLobe(&context, center: center, radius: baseRadius, color: colors[0])
        } else {
            let offset = baseRadius * 0.5
            drawCoreLobe(&context, center: CGPoint(x: center.x - offset, y: center.y), radius: baseRadius * 0.72, color: colors[0])
            drawCoreLobe(&context, center: CGPoint(x: center.x + offset, y: center.y), radius: baseRadius * 0.72, color: colors[1])
        }

        let ringRadius = baseRadius * 1.25
        let ring = Path(ellipseIn: CGRect(x: center.x - ringRadius, y: center.y - ringRadius, width: ringRadius * 2, height: ringRadius * 2))
        context.stroke(ring, with: .color(.white.opacity(0.4)), lineWidth: 2)

        if engine.core.inverted {
            let dashRadius = baseRadius * 1.5
            let dashRect = CGRect(x: center.x - dashRadius, y: center.y - dashRadius, width: dashRadius * 2, height: dashRadius * 2)
            let dashPath = Path(ellipseIn: dashRect)
            context.stroke(dashPath, with: .color(theme.accent.opacity(0.85)), style: StrokeStyle(lineWidth: 2, dash: [6, 8], dashPhase: engine.corePulsePhase * 20))
        }

        if engine.core.isTelegraphing {
            let telRadius = baseRadius * 1.6
            let tel = Path(ellipseIn: CGRect(x: center.x - telRadius, y: center.y - telRadius, width: telRadius * 2, height: telRadius * 2))
            let pulse = 0.4 + 0.4 * sin(engine.corePulsePhase * 14)
            context.stroke(tel, with: .color(theme.color(for: engine.core.nextColor).opacity(pulse)), lineWidth: 2.5)
        }
    }

    private func drawCoreLobe(_ context: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: PulseColor) {
        let tint = theme.color(for: color)
        let path = PulsePath.make(shape: color.shape, center: center, radius: radius, useShapes: useShapes)
        var glow = context
        glow.addFilter(.shadow(color: tint.opacity(0.9), radius: 18))
        glow.fill(path, with: .radialGradient(
            Gradient(colors: [.white, tint, tint.opacity(0.7)]),
            center: center,
            startRadius: 0,
            endRadius: radius))
        context.stroke(path, with: .color(.white.opacity(0.6)), lineWidth: 1.5)
    }

    private func drawFakeCores(_ context: inout GraphicsContext) {
        for fake in engine.fakeCores {
            let drift = reducedMotion ? 0 : sin(fake.driftPhase) * 6
            let center = CGPoint(x: fake.position.x + drift, y: fake.position.y + cos(fake.driftPhase * 0.8) * 6)
            let tint = theme.color(for: fake.color)
            let radius = engine.coreRadius * 0.55
            let path = PulsePath.make(shape: fake.color.shape, center: center, radius: radius, useShapes: useShapes)
            context.fill(path, with: .radialGradient(
                Gradient(colors: [tint.opacity(0.7), tint.opacity(0.1)]),
                center: center,
                startRadius: 0,
                endRadius: radius))
            let ringRect = CGRect(x: center.x - radius * 1.3, y: center.y - radius * 1.3, width: radius * 2.6, height: radius * 2.6)
            context.stroke(Path(ellipseIn: ringRect), with: .color(tint.opacity(0.4)), style: StrokeStyle(lineWidth: 1.5, dash: [4, 6]))
        }
    }

    private func drawBursts(_ context: inout GraphicsContext) {
        for burst in engine.bursts {
            let age = (engine.elapsed - burst.born) / 0.55
            guard age >= 0 && age <= 1 else { continue }
            let tint = burst.isFail ? theme.red : theme.color(for: burst.color)
            let radius = burst.radius * (1 + age * 3.5)
            let rect = CGRect(x: burst.position.x - radius, y: burst.position.y - radius, width: radius * 2, height: radius * 2)
            context.stroke(Path(ellipseIn: rect), with: .color(tint.opacity(1 - age)), lineWidth: 3 * (1 - age))
            if !burst.isFail {
                drawSparks(&context, center: burst.position, age: age, tint: tint, base: burst.radius)
            }
        }
    }

    private func drawSparks(_ context: inout GraphicsContext, center: CGPoint, age: Double, tint: Color, base: CGFloat) {
        let count = 6
        for index in 0..<count {
            let angle = Double(index) / Double(count) * 2 * Double.pi
            let distance = base * (1 + age * 4)
            let point = CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance)
            let size = base * 0.4 * (1 - age)
            let rect = CGRect(x: point.x - size, y: point.y - size, width: size * 2, height: size * 2)
            context.fill(Path(ellipseIn: rect), with: .color(tint.opacity(1 - age)))
        }
    }

    private func drawFloatingScores(_ context: inout GraphicsContext) {
        for floating in engine.floatingScores {
            let age = (engine.elapsed - floating.born) / 0.85
            guard age >= 0 && age <= 1 else { continue }
            let y = floating.position.y - CGFloat(age) * 40
            let text = Text("+\(floating.value)")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(theme.color(for: floating.color))
            var resolved = context.resolve(text)
            resolved.shading = .color(theme.color(for: floating.color).opacity(1 - age))
            context.draw(resolved, at: CGPoint(x: floating.position.x, y: y))
        }
    }
}
