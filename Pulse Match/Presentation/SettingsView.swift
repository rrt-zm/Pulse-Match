import SwiftUI

struct SettingsView: View {
    @Environment(GameStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.theme) private var theme
    @State private var showResetConfirm = false
    @State private var showPrivacy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.spacingM) {
                audioSection
                hapticsSection
                accessibilitySection
                generalSection
                aboutSection
            }
            .padding(Tokens.spacingM)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset all progress?", isPresented: $showResetConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                store.resetProgress()
            }
        } message: {
            Text("This permanently clears records, currency, themes, missions, and achievements. Your settings are kept.")
        }
        .sheet(isPresented: $showPrivacy) {
            PrivacyPolicyView()
        }
    }

    private var audioSection: some View {
        settingsCard(title: "Audio", glyph: "speaker.wave.2.fill") {
            toggleRow("Sound Effects", isOn: Binding(
                get: { store.settings.soundEnabled },
                set: { store.setSound($0) }))
            divider
            toggleRow("Music", isOn: Binding(
                get: { store.settings.musicEnabled },
                set: { store.setMusic($0) }))
        }
    }

    private var hapticsSection: some View {
        settingsCard(title: "Haptics", glyph: "iphone.radiowaves.left.and.right") {
            VStack(alignment: .leading, spacing: Tokens.spacingS) {
                Text("Taptic Intensity")
                    .font(.body(14))
                    .foregroundStyle(.white)
                HStack(spacing: Tokens.spacingS) {
                    ForEach(HapticsIntensity.allCases) { intensity in
                        intensityButton(intensity)
                    }
                }
            }
        }
    }

    private func intensityButton(_ intensity: HapticsIntensity) -> some View {
        let selected = store.settings.hapticsIntensity == intensity
        return Button {
            store.setHaptics(intensity)
            UIHaptic.enabled = intensity != .off
            UIHaptic.tap()
        } label: {
            Text(intensity.label)
                .font(.body(13))
                .foregroundStyle(selected ? .black : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: Tokens.cornerSmall, style: .continuous)
                        .fill(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Tokens.panelFillStrong))
                )
        }
        .buttonStyle(.plain)
    }

    private var accessibilitySection: some View {
        settingsCard(title: "Accessibility", glyph: "accessibility") {
            toggleRow("Reduced Motion", isOn: Binding(
                get: { store.settings.reducedMotion },
                set: { store.setReducedMotion($0) }))
            divider
            toggleRow("Color-Blind Shapes", isOn: Binding(
                get: { store.settings.colorBlindAssist },
                set: { store.setColorBlindAssist($0) }))
            divider
            Text("Color-blind mode gives each color a distinct shape: circle, triangle, square, diamond.")
                .font(.body(11))
                .foregroundStyle(Tokens.textFaint)
        }
    }

    private var generalSection: some View {
        settingsCard(title: "General", glyph: "slider.horizontal.3") {
            Button {
                UIHaptic.tap()
                store.resetTutorial()
                router.showOnboarding = true
            } label: {
                actionRow("Replay Tutorial", glyph: "graduationcap.fill", color: theme.accent)
            }
            .buttonStyle(.plain)
            divider
            Button {
                UIHaptic.tap()
                showResetConfirm = true
            } label: {
                actionRow("Reset Progress", glyph: "trash.fill", color: theme.red)
            }
            .buttonStyle(.plain)
            divider
            Button {
                UIHaptic.tap()
                showPrivacy = true
            } label: {
                actionRow("Privacy Policy", glyph: "hand.raised.fill", color: theme.accent)
            }
            .buttonStyle(.plain)
        }
    }

    private var aboutSection: some View {
        settingsCard(title: "About", glyph: "info.circle.fill") {
            VStack(alignment: .leading, spacing: 6) {
                Text("Pulse Match")
                    .font(.heading(16))
                    .foregroundStyle(.white)
                Text("A hyper-fast test of reaction and attention. Match the core, ignore the rest, chase one more run.")
                    .font(.body(12))
                    .foregroundStyle(Tokens.textSecondary)
                Text("Version 1.0 · Plays fully offline")
                    .font(.body(11))
                    .foregroundStyle(Tokens.textFaint)
            }
        }
    }

    private func settingsCard<Content: View>(title: String, glyph: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Tokens.spacingS) {
            HStack(spacing: 8) {
                Image(systemName: glyph)
                    .font(.body(14))
                    .foregroundStyle(theme.accent)
                Text(title.uppercased())
                    .font(.heading(13))
                    .tracking(1.5)
                    .foregroundStyle(Tokens.textSecondary)
            }
            content()
        }
        .padding(Tokens.spacingM)
        .frame(maxWidth: .infinity, alignment: .leading)
        .panelBackground(theme)
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.body(14))
                .foregroundStyle(.white)
        }
        .tint(theme.accent)
    }

    private func actionRow(_ title: String, glyph: String, color: Color) -> some View {
        HStack {
            Image(systemName: glyph)
                .font(.body(14))
                .foregroundStyle(color)
            Text(title)
                .font(.body(14))
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.body(12))
                .foregroundStyle(Tokens.textFaint)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Tokens.hairline)
            .frame(height: 1)
    }
}
