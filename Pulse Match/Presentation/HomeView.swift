import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.theme) private var theme

    var body: some View {
        ScrollView {
            VStack(spacing: Tokens.spacingL) {
                header
                hero
                primaryActions
                missionsPreview
                quickLinks
            }
            .padding(.horizontal, Tokens.spacingM)
            .padding(.top, Tokens.spacingS)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("PULSE")
                    .font(.display(30))
                    .foregroundStyle(.white)
                Text("MATCH")
                    .font(.display(30))
                    .foregroundStyle(theme.accent)
                    .neonGlow(theme.accent, radius: 10)
            }
            Spacer()
            CurrencyBadge(amount: store.currency, theme: theme)
        }
    }

    private var hero: some View {
        VStack(spacing: Tokens.spacingS) {
            CoreEmblem(theme: theme, colors: [.red], useShapes: store.settings.colorBlindAssist, animated: !store.settings.reducedMotion, size: 120)
                .frame(height: 200)
            Text("Tap the pulse that matches the core. One miss ends the run.")
                .font(.body(14))
                .foregroundStyle(Tokens.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Tokens.spacingM)
        }
    }

    private var primaryActions: some View {
        VStack(spacing: Tokens.spacingS) {
            HStack(spacing: Tokens.spacingS) {
                statBlock(title: "Best", value: "\(store.record(for: .endless).bestScore)", glyph: "trophy.fill")
                statBlock(title: "Longest", value: timeString(store.record(for: .endless).longestSurvival), glyph: "timer")
                statBlock(title: "Streak", value: "x\(store.record(for: .endless).bestStreak)", glyph: "flame.fill")
            }
            NeonButton(title: "Play Endless", systemImage: "infinity", theme: theme) {
                router.start(store.configuration(for: .endless))
            }
            NeonButton(title: store.dailyCleared ? "Daily Cleared — Replay" : "Daily Challenge", systemImage: store.dailyCleared ? "checkmark.seal.fill" : "calendar", theme: theme, prominent: false) {
                router.start(store.configuration(for: .daily))
            }
        }
    }

    private func statBlock(title: String, value: String, glyph: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: glyph)
                .font(.body(13))
                .foregroundStyle(theme.accent)
            Text(value)
                .font(.numeric(18))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title.uppercased())
                .font(.body(10))
                .tracking(1)
                .foregroundStyle(Tokens.textFaint)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Tokens.spacingS)
        .panelBackground(theme)
    }

    private var missionsPreview: some View {
        VStack(alignment: .leading, spacing: Tokens.spacingS) {
            SectionHeader(title: "Today's Missions", theme: theme, systemImage: "target")
            ForEach(store.missions.prefix(2), id: \.definition.id) { item in
                MissionRow(definition: item.definition, progress: item.progress, theme: theme)
            }
            Button {
                UIHaptic.select()
                router.selectedTab = .profile
            } label: {
                HStack {
                    Text("View all goals")
                        .font(.body(13))
                    Image(systemName: "arrow.right")
                        .font(.body(12))
                }
                .foregroundStyle(theme.accent)
            }
            .buttonStyle(.plain)
        }
    }

    private var quickLinks: some View {
        HStack(spacing: Tokens.spacingS) {
            quickLink(title: "Themes", glyph: "paintpalette.fill") { router.selectedTab = .themes }
            quickLink(title: "Modes", glyph: "gamecontroller.fill") { router.selectedTab = .modes }
            quickLink(title: "Stats", glyph: "chart.bar.fill") { router.selectedTab = .profile }
        }
    }

    private func quickLink(title: String, glyph: String, action: @escaping () -> Void) -> some View {
        Button {
            UIHaptic.select()
            action()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: glyph)
                    .font(.heading(20))
                    .foregroundStyle(theme.accent)
                Text(title)
                    .font(.body(12))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Tokens.spacingM)
            .panelBackground(theme)
        }
        .buttonStyle(.plain)
    }

    private func timeString(_ value: Double) -> String {
        String(format: "%.0fs", value)
    }
}
