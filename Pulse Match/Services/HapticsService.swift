import CoreHaptics
import UIKit

@MainActor
final class HapticsService {
    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool
    private var intensityScale: Double = 1
    private var enabled: Bool = true

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let notification = UINotificationFeedbackGenerator()

    init() {
        supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        prepareGenerators()
        startEngine()
    }

    func update(intensity: HapticsIntensity) {
        intensityScale = intensity.scale
        enabled = intensity != .off
    }

    private func prepareGenerators() {
        lightImpact.prepare()
        mediumImpact.prepare()
        rigidImpact.prepare()
        notification.prepare()
    }

    private func startEngine() {
        guard supportsHaptics else { return }
        do {
            let engine = try CHHapticEngine()
            engine.isAutoShutdownEnabled = true
            engine.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
            engine.stoppedHandler = { _ in }
            try engine.start()
            self.engine = engine
        } catch {
            engine = nil
        }
    }

    func play(_ feedback: GameFeedback) {
        guard enabled else { return }
        switch feedback {
        case .hit(let streak):
            hit(streak: streak)
        case .colorShift:
            transient(intensity: 0.45, sharpness: 0.3)
        case .modifierActivated:
            doubleTap()
        case .nearMiss:
            transient(intensity: 0.7, sharpness: 0.9)
        case .gameOver:
            notification.notificationOccurred(.error)
        case .spawnBurst:
            transient(intensity: 0.5, sharpness: 0.7)
        }
    }

    func tapLight() {
        guard enabled else { return }
        lightImpact.impactOccurred(intensity: CGFloat(0.7 * intensityScale))
    }

    func selection() {
        guard enabled else { return }
        rigidImpact.impactOccurred(intensity: CGFloat(0.6 * intensityScale))
    }

    func success() {
        guard enabled else { return }
        notification.notificationOccurred(.success)
    }

    private func hit(streak: Int) {
        let boost = min(1.0, 0.5 + Double(streak) * 0.03)
        transient(intensity: boost, sharpness: 0.6)
    }

    private func doubleTap() {
        transient(intensity: 0.8, sharpness: 0.5)
    }

    private func transient(intensity: Double, sharpness: Double) {
        let scaled = intensity * intensityScale
        guard scaled > 0 else { return }
        if let engine, supportsHaptics {
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: Float(scaled)),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: Float(sharpness)),
                ],
                relativeTime: 0)
            do {
                let pattern = try CHHapticPattern(events: [event], parameters: [])
                let player = try engine.makePlayer(with: pattern)
                try player.start(atTime: 0)
                return
            } catch {
            }
        }
        if scaled > 0.66 {
            rigidImpact.impactOccurred(intensity: CGFloat(scaled))
        } else if scaled > 0.4 {
            mediumImpact.impactOccurred(intensity: CGFloat(scaled))
        } else {
            lightImpact.impactOccurred(intensity: CGFloat(scaled))
        }
    }
}
