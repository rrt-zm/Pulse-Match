import SwiftUI

struct RootView: View {
    @Environment(GameStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.scenePhase) private var scenePhase

    private var theme: ResolvedTheme { ResolvedTheme(store.equippedTheme) }

    var body: some View {
        @Bindable var router = router
        ZStack {
            NeonBackground(theme: theme, animated: !store.settings.reducedMotion)

            VStack(spacing: 0) {
                tabContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                CustomTabBar(selected: $router.selectedTab, theme: theme)
            }
        }
        .environment(\.theme, theme)
        .tint(theme.accent)
        .fullScreenCover(item: Binding(
            get: { router.activeConfiguration.map { RunSession(configuration: $0) } },
            set: { if $0 == nil { router.dismissRun() } }
        )) { session in
            GameplayView(configuration: session.configuration)
                .environment(\.theme, theme)
        }
        .fullScreenCover(isPresented: $router.showOnboarding) {
            OnboardingView()
                .environment(\.theme, theme)
        }
        .task {
            UIHaptic.enabled = store.settings.hapticsIntensity != .off
            store.audio.resume()
            store.refreshDaily()
            if !store.hasSeenTutorial {
                router.showOnboarding = true
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                store.audio.resume()
                store.refreshDaily()
            }
        }
        .onChange(of: store.settings.hapticsIntensity) { _, value in
            UIHaptic.enabled = value != .off
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch router.selectedTab {
        case .home:
            HomeView()
        case .modes:
            ModesView()
        case .themes:
            ThemesView()
        case .profile:
            ProfileHubView()
        }
    }
}

struct RunSession: Identifiable {
    let configuration: RunConfiguration
    var id: String { configuration.mode.id }
}

struct CustomTabBar: View {
    @Binding var selected: AppTab
    var theme: ResolvedTheme

    var body: some View {
        HStack {
            ForEach(AppTab.allCases) { tab in
                Button {
                    UIHaptic.select()
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.7)) {
                        selected = tab
                    }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.glyph)
                            .font(.system(size: 19, weight: .bold))
                        Text(tab.title)
                            .font(.body(10))
                    }
                    .foregroundStyle(selected == tab ? theme.accent : Tokens.textFaint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        ZStack {
                            if selected == tab {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(theme.accent.opacity(0.12))
                                    .neonGlow(theme.accent, radius: 6, intensity: 0.5)
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Tokens.spacingS)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Rectangle().fill(theme.backgroundBottom.opacity(0.5)))
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(LinearGradient(colors: [theme.accent.opacity(0.5), .clear], startPoint: .leading, endPoint: .trailing))
                        .frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

#Preview {
    RootView()
        .environment(GameStore())
        .environment(AppRouter())
}
