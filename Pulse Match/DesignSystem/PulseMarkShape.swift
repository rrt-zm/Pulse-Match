import SwiftUI

struct PulseMarkShape: Shape {
    var shape: PulseShape
    var useShapes: Bool

    func path(in rect: CGRect) -> Path {
        guard useShapes else { return Path(ellipseIn: rect) }
        var path = Path()
        switch shape {
        case .circle:
            path.addEllipse(in: rect)
        case .triangle:
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        case .square:
            let inset = rect.insetBy(dx: rect.width * 0.04, dy: rect.height * 0.04)
            path.addRoundedRect(in: inset, cornerSize: CGSize(width: rect.width * 0.18, height: rect.width * 0.18))
        case .diamond:
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            path.closeSubpath()
        }
        return path
    }
}

struct PulseGlyph: View {
    var color: PulseColor
    var theme: ResolvedTheme
    var useShapes: Bool
    var size: CGFloat

    var body: some View {
        let tint = theme.color(for: color)
        PulseMarkShape(shape: color.shape, useShapes: useShapes)
            .fill(
                RadialGradient(colors: [Color.white.opacity(0.9), tint], center: .center, startRadius: 0, endRadius: size * 0.6)
            )
            .overlay(
                PulseMarkShape(shape: color.shape, useShapes: useShapes)
                    .stroke(Color.white.opacity(0.8), lineWidth: 1)
            )
            .frame(width: size, height: size)
            .neonGlow(tint, radius: size * 0.4)
    }
}
