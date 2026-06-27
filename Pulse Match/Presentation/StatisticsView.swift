import SwiftUI

struct StatisticsView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.theme) private var theme

    private var stats: LifetimeStats { store.profile.stats }

    private var colorData: [BarChartDatum] {
        PulseColor.allCases.map { color in
            BarChartDatum(
                id: "\(color.rawValue)",
                label: shortName(color),
                value: Double(stats.matchesByColor[color.rawValue] ?? 0),
                color: theme.color(for: color))
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.spacingM) {
                grid
                accuracyPanel
                colorPanel
                timePanel
            }
            .padding(Tokens.spacingM)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var grid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Tokens.spacingS), GridItem(.flexible(), spacing: Tokens.spacingS)], spacing: Tokens.spacingS) {
            statTile("Total Runs", "\(stats.totalRuns)", "flag.checkered")
            statTile("Total Taps", "\(stats.totalTaps)", "hand.tap.fill")
            statTile("Matches", "\(stats.totalMatches)", "circle.hexagongrid.fill")
            statTile("Best Streak", "x\(stats.bestStreakEver)", "flame.fill")
            statTile("Longest Run", String(format: "%.0fs", stats.longestRun), "timer")
            statTile("Best Score", "\(stats.bestScoreEver)", "bolt.fill")
        }
    }

    private func statTile(_ title: String, _ value: String, _ glyph: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: glyph)
                .font(.heading(16))
                .foregroundStyle(theme.accent)
            Text(value)
                .font(.numeric(22))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title.uppercased())
                .font(.body(10))
                .tracking(1)
                .foregroundStyle(Tokens.textFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.spacingM)
        .panelBackground(theme)
    }

    private var accuracyPanel: some View {
        NeonPanel(theme: theme) {
            HStack(spacing: Tokens.spacingM) {
                RingGauge(value: stats.accuracy, theme: theme, label: "accuracy", detail: "\(Int(stats.accuracy * 100))%")
                    .frame(width: 90, height: 90)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Lifetime Accuracy")
                        .font(.heading(16))
                        .foregroundStyle(.white)
                    Text("\(stats.totalCorrect) correct of \(stats.totalTaps) taps")
                        .font(.body(13))
                        .foregroundStyle(Tokens.textSecondary)
                }
                Spacer()
            }
        }
    }

    private var colorPanel: some View {
        NeonPanel(theme: theme) {
            VStack(alignment: .leading, spacing: Tokens.spacingS) {
                Text("Matches By Color")
                    .font(.heading(16))
                    .foregroundStyle(.white)
                if stats.totalMatches == 0 {
                    Text("No matches recorded yet.")
                        .font(.body(13))
                        .foregroundStyle(Tokens.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, Tokens.spacingM)
                } else {
                    NeonBarChart(data: colorData, theme: theme)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var timePanel: some View {
        NeonPanel(theme: theme) {
            HStack {
                Image(systemName: "hourglass")
                    .font(.heading(20))
                    .foregroundStyle(theme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Time Played")
                        .font(.heading(16))
                        .foregroundStyle(.white)
                    Text(timePlayed)
                        .font(.body(13))
                        .foregroundStyle(Tokens.textSecondary)
                }
                Spacer()
            }
        }
    }

    private var timePlayed: String {
        let total = Int(stats.timePlayed)
        let minutes = total / 60
        let seconds = total % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s across \(stats.totalRuns) runs"
        }
        return "\(seconds)s across \(stats.totalRuns) runs"
    }

    private func shortName(_ color: PulseColor) -> String {
        switch color {
        case .red: return "Red"
        case .blue: return "Blue"
        case .green: return "Grn"
        case .yellow: return "Ylw"
        }
    }
}
