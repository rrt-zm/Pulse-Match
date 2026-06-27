import SwiftUI

struct RunResultView: View {
    var result: RunResult
    var digest: RunDigest
    var reason: RunEndReason?
    var theme: ResolvedTheme
    var isNewBest: Bool
    var onRetry: () -> Void
    var onHome: () -> Void

    @State private var revealed = false

    var body: some View {
        ZStack {
            theme.backgroundGradient.opacity(0.96).ignoresSafeArea()
            ScrollView {
                VStack(spacing: Tokens.spacingM) {
                    headline
                    scoreBlock
                    statsGrid
                    if !badges.isEmpty {
                        recordsRow
                    }
                    if !digest.completedMissions.isEmpty {
                        unlockSection(title: "Missions Complete", items: digest.completedMissions.map { ($0.glyph, $0.title, "+\($0.reward)") }, color: theme.green)
                    }
                    if !digest.unlockedAchievements.isEmpty {
                        unlockSection(title: "Achievements", items: digest.unlockedAchievements.map { ($0.glyph, $0.title, "") }, color: theme.yellow)
                    }
                    if !digest.unlockedThemes.isEmpty {
                        unlockSection(title: "New Themes", items: digest.unlockedThemes.map { ("paintpalette.fill", $0.name, "") }, color: theme.accent)
                    }
                    controls
                }
                .padding(Tokens.spacingM)
                .padding(.bottom, Tokens.spacingL)
                .opacity(revealed ? 1 : 0)
                .offset(y: revealed ? 0 : 20)
            }
            .scrollIndicators(.hidden)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                revealed = true
            }
        }
    }

    private var headline: some View {
        VStack(spacing: 6) {
            Image(systemName: reason == nil ? "checkmark.seal.fill" : "bolt.heart.fill")
                .font(.system(size: 40))
                .foregroundStyle(theme.accent)
                .neonGlow(theme.accent, radius: 10)
            Text(reason?.headline ?? "Run Complete")
                .font(.display(28))
                .foregroundStyle(.white)
            Text(reason?.detail ?? "Nicely played.")
                .font(.body(13))
                .foregroundStyle(Tokens.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, Tokens.spacingS)
    }

    private var scoreBlock: some View {
        VStack(spacing: 4) {
            Text("\(result.score)")
                .font(.numeric(56))
                .foregroundStyle(.white)
                .neonGlow(theme.accent, radius: 12)
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .font(.body(13))
                    .foregroundStyle(theme.yellow)
                Text("+\(digest.currencyEarned) earned")
                    .font(.body(14))
                    .foregroundStyle(Tokens.textSecondary)
            }
            if isNewBest {
                PillTag(text: "New Best Score", systemImage: "crown.fill", color: theme.yellow)
                    .padding(.top, 4)
            }
        }
    }

    private var statsGrid: some View {
        let columns = [GridItem(.flexible(), spacing: Tokens.spacingS), GridItem(.flexible(), spacing: Tokens.spacingS)]
        return LazyVGrid(columns: columns, spacing: Tokens.spacingS) {
            statCell("Survival", String(format: "%.1fs", result.survival), "timer")
            statCell("Best Streak", "x\(result.bestStreak)", "flame.fill")
            statCell("Matches", "\(result.matches)", "circle.hexagongrid.fill")
            statCell("Accuracy", "\(Int(result.accuracy * 100))%", "scope")
        }
    }

    private func statCell(_ title: String, _ value: String, _ glyph: String) -> some View {
        HStack(spacing: Tokens.spacingS) {
            Image(systemName: glyph)
                .font(.heading(16))
                .foregroundStyle(theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.numeric(20))
                    .foregroundStyle(.white)
                Text(title.uppercased())
                    .font(.body(10))
                    .tracking(1)
                    .foregroundStyle(Tokens.textFaint)
            }
            Spacer()
        }
        .padding(Tokens.spacingS)
        .panelBackground(theme)
    }

    private var badges: [String] {
        var items: [String] = []
        if digest.bestScoreBeaten { items.append("Score") }
        if digest.longestSurvivalBeaten { items.append("Survival") }
        if digest.bestStreakBeaten { items.append("Streak") }
        return items
    }

    private var recordsRow: some View {
        HStack(spacing: Tokens.spacingS) {
            ForEach(badges, id: \.self) { badge in
                PillTag(text: "Best \(badge)", systemImage: "star.fill", color: theme.yellow)
            }
            Spacer()
        }
    }

    private func unlockSection(title: String, items: [(String, String, String)], color: Color) -> some View {
        VStack(alignment: .leading, spacing: Tokens.spacingS) {
            SectionHeader(title: title, theme: theme, systemImage: "sparkles")
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(spacing: Tokens.spacingS) {
                    Image(systemName: item.0)
                        .font(.heading(16))
                        .foregroundStyle(color)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(color.opacity(0.16)))
                    Text(item.1)
                        .font(.heading(15))
                        .foregroundStyle(.white)
                    Spacer()
                    if !item.2.isEmpty {
                        Text(item.2)
                            .font(.numeric(14))
                            .foregroundStyle(theme.yellow)
                    }
                }
                .padding(Tokens.spacingS)
                .panelBackground(theme)
            }
        }
    }

    private var controls: some View {
        VStack(spacing: Tokens.spacingS) {
            NeonButton(title: "Play Again", systemImage: "arrow.clockwise", theme: theme, action: onRetry)
            NeonButton(title: "Home", systemImage: "house.fill", theme: theme, prominent: false, action: onHome)
        }
        .padding(.top, Tokens.spacingS)
    }
}
