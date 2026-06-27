import SwiftUI

struct NeonBackground: View {
    var theme: ResolvedTheme
    var animated: Bool = true
    var intensity: Double = 1

    var body: some View {
        ZStack {
            theme.backgroundGradient
                .ignoresSafeArea()

            if animated {
                TimelineView(.animation(minimumInterval: 1.0 / 40.0)) { context in
                    let time = context.date.timeIntervalSinceReferenceDate
                    Canvas { canvas, size in
                        drawGrid(canvas: &canvas, size: size, time: time)
                        drawMotes(canvas: &canvas, size: size, time: time)
                    }
                    .ignoresSafeArea()
                }
            } else {
                Canvas { canvas, size in
                    drawGrid(canvas: &canvas, size: size, time: 0)
                }
                .ignoresSafeArea()
            }

            RadialGradient(
                colors: [.clear, theme.backgroundBottom.opacity(0.55)],
                center: .center,
                startRadius: 120,
                endRadius: 520)
                .ignoresSafeArea()
                .blendMode(.multiply)
        }
    }

    private func drawGrid(canvas: inout GraphicsContext, size: CGSize, time: Double) {
        let horizon = size.height * 0.52
        let lineColor = theme.grid.opacity(0.35 * intensity)
        var horizontal = Path()
        let rows = 16
        let scroll = animated ? (time * 0.35).truncatingRemainder(dividingBy: 1) : 0
        for index in 0...rows {
            let t = (Double(index) + scroll) / Double(rows)
            let y = horizon + (size.height - horizon) * t * t
            horizontal.move(to: CGPoint(x: 0, y: y))
            horizontal.addLine(to: CGPoint(x: size.width, y: y))
        }
        canvas.stroke(horizontal, with: .color(lineColor), lineWidth: 1)

        var vertical = Path()
        let columns = 12
        for index in 0...columns {
            let t = Double(index) / Double(columns)
            let topX = size.width * (0.5 + (t - 0.5) * 0.12)
            let bottomX = size.width * t
            vertical.move(to: CGPoint(x: topX, y: horizon))
            vertical.addLine(to: CGPoint(x: bottomX, y: size.height))
        }
        canvas.stroke(vertical, with: .color(lineColor.opacity(0.7)), lineWidth: 1)

        let glowRect = CGRect(x: 0, y: horizon - 2, width: size.width, height: 3)
        canvas.fill(Path(glowRect), with: .color(theme.accent.opacity(0.5 * intensity)))
    }

    private func drawMotes(canvas: inout GraphicsContext, size: CGSize, time: Double) {
        let count = 26
        for index in 0..<count {
            let seed = Double(index)
            let baseX = (sin(seed * 12.9898) * 43758.5453).truncatingRemainder(dividingBy: 1)
            let x = abs(baseX) * size.width
            let speed = 8 + abs(sin(seed)) * 18
            let y = size.height - (time * speed + seed * 60).truncatingRemainder(dividingBy: size.height)
            let radius = 1 + abs(sin(seed * 3)) * 2.2
            let alpha = 0.15 + abs(sin(time * 0.6 + seed)) * 0.25
            let rect = CGRect(x: x, y: y, width: radius, height: radius)
            canvas.fill(Path(ellipseIn: rect), with: .color(theme.trail.opacity(alpha * intensity)))
        }
    }
}
