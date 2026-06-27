import SwiftUI

struct GameHUD: View {
    var engine: GameEngine
    var theme: ResolvedTheme
    var onPause: () -> Void

    private var sortedModifiers: [GameModifier] {
        engine.activeModifiers.sorted { $0.rawValue < $1.rawValue }
    }

    var body: some View {
        VStack {
            topBar
            if engine.streak >= 3 {
                streakBanner
                    .transition(.scale.combined(with: .opacity))
            }
            Spacer()
            if !sortedModifiers.isEmpty {
                modifierBar
            }
        }
        .padding(.horizontal, Tokens.spacingM)
        .padding(.top, Tokens.spacingS)
        .padding(.bottom, Tokens.spacingM)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: engine.streak >= 3)
    }

    private var topBar: some View {
        HStack(alignment: .top) {
            IconButton(systemImage: "pause.fill", theme: theme, action: onPause)

            Spacer()

            VStack(spacing: 2) {
                Text("\(engine.score)")
                    .font(.numeric(38))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: engine.score)
                    .neonGlow(theme.accent, radius: 8)
                Text("SCORE")
                    .font(.body(10))
                    .tracking(3)
                    .foregroundStyle(Tokens.textFaint)
            }

            Spacer()

            VStack(spacing: 2) {
                Text(String(format: "%.1f", engine.elapsed))
                    .font(.numeric(20))
                    .foregroundStyle(theme.accent)
                Text("TIME")
                    .font(.body(10))
                    .tracking(2)
                    .foregroundStyle(Tokens.textFaint)
            }
            .frame(width: 56)
        }
    }

    private var streakBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .font(.heading(15))
            Text("x\(engine.multiplier)")
                .font(.numeric(18))
            Text("\(engine.streak) streak")
                .font(.body(13))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(
            Capsule()
                .fill(LinearGradient(colors: [theme.accent, theme.coreGlow], startPoint: .leading, endPoint: .trailing))
                .neonGlow(theme.accent, radius: 8)
        )
        .padding(.top, Tokens.spacingS)
    }

    private var modifierBar: some View {
        HStack(spacing: 8) {
            ForEach(sortedModifiers) { modifier in
                HStack(spacing: 5) {
                    Image(systemName: modifier.glyph)
                        .font(.body(11))
                    Text(modifier.title)
                        .font(.body(11))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Tokens.panelFillStrong)
                        .overlay(Capsule().stroke(theme.accent.opacity(0.5), lineWidth: 1))
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: sortedModifiers.count)
    }
}
