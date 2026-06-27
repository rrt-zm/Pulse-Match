import SwiftUI

struct GameplayView: View {
    let configuration: RunConfiguration

    @Environment(GameStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.theme) private var theme
    @Environment(\.scenePhase) private var scenePhase

    @State private var engine = GameEngine()
    @State private var fieldSize: CGSize = .zero
    @State private var started = false
    @State private var showPause = false
    @State private var result: RunResult?
    @State private var digest: RunDigest?
    @State private var touchHandled = false
    @State private var finalizing = false
    @State private var endReason: RunEndReason?
    @State private var activeConfiguration: RunConfiguration

    init(configuration: RunConfiguration) {
        self.configuration = configuration
        _activeConfiguration = State(initialValue: configuration)
    }

    private var useShapes: Bool { store.settings.colorBlindAssist }
    private var reducedMotion: Bool { store.settings.reducedMotion }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                NeonBackground(theme: theme, animated: !reducedMotion, intensity: 0.7)
                    .overlay(fogOverlay)

                GameFieldView(engine: engine, theme: theme, useShapes: useShapes, reducedMotion: reducedMotion)
                    .ignoresSafeArea()

                failFlashOverlay

                Color.clear
                    .contentShape(Rectangle())
                    .gesture(tapGesture)

                GameHUD(engine: engine, theme: theme, onPause: pauseRun)

                if engine.phase == .countdown {
                    countdownOverlay
                }

                if showPause {
                    PauseOverlay(theme: theme,
                                 mode: activeConfiguration.mode,
                                 onResume: resumeRun,
                                 onRestart: restartRun,
                                 onQuit: quitRun)
                        .transition(.opacity)
                }

                if let result {
                    RunResultView(result: result,
                                  digest: digest ?? RunDigest(),
                                  reason: endReason,
                                  theme: theme,
                                  isNewBest: digest?.bestScoreBeaten ?? false,
                                  onRetry: restartRun,
                                  onHome: goHome)
                        .transition(.opacity.combined(with: .scale(scale: 1.05)))
                }
            }
            .onAppear {
                fieldSize = geo.size
                setupIfNeeded()
            }
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onChange(of: engine.phase) { _, phase in
            if phase == .finished {
                handleFinish()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active && engine.phase == .running {
                pauseRun()
            }
        }
        .onDisappear {
            engine.stopClock()
        }
    }

    private var tapGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard !touchHandled else { return }
                touchHandled = true
                engine.tap(at: value.startLocation)
            }
            .onEnded { _ in
                touchHandled = false
            }
    }

    @ViewBuilder
    private var fogOverlay: some View {
        if engine.fogIntensity > 0.01 {
            Rectangle()
                .fill(theme.backgroundBottom)
                .opacity(engine.fogIntensity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var failFlashOverlay: some View {
        if engine.failFlash > 0.01 {
            Rectangle()
                .fill(theme.red.opacity(engine.failFlash * 0.4))
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
    }

    private var countdownOverlay: some View {
        ZStack {
            Color.black.opacity(0.3).ignoresSafeArea()
            Text(engine.countdownValue > 0 ? "\(engine.countdownValue)" : "GO")
                .font(.system(size: 90, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .neonGlow(theme.accent, radius: 16)
                .id(engine.countdownValue)
                .transition(.scale.combined(with: .opacity))
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: engine.countdownValue)
        }
        .allowsHitTesting(false)
    }

    private func setupIfNeeded() {
        guard !started, fieldSize.width > 0 else { return }
        started = true
        engine.onFeedback = { feedback in
            store.haptics.play(feedback)
            routeAudio(feedback)
        }
        engine.configure(fieldSize: fieldSize)
        engine.prepare(activeConfiguration, reducedMotion: reducedMotion)
        engine.startClock()
    }

    private func routeAudio(_ feedback: GameFeedback) {
        switch feedback {
        case .hit(let streak): store.audio.play(.hit, streak: streak)
        case .colorShift: store.audio.play(.shift)
        case .modifierActivated: store.audio.play(.modifier)
        case .nearMiss: store.audio.play(.nearMiss)
        case .gameOver: store.audio.play(.gameOver)
        case .spawnBurst: store.audio.play(.tap)
        }
    }

    private func pauseRun() {
        guard engine.phase == .running || engine.phase == .countdown else { return }
        engine.pause()
        store.audio.pauseMusic()
        withAnimation { showPause = true }
    }

    private func resumeRun() {
        withAnimation { showPause = false }
        store.audio.resume()
        engine.resume()
    }

    private func restartRun() {
        engine.stopClock()
        finalizing = false
        withAnimation {
            showPause = false
            result = nil
            digest = nil
        }
        activeConfiguration = store.configuration(for: activeConfiguration.mode)
        engine.configure(fieldSize: fieldSize)
        engine.prepare(activeConfiguration, reducedMotion: reducedMotion)
        engine.startClock()
        store.audio.resume()
    }

    private func quitRun() {
        engine.quit()
    }

    private func goHome() {
        engine.stopClock()
        router.dismissRun()
    }

    private func handleFinish() {
        guard !finalizing else { return }
        finalizing = true
        store.audio.pauseMusic()
        endReason = engine.endReason
        Task {
            try? await Task.sleep(for: .seconds(0.7))
            let runResult = engine.makeResult()
            let runDigest = store.finishRun(runResult)
            if !runDigest.unlockedAchievements.isEmpty || !runDigest.unlockedThemes.isEmpty || !runDigest.completedMissions.isEmpty {
                store.audio.play(.reward)
                store.haptics.success()
            }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                result = runResult
                digest = runDigest
            }
            store.audio.resume()
        }
    }
}

struct PauseOverlay: View {
    var theme: ResolvedTheme
    var mode: GameMode
    var onResume: () -> Void
    var onRestart: () -> Void
    var onQuit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: Tokens.spacingM) {
                Text("Paused")
                    .font(.display(30))
                    .foregroundStyle(.white)
                Text(mode.title)
                    .font(.body(14))
                    .foregroundStyle(Tokens.textSecondary)
                VStack(spacing: Tokens.spacingS) {
                    NeonButton(title: "Resume", systemImage: "play.fill", theme: theme, action: onResume)
                    NeonButton(title: "Restart", systemImage: "arrow.clockwise", theme: theme, prominent: false, action: onRestart)
                    NeonButton(title: "Quit Run", systemImage: "xmark", theme: theme, prominent: false, action: onQuit)
                }
                .frame(maxWidth: 280)
            }
            .padding(Tokens.spacingL)
        }
    }
}
