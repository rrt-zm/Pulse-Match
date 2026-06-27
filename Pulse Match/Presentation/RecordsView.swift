import SwiftUI

struct RecordsView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.theme) private var theme

    private var modes: [GameMode] {
        [.endless, .daily, .practice] + GameModifier.endlessOrder.map { GameMode.challenge($0) }
    }

    private var rankedModes: [GameMode] {
        modes.filter { store.record(for: $0).runs > 0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.spacingM) {
                SectionHeader(title: "Best By Mode", theme: theme, systemImage: "trophy.fill")
                if rankedModes.isEmpty {
                    EmptyStateView(
                        glyph: "trophy",
                        title: "No records yet",
                        message: "Play a run to set your first record.",
                        theme: theme)
                } else {
                    ForEach(rankedModes) { mode in
                        recordRow(mode)
                    }
                }

                SectionHeader(title: "Recent Runs", theme: theme, systemImage: "clock.arrow.circlepath")
                    .padding(.top, Tokens.spacingS)
                if store.profile.history.isEmpty {
                    EmptyStateView(
                        glyph: "clock",
                        title: "No history",
                        message: "Your latest runs will appear here.",
                        theme: theme)
                } else {
                    ForEach(store.profile.history.prefix(15)) { run in
                        historyRow(run)
                    }
                }
            }
            .padding(Tokens.spacingM)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
        .navigationTitle("Records")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func recordRow(_ mode: GameMode) -> some View {
        let record = store.record(for: mode)
        return HStack(spacing: Tokens.spacingS) {
            Image(systemName: mode.glyph)
                .font(.heading(16))
                .foregroundStyle(theme.accent)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Tokens.panelFillStrong))
            VStack(alignment: .leading, spacing: 2) {
                Text(mode.title)
                    .font(.heading(15))
                    .foregroundStyle(.white)
                Text("\(record.runs) runs")
                    .font(.body(11))
                    .foregroundStyle(Tokens.textFaint)
            }
            Spacer()
            recordStat("\(record.bestScore)", "score")
            recordStat(String(format: "%.0fs", record.longestSurvival), "time")
            recordStat("x\(record.bestStreak)", "streak")
        }
        .padding(Tokens.spacingS)
        .panelBackground(theme)
    }

    private func recordStat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.numeric(14))
                .foregroundStyle(.white)
            Text(label)
                .font(.body(9))
                .foregroundStyle(Tokens.textFaint)
        }
        .frame(width: 50)
    }

    private func historyRow(_ run: RunResult) -> some View {
        HStack(spacing: Tokens.spacingS) {
            VStack(alignment: .leading, spacing: 2) {
                Text(run.modeTitle)
                    .font(.heading(14))
                    .foregroundStyle(.white)
                Text("\(run.matches) matches · \(Int(run.accuracy * 100))% acc")
                    .font(.body(11))
                    .foregroundStyle(Tokens.textFaint)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(run.score)")
                    .font(.numeric(16))
                    .foregroundStyle(theme.accent)
                Text(String(format: "%.0fs · x%d", run.survival, run.bestStreak))
                    .font(.body(11))
                    .foregroundStyle(Tokens.textSecondary)
            }
        }
        .padding(Tokens.spacingS)
        .panelBackground(theme)
    }
}

struct EmptyStateView: View {
    var glyph: String
    var title: String
    var message: String
    var theme: ResolvedTheme

    var body: some View {
        VStack(spacing: Tokens.spacingS) {
            Image(systemName: glyph)
                .font(.system(size: 38, weight: .regular))
                .foregroundStyle(theme.accent.opacity(0.7))
            Text(title)
                .font(.heading(16))
                .foregroundStyle(.white)
            Text(message)
                .font(.body(13))
                .foregroundStyle(Tokens.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Tokens.spacingL)
        .panelBackground(theme)
    }
}
