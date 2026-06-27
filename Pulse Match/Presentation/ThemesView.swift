import SwiftUI

struct ThemesView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.theme) private var theme
    @State private var toast: String?

    private let columns = [GridItem(.flexible(), spacing: Tokens.spacingS), GridItem(.flexible(), spacing: Tokens.spacingS)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.spacingM) {
                HStack {
                    Text("Neon Themes")
                        .font(.display(26))
                        .foregroundStyle(.white)
                    Spacer()
                    CurrencyBadge(amount: store.currency, theme: theme)
                }
                Text("Earn currency from runs and missions to collect new palettes. Some are locked behind achievements.")
                    .font(.body(13))
                    .foregroundStyle(Tokens.textSecondary)

                LazyVGrid(columns: columns, spacing: Tokens.spacingS) {
                    ForEach(ThemeDefinition.catalog) { definition in
                        ThemeCard(definition: definition, theme: theme, store: store) { message in
                            withAnimation { toast = message }
                        }
                    }
                }
            }
            .padding(Tokens.spacingM)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(.body(13))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Tokens.spacingM)
                    .padding(.vertical, Tokens.spacingS)
                    .background(Capsule().fill(theme.accent.opacity(0.85)))
                    .padding(.bottom, 80)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task {
                        try? await Task.sleep(for: .seconds(1.6))
                        withAnimation { self.toast = nil }
                    }
            }
        }
    }
}

struct ThemeCard: View {
    var definition: ThemeDefinition
    var theme: ResolvedTheme
    var store: GameStore
    var onMessage: (String) -> Void

    private var resolved: ResolvedTheme { ResolvedTheme(definition) }
    private var isUnlocked: Bool { store.isUnlocked(theme: definition) }
    private var isEquipped: Bool { store.settings.equippedThemeID == definition.id }

    var body: some View {
        Button {
            handleTap()
        } label: {
            VStack(spacing: Tokens.spacingS) {
                ZStack {
                    RoundedRectangle(cornerRadius: Tokens.cornerMedium, style: .continuous)
                        .fill(resolved.backgroundGradient)
                    CoreEmblem(theme: resolved, colors: [.red], useShapes: store.settings.colorBlindAssist, animated: false, size: 50)
                        .frame(height: 90)
                }
                .frame(height: 110)
                .clipShape(RoundedRectangle(cornerRadius: Tokens.cornerMedium, style: .continuous))

                HStack(spacing: 5) {
                    swatch(resolved.red)
                    swatch(resolved.blue)
                    swatch(resolved.green)
                    swatch(resolved.yellow)
                }

                Text(definition.name)
                    .font(.heading(15))
                    .foregroundStyle(.white)
                Text(definition.tagline)
                    .font(.body(11))
                    .foregroundStyle(Tokens.textFaint)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(height: 28)

                statusLabel
            }
            .padding(Tokens.spacingS)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Tokens.cornerLarge, style: .continuous)
                    .fill(Tokens.panelFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: Tokens.cornerLarge, style: .continuous)
                            .stroke(isEquipped ? theme.accent : Tokens.hairline, lineWidth: isEquipped ? 2 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func swatch(_ color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 12, height: 12)
            .neonGlow(color, radius: 3)
    }

    @ViewBuilder
    private var statusLabel: some View {
        if isEquipped {
            label("Equipped", glyph: "checkmark.circle.fill", color: theme.green)
        } else if isUnlocked {
            label("Equip", glyph: "hand.tap.fill", color: theme.accent)
        } else {
            switch definition.unlock {
            case .currency(let cost):
                label("\(cost)", glyph: "bolt.fill", color: store.currency >= cost ? theme.yellow : Tokens.textFaint)
            case .achievement:
                label("Locked", glyph: "lock.fill", color: Tokens.textFaint)
            case .free:
                label("Equip", glyph: "hand.tap.fill", color: theme.accent)
            }
        }
    }

    private func label(_ text: String, glyph: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: glyph)
                .font(.body(11))
            Text(text)
                .font(.body(12))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(color.opacity(0.14)))
    }

    private func handleTap() {
        if isUnlocked {
            UIHaptic.select()
            store.equip(themeID: definition.id)
            return
        }
        switch definition.unlock {
        case .currency(let cost):
            if store.currency >= cost {
                if store.purchase(definition) {
                    UIHaptic.tap()
                    onMessage("\(definition.name) unlocked")
                }
            } else {
                UIHaptic.select()
                onMessage("Need \(cost - store.currency) more currency")
            }
        case .achievement(let id):
            UIHaptic.select()
            let title = AchievementDefinition.catalog.first(where: { $0.id == id })?.title ?? "an achievement"
            onMessage("Unlock “\(title)” to earn this")
        case .free:
            store.equip(themeID: definition.id)
        }
    }
}
