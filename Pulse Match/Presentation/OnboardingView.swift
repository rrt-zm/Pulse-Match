import SwiftUI

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let body: String
    let colors: [PulseColor]
    let glyph: String
}

struct OnboardingView: View {
    @Environment(GameStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.theme) private var theme
    @State private var index = 0
    @State private var demoTapped = false

    private var pages: [OnboardingPage] {
        [
            OnboardingPage(title: "Read The Core", body: "The core in the center pulses and changes color every few seconds. That color is your target.", colors: [.red], glyph: "circle.fill"),
            OnboardingPage(title: "Tap The Match", body: "Pulses fly in from below and the sides. Tap only the ones that match the core's current color.", colors: [.blue], glyph: "hand.tap.fill"),
            OnboardingPage(title: "One Mistake Ends It", body: "Tap a wrong color, or let a matching pulse slip past the core, and the run is over. Stay sharp.", colors: [.green], glyph: "exclamationmark.triangle.fill"),
            OnboardingPage(title: "Twists Await", body: "Survive longer and modifiers appear: chameleons that change mid-flight, fake cores, and inversion where you tap the opposite color.", colors: [.yellow, .blue], glyph: "wand.and.stars"),
        ]
    }

    var body: some View {
        ZStack {
            NeonBackground(theme: theme, animated: !store.settings.reducedMotion)
            VStack(spacing: Tokens.spacingL) {
                Spacer()
                TabView(selection: $index) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { offset, page in
                        pageView(page)
                            .tag(offset)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 420)

                pageIndicator
                Spacer()
                controls
            }
            .padding(.horizontal, Tokens.spacingL)
            .padding(.vertical, Tokens.spacingL)
        }
    }

    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: Tokens.spacingL) {
            CoreEmblem(theme: theme, colors: page.colors, useShapes: store.settings.colorBlindAssist, animated: !store.settings.reducedMotion, size: 110)
                .frame(height: 220)
                .onTapGesture {
                    UIHaptic.tap()
                    store.haptics.play(.hit(streak: 4))
                    demoTapped = true
                }
            VStack(spacing: Tokens.spacingS) {
                Text(page.title)
                    .font(.display(26))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(page.body)
                    .font(.body(15))
                    .foregroundStyle(Tokens.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Tokens.spacingS)
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { dot in
                Capsule()
                    .fill(dot == index ? theme.accent : Color.white.opacity(0.2))
                    .frame(width: dot == index ? 22 : 8, height: 8)
                    .animation(.spring(response: 0.3), value: index)
            }
        }
    }

    private var controls: some View {
        VStack(spacing: Tokens.spacingS) {
            NeonButton(title: index == pages.count - 1 ? "Start Playing" : "Next",
                       systemImage: index == pages.count - 1 ? "play.fill" : "arrow.right",
                       theme: theme) {
                if index == pages.count - 1 {
                    finish()
                } else {
                    withAnimation { index += 1 }
                }
            }
            if index < pages.count - 1 {
                Button {
                    UIHaptic.select()
                    finish()
                } label: {
                    Text("Skip")
                        .font(.body(14))
                        .foregroundStyle(Tokens.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func finish() {
        store.markTutorialSeen()
        router.showOnboarding = false
    }
}
