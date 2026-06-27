import SwiftUI

struct BarChartDatum: Identifiable {
    var id: String
    var label: String
    var value: Double
    var color: Color
}

struct NeonBarChart: View {
    var data: [BarChartDatum]
    var theme: ResolvedTheme
    var height: CGFloat = 150

    private var maxValue: Double {
        max(1, data.map(\.value).max() ?? 1)
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: Tokens.spacingS) {
            ForEach(data) { datum in
                VStack(spacing: 8) {
                    ZStack(alignment: .bottom) {
                        Capsule()
                            .fill(Color.white.opacity(0.05))
                            .frame(width: 26)
                        Capsule()
                            .fill(LinearGradient(colors: [datum.color, datum.color.opacity(0.4)], startPoint: .top, endPoint: .bottom))
                            .frame(width: 26, height: max(4, CGFloat(datum.value / maxValue) * height))
                            .neonGlow(datum.color, radius: 6)
                    }
                    .frame(height: height, alignment: .bottom)
                    Text(datum.label)
                        .font(.body(11))
                        .foregroundStyle(Tokens.textSecondary)
                    Text(shortValue(datum.value))
                        .font(.numeric(12))
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private func shortValue(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.1fk", value / 1000)
        }
        return "\(Int(value))"
    }
}

struct RingGauge: View {
    var value: Double
    var theme: ResolvedTheme
    var label: String
    var detail: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 10)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, value)))
                .stroke(
                    AngularGradient(colors: [theme.accent, theme.coreGlow, theme.accent], center: .center),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .neonGlow(theme.accent, radius: 8)
            VStack(spacing: 2) {
                Text(detail)
                    .font(.numeric(22))
                    .foregroundStyle(.white)
                Text(label)
                    .font(.body(11))
                    .foregroundStyle(Tokens.textSecondary)
            }
        }
    }
}
