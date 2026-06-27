import SwiftUI

struct AchievementsView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.theme) private var theme

    private var unlocked: Int { store.unlockedAchievementCount }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.spacingM) {
                NeonPanel(theme: theme) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Achievements")
                                .font(.heading(20))
                                .foregroundStyle(.white)
                            Text("\(unlocked) of \(AchievementDefinition.catalog.count) unlocked")
                                .font(.body(13))
                                .foregroundStyle(Tokens.textSecondary)
                        }
                        Spacer()
                        RingGauge(
                            value: Double(unlocked) / Double(AchievementDefinition.catalog.count),
                            theme: theme,
                            label: "earned",
                            detail: "\(unlocked)")
                            .frame(width: 64, height: 64)
                    }
                }

                ForEach(store.achievements, id: \.definition.id) { item in
                    AchievementRow(definition: item.definition, progress: item.progress, theme: theme)
                }
            }
            .padding(Tokens.spacingM)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AchievementRow: View {
    var definition: AchievementDefinition
    var progress: AchievementProgress
    var theme: ResolvedTheme

    private var fraction: Double {
        guard definition.target > 0 else { return 0 }
        return min(1, Double(progress.current) / Double(definition.target))
    }

    var body: some View {
        HStack(spacing: Tokens.spacingS) {
            ZStack {
                Circle()
                    .fill(progress.unlocked ? theme.accent.opacity(0.2) : Tokens.panelFillStrong)
                    .frame(width: 50, height: 50)
                Image(systemName: definition.glyph)
                    .font(.heading(20))
                    .foregroundStyle(progress.unlocked ? theme.accent : Tokens.textFaint)
            }
            .overlay(alignment: .bottomTrailing) {
                if progress.unlocked {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.body(13))
                        .foregroundStyle(theme.green)
                        .background(Circle().fill(.black))
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(definition.title)
                    .font(.heading(15))
                    .foregroundStyle(progress.unlocked ? .white : Tokens.textSecondary)
                Text(definition.detail)
                    .font(.body(12))
                    .foregroundStyle(Tokens.textFaint)
                if !progress.unlocked {
                    HStack(spacing: Tokens.spacingS) {
                        ProgressTrack(value: fraction, theme: theme, height: 6)
                        Text("\(min(progress.current, definition.target))/\(definition.target)")
                            .font(.numeric(11))
                            .foregroundStyle(Tokens.textFaint)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Tokens.spacingS)
        .panelBackground(theme)
        .opacity(progress.unlocked ? 1 : 0.92)
    }
}
