import SwiftUI

struct ModesView: View {
    @Environment(GameStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.theme) private var theme

    private var bestScore: Int { store.profile.stats.bestScoreEver }
    private var dailyModifiers: [GameModifier] {
        RunConfiguration.daily(for: Date()).fixedModifiers
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Tokens.spacingM) {
                Text("Choose A Mode")
                    .font(.display(26))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)

                primaryCard(
                    mode: .endless,
                    accent: theme.accent,
                    detail: "Best \(store.record(for: .endless).bestScore) · \(timeString(store.record(for: .endless).longestSurvival))",
                    tags: [])

                primaryCard(
                    mode: .daily,
                    accent: theme.coreGlow,
                    detail: store.dailyCleared ? "Cleared today · Best \(store.dailyBestToday)" : "Seed of the day · fixed twist set",
                    tags: dailyModifiers)

                primaryCard(
                    mode: .practice,
                    accent: theme.green,
                    detail: "No fail · learn the rhythm",
                    tags: [])

                SectionHeader(title: "Modifier Challenges", theme: theme, systemImage: "wand.and.stars")
                    .padding(.top, Tokens.spacingS)

                ForEach(GameModifier.endlessOrder) { modifier in
                    challengeCard(modifier)
                }
            }
            .padding(.horizontal, Tokens.spacingM)
            .padding(.top, Tokens.spacingS)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
    }

    private func primaryCard(mode: GameMode, accent: Color, detail: String, tags: [GameModifier]) -> some View {
        Button {
            router.start(store.configuration(for: mode))
        } label: {
            VStack(alignment: .leading, spacing: Tokens.spacingS) {
                HStack {
                    Image(systemName: mode.glyph)
                        .font(.heading(22))
                        .foregroundStyle(accent)
                        .frame(width: 50, height: 50)
                        .background(Circle().fill(accent.opacity(0.14)))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(mode.title)
                            .font(.heading(20))
                            .foregroundStyle(.white)
                        Text(mode.subtitle)
                            .font(.body(13))
                            .foregroundStyle(Tokens.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "play.fill")
                        .font(.heading(16))
                        .foregroundStyle(.black)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(accent))
                        .neonGlow(accent, radius: 8)
                }
                if !tags.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(tags) { modifier in
                            PillTag(text: modifier.title, systemImage: modifier.glyph, color: accent)
                        }
                    }
                }
                Text(detail)
                    .font(.body(12))
                    .foregroundStyle(Tokens.textFaint)
            }
            .padding(Tokens.spacingM)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Tokens.cornerLarge, style: .continuous)
                    .fill(Tokens.panelFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: Tokens.cornerLarge, style: .continuous)
                            .stroke(accent.opacity(0.3), lineWidth: 1.2)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func challengeCard(_ modifier: GameModifier) -> some View {
        let unlocked = bestScore >= modifier.unlockScore
        let record = store.record(for: .challenge(modifier))
        return Button {
            guard unlocked else {
                UIHaptic.select()
                return
            }
            router.start(store.configuration(for: .challenge(modifier)))
        } label: {
            HStack(spacing: Tokens.spacingS) {
                Image(systemName: unlocked ? modifier.glyph : "lock.fill")
                    .font(.heading(18))
                    .foregroundStyle(unlocked ? theme.accent : Tokens.textFaint)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Tokens.panelFillStrong))
                VStack(alignment: .leading, spacing: 2) {
                    Text(modifier.title)
                        .font(.heading(16))
                        .foregroundStyle(unlocked ? .white : Tokens.textSecondary)
                    Text(unlocked ? modifier.subtitle : "Reach \(modifier.unlockScore) in Endless to unlock")
                        .font(.body(12))
                        .foregroundStyle(Tokens.textFaint)
                }
                Spacer()
                if unlocked {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(record.bestScore)")
                            .font(.numeric(15))
                            .foregroundStyle(.white)
                        Text("best")
                            .font(.body(10))
                            .foregroundStyle(Tokens.textFaint)
                    }
                }
            }
            .padding(Tokens.spacingS)
            .frame(maxWidth: .infinity)
            .panelBackground(theme)
            .opacity(unlocked ? 1 : 0.7)
        }
        .buttonStyle(.plain)
    }

    private func timeString(_ value: Double) -> String {
        String(format: "%.0fs", value)
    }
}
