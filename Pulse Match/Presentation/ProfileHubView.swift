import SwiftUI

struct ProfileHubView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.theme) private var theme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Tokens.spacingM) {
                    summary
                    VStack(spacing: Tokens.spacingS) {
                        link("Missions", subtitle: "Daily goals & rewards", glyph: "target", destination: AnyView(MissionsView()))
                        link("Achievements", subtitle: "\(store.unlockedAchievementCount) unlocked", glyph: "rosette", destination: AnyView(AchievementsView()))
                        link("Records & History", subtitle: "Bests and recent runs", glyph: "trophy.fill", destination: AnyView(RecordsView()))
                        link("Statistics", subtitle: "Lifetime numbers", glyph: "chart.bar.xaxis", destination: AnyView(StatisticsView()))
                        link("Settings", subtitle: "Sound, haptics, accessibility", glyph: "gearshape.fill", destination: AnyView(SettingsView()))
                    }
                }
                .padding(Tokens.spacingM)
                .padding(.bottom, Tokens.spacingXL)
            }
            .scrollIndicators(.hidden)
            .background(NeonBackground(theme: theme, animated: false))
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .tint(theme.accent)
    }

    private var summary: some View {
        NeonPanel(theme: theme) {
            VStack(spacing: Tokens.spacingM) {
                HStack {
                    statColumn("\(store.currency)", "Currency", theme.yellow)
                    Divider().frame(height: 36).overlay(Tokens.hairline)
                    statColumn("\(store.profile.stats.totalRuns)", "Runs", theme.accent)
                    Divider().frame(height: 36).overlay(Tokens.hairline)
                    statColumn("\(store.profile.stats.bestScoreEver)", "Best", theme.green)
                }
            }
        }
    }

    private func statColumn(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.numeric(20))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label.uppercased())
                .font(.body(10))
                .tracking(1)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
    }

    private func link(_ title: String, subtitle: String, glyph: String, destination: AnyView) -> some View {
        NavigationLink {
            destination
                .background(NeonBackground(theme: theme, animated: false))
                .environment(\.theme, theme)
                .toolbarColorScheme(.dark, for: .navigationBar)
        } label: {
            HStack(spacing: Tokens.spacingS) {
                Image(systemName: glyph)
                    .font(.heading(18))
                    .foregroundStyle(theme.accent)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Tokens.panelFillStrong))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.heading(16))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.body(12))
                        .foregroundStyle(Tokens.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.body(13))
                    .foregroundStyle(Tokens.textFaint)
            }
            .padding(Tokens.spacingS)
            .panelBackground(theme)
        }
        .buttonStyle(.plain)
    }
}
