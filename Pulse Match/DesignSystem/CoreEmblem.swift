import SwiftUI

struct CoreEmblem: View {
    var theme: ResolvedTheme
    var colors: [PulseColor]
    var useShapes: Bool
    var animated: Bool = true
    var size: CGFloat = 120

    var body: some View {
        TimelineView(.animation(minimumInterval: animated ? 1.0 / 50.0 : 1)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            let beat = animated ? (0.5 + 0.5 * sin(time * 2.4)) : 0.6
            content(beat: beat)
        }
    }

    @ViewBuilder
    private func content(beat: Double) -> some View {
        let primary = colors.first ?? .red
        let tint = theme.color(for: primary)
        ZStack {
            Circle()
                .fill(theme.coreGlow.opacity(0.18 + 0.12 * beat))
                .frame(width: size * (1.5 + 0.2 * beat))
                .blur(radius: 24)

            ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                lobe(color: color, index: index, count: colors.count, beat: beat)
            }

            Circle()
                .stroke(Color.white.opacity(0.5), lineWidth: 2)
                .frame(width: size * (0.78 + 0.06 * beat))

            Circle()
                .fill(Color.white.opacity(0.85))
                .frame(width: size * 0.12)
                .neonGlow(.white, radius: 8)
        }
        .frame(width: size * 1.6, height: size * 1.6)
        .animation(.easeInOut(duration: 0.3), value: colors)
        .shadow(color: tint.opacity(0.4), radius: 18)
    }

    @ViewBuilder
    private func lobe(color: PulseColor, index: Int, count: Int, beat: Double) -> some View {
        let tint = theme.color(for: color)
        let diameter = size * (0.9 + 0.08 * beat)
        let shape = PulseMarkShape(shape: color.shape, useShapes: useShapes)
        if count == 1 {
            shape
                .fill(RadialGradient(colors: [.white.opacity(0.95), tint, tint.opacity(0.6)], center: .center, startRadius: 0, endRadius: diameter * 0.55))
                .frame(width: diameter, height: diameter)
                .neonGlow(tint, radius: 16)
        } else {
            shape
                .fill(RadialGradient(colors: [.white.opacity(0.95), tint], center: .center, startRadius: 0, endRadius: diameter * 0.4))
                .frame(width: diameter * 0.62, height: diameter * 0.62)
                .offset(x: index == 0 ? -diameter * 0.22 : diameter * 0.22)
                .neonGlow(tint, radius: 12)
        }
    }
}

struct PulseLoader: View {
    var theme: ResolvedTheme

    var body: some View {
        TimelineView(.animation) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: 10) {
                ForEach(0..<4) { index in
                    let phase = sin(time * 3 - Double(index) * 0.5)
                    Circle()
                        .fill(theme.accent)
                        .frame(width: 12, height: 12)
                        .scaleEffect(0.6 + 0.4 * (phase * 0.5 + 0.5))
                        .opacity(0.4 + 0.6 * (phase * 0.5 + 0.5))
                        .neonGlow(theme.accent, radius: 6)
                }
            }
        }
    }
}
