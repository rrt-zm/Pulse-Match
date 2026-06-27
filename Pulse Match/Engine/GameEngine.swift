import SwiftUI

@Observable
final class GameEngine {
    enum Phase: Equatable {
        case idle
        case countdown
        case running
        case paused
        case finished
    }

    private(set) var phase: Phase = .idle
    private(set) var core = CoreState(color: .red, nextColor: .blue, secondColor: nil, timeToShift: 3, cadence: 3, beatPhase: 0, isTelegraphing: false, inverted: false)
    private(set) var pulses: [Pulse] = []
    private(set) var fakeCores: [FakeCore] = []
    private(set) var bursts: [HitBurst] = []
    private(set) var floatingScores: [FloatingScore] = []

    private(set) var elapsed: Double = 0
    private(set) var rawScore: Double = 0
    private(set) var streak: Int = 0
    private(set) var bestStreak: Int = 0
    private(set) var matches: Int = 0
    private(set) var taps: Int = 0
    private(set) var correctTaps: Int = 0
    private(set) var activeModifiers: Set<GameModifier> = []
    private(set) var endReason: RunEndReason?
    private(set) var countdownValue: Int = 3

    var shiftFlash: Double = 0
    var hitFlash: Double = 0
    var failFlash: Double = 0
    var fogIntensity: Double = 0
    var corePulsePhase: Double = 0

    var score: Int { Int(rawScore) }
    var multiplier: Int { min(balance.maxStreakMultiplier, 1 + streak / 3) }
    var isActive: Bool { phase == .running || phase == .countdown }

    var onFeedback: ((GameFeedback) -> Void)?

    private(set) var configuration: RunConfiguration = .practice()
    private var balance = GameBalance.standard
    private var rng = SeededGenerator(seed: 1)
    private var fieldSize: CGSize = CGSize(width: 390, height: 844)
    private var corePosition: CGPoint = .zero

    private var clock: GameClock?
    private var spawnTimer: Double = 0
    private var nextID: Int = 0
    private var initialDistance: [Int: Double] = [:]
    private var warned: Set<Int> = []
    private var countdownTimer: Double = 0

    private var surge: Double = 1
    private var surgeTimer: Double = 0
    private var fogTimer: Double = 0
    private var fakeRecolorTimer: Double = 0
    private var pendingModifiers: [GameModifier] = []

    private let fixedStep: Double = 1.0 / 120.0
    private var accumulator: Double = 0

    var reducedMotion: Bool = false

    func configure(fieldSize: CGSize) {
        self.fieldSize = fieldSize
        corePosition = CGPoint(x: fieldSize.width * 0.5, y: fieldSize.height * 0.40)
        for index in pulses.indices {
            recomputeDistance(for: pulses[index].id, origin: pulses[index].origin)
        }
    }

    var coreCenter: CGPoint { corePosition }
    var reference: CGFloat { fieldSize.width }
    var coreRadius: CGFloat { balance.coreRadiusFraction * reference }
    var pulseRadius: CGFloat { balance.pulseRadiusFraction * reference }
    private var hitRadius: CGFloat { balance.hitRadiusFraction * reference }
    private var arrivalRadius: CGFloat { coreRadius + pulseRadius * 0.35 }

    func prepare(_ configuration: RunConfiguration, reducedMotion: Bool) {
        self.configuration = configuration
        self.reducedMotion = reducedMotion
        rng = SeededGenerator(seed: configuration.seed)
        pulses.removeAll()
        fakeCores.removeAll()
        bursts.removeAll()
        floatingScores.removeAll()
        initialDistance.removeAll()
        warned.removeAll()
        elapsed = 0
        rawScore = 0
        streak = 0
        bestStreak = 0
        matches = 0
        taps = 0
        correctTaps = 0
        endReason = nil
        spawnTimer = balance.baseSpawnInterval
        surge = 1
        surgeTimer = 0
        fogTimer = 0
        fogIntensity = 0
        fakeRecolorTimer = 0
        shiftFlash = 0
        hitFlash = 0
        failFlash = 0
        corePulsePhase = 0
        accumulator = 0
        activeModifiers = []
        pendingModifiers = configuration.allModifiers

        let start = PulseColor.random(using: &rng)
        var next = PulseColor.random(using: &rng)
        if next == start { next = next.opposite }
        core = CoreState(color: start, nextColor: next, secondColor: nil, timeToShift: balance.baseCoreCadence, cadence: balance.baseCoreCadence, beatPhase: 0, isTelegraphing: false, inverted: false)

        if !configuration.progressiveModifiers {
            for modifier in configuration.fixedModifiers {
                activateModifier(modifier, silent: true)
            }
        }
        phase = .countdown
        countdownValue = 3
        countdownTimer = 0.85
    }

    func startClock() {
        clock = GameClock(onTick: { [weak self] dt in
            self?.advance(by: dt)
        })
        clock?.start()
    }

    func stopClock() {
        clock?.stop()
        clock = nil
    }

    func pause() {
        guard phase == .running || phase == .countdown else { return }
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        phase = endReason == nil ? .running : .finished
        accumulator = 0
    }

    func quit() {
        guard phase != .finished else { return }
        finish(reason: .manualQuit)
    }

    private func advance(by dt: Double) {
        switch phase {
        case .countdown:
            countdownTimer -= dt
            corePulsePhase += dt
            if countdownTimer <= 0 {
                countdownValue -= 1
                countdownTimer = 0.85
                if countdownValue <= 0 {
                    phase = .running
                }
            }
        case .running:
            accumulator += dt
            var steps = 0
            while accumulator >= fixedStep && steps < 8 {
                step(fixedStep)
                accumulator -= fixedStep
                steps += 1
            }
            decayEffects(dt)
        default:
            break
        }
    }

    private func step(_ dt: Double) {
        elapsed += dt
        if configuration.isScored {
            rawScore += balance.survivalScorePerSecond * dt
        }
        corePulsePhase += dt
        updateCore(dt)
        updateModifiers(dt)
        updateSpawning(dt)
        updatePulses(dt)
        updateFakeCores(dt)
    }

    private func updateCore(_ dt: Double) {
        core.cadence = balance.coreCadence(at: elapsed)
        core.timeToShift -= dt
        core.isTelegraphing = core.timeToShift <= balance.coreShiftTelegraph
        if core.timeToShift <= 0 {
            core.color = core.nextColor
            var next = PulseColor.random(using: &rng)
            if next == core.color { next = next.opposite }
            core.nextColor = next
            core.timeToShift = max(balance.minCoreCadence, core.cadence)
            core.isTelegraphing = false
            shiftFlash = 1
            if core.secondColor != nil {
                var second = PulseColor.random(using: &rng)
                if second == core.color { second = second.opposite }
                core.secondColor = second
            }
            onFeedback?(.colorShift)
        }
    }

    private func updateModifiers(_ dt: Double) {
        if configuration.progressiveModifiers {
            while let modifier = pendingModifiers.first, elapsed >= modifier.introTime {
                pendingModifiers.removeFirst()
                activateModifier(modifier, silent: false)
            }
        }
        if activeModifiers.contains(.speedBurst) {
            surgeTimer -= dt
            if surgeTimer <= 0 {
                if surge > 1.05 {
                    surge = 1
                    surgeTimer = Double.random(in: 4.5...7.5)
                } else {
                    surge = 1.55
                    surgeTimer = 2.4
                    onFeedback?(.spawnBurst)
                }
            }
        } else {
            surge = 1
        }
        if activeModifiers.contains(.fog) {
            fogTimer -= dt
            let amplitude = reducedMotion ? 0.25 : 0.6
            if fogTimer <= 0 {
                fogTimer = Double.random(in: 3.0...5.0)
            }
            let target = fogTimer < 1.1 ? amplitude : 0.0
            fogIntensity += (target - fogIntensity) * min(1, dt * 6)
        } else {
            fogIntensity += (0 - fogIntensity) * min(1, dt * 6)
        }
        if activeModifiers.contains(.fakeCore) {
            fakeRecolorTimer -= dt
            if fakeRecolorTimer <= 0 {
                fakeRecolorTimer = Double.random(in: 1.2...2.4)
                for index in fakeCores.indices {
                    fakeCores[index].color = PulseColor.random(using: &rng)
                }
            }
        }
    }

    private func activateModifier(_ modifier: GameModifier, silent: Bool) {
        guard !activeModifiers.contains(modifier) else { return }
        activeModifiers.insert(modifier)
        switch modifier {
        case .inversion:
            core.inverted = true
        case .multiCore:
            var second = PulseColor.random(using: &rng)
            if second == core.color { second = second.opposite }
            core.secondColor = second
        case .fakeCore:
            spawnFakeCores()
        case .speedBurst:
            surgeTimer = 3.5
        case .fog:
            fogTimer = 3.5
        case .chameleon:
            break
        }
        if !silent {
            onFeedback?(.modifierActivated(modifier))
        }
    }

    private func spawnFakeCores() {
        let positions = [
            CGPoint(x: fieldSize.width * 0.18, y: fieldSize.height * 0.22),
            CGPoint(x: fieldSize.width * 0.82, y: fieldSize.height * 0.24),
            CGPoint(x: fieldSize.width * 0.5, y: fieldSize.height * 0.62),
        ]
        for position in positions {
            nextID += 1
            fakeCores.append(FakeCore(id: nextID, position: position, color: PulseColor.random(using: &rng), driftPhase: rng.double(in: 0...6.28)))
        }
    }

    private func updateSpawning(_ dt: Double) {
        spawnTimer -= dt
        if spawnTimer <= 0 {
            spawnPulse()
            let interval = balance.spawnInterval(at: elapsed)
            let jitter = rng.double(in: 0.82...1.18)
            spawnTimer = interval * jitter
            if activeModifiers.contains(.speedBurst) && surge > 1.2 && rng.bool(probability: 0.5) {
                spawnPulse()
            }
        }
    }

    private func spawnPulse() {
        let edge = SpawnEdge.allCases[Int(rng.next(upperBound: UInt64(SpawnEdge.allCases.count)))]
        let origin = originPoint(for: edge)
        let valid = Array(core.validColors)
        let pickValid = rng.bool(probability: balance.matchProbability)
        var color: PulseColor
        if pickValid, let chosen = valid.randomElement(using: &rng) {
            color = chosen
        } else {
            color = PulseColor.random(using: &rng)
        }
        let dx = corePosition.x - origin.x
        let dy = corePosition.y - origin.y
        let length = max(0.0001, hypot(dx, dy))
        let unit = CGPoint(x: dx / length, y: dy / length)
        let speed = balance.pulseSpeed(at: elapsed) * Double(fieldSize.height)

        var isChameleon = false
        var chameleonNext = color
        if activeModifiers.contains(.chameleon) && rng.bool(probability: 0.34) {
            isChameleon = true
            chameleonNext = PulseColor.random(using: &rng)
            if chameleonNext == color { chameleonNext = chameleonNext.opposite }
        }

        nextID += 1
        let pulse = Pulse(
            id: nextID,
            color: color,
            origin: origin,
            unit: unit,
            progress: 0,
            speed: speed,
            isChameleon: isChameleon,
            chameleonNext: chameleonNext,
            chameleonAt: rng.double(in: 0.45...0.7),
            chameleonResolved: false,
            spawnEdge: edge,
            wobblePhase: rng.double(in: 0...6.28),
            bornAt: elapsed)
        pulses.append(pulse)
        initialDistance[pulse.id] = Double(length)
    }

    private func originPoint(for edge: SpawnEdge) -> CGPoint {
        let w = fieldSize.width
        let h = fieldSize.height
        let margin = pulseRadius * 1.5
        switch edge {
        case .bottom:
            return CGPoint(x: CGFloat(rng.double(in: Double(w * 0.2)...Double(w * 0.8))), y: h + margin)
        case .left:
            return CGPoint(x: -margin, y: CGFloat(rng.double(in: Double(h * 0.35)...Double(h * 0.85))))
        case .right:
            return CGPoint(x: w + margin, y: CGFloat(rng.double(in: Double(h * 0.35)...Double(h * 0.85))))
        case .bottomLeft:
            return CGPoint(x: -margin, y: h + margin)
        case .bottomRight:
            return CGPoint(x: w + margin, y: h + margin)
        }
    }

    private func recomputeDistance(for id: Int, origin: CGPoint) {
        let dx = corePosition.x - origin.x
        let dy = corePosition.y - origin.y
        initialDistance[id] = Double(hypot(dx, dy))
    }

    private func updatePulses(_ dt: Double) {
        var survivors: [Pulse] = []
        survivors.reserveCapacity(pulses.count)
        for var pulse in pulses {
            let moveSpeed = pulse.speed * surge
            pulse.origin.x += pulse.unit.x * moveSpeed * dt
            pulse.origin.y += pulse.unit.y * moveSpeed * dt
            let dx = corePosition.x - pulse.origin.x
            let dy = corePosition.y - pulse.origin.y
            let dist = hypot(dx, dy)
            let initial = initialDistance[pulse.id] ?? Double(dist)
            pulse.progress = max(0, min(1, 1 - Double(dist) / max(0.0001, initial)))

            if pulse.isChameleon && !pulse.chameleonResolved && pulse.progress >= pulse.chameleonAt {
                pulse.color = pulse.chameleonNext
                pulse.chameleonResolved = true
            }

            if dist <= arrivalRadius {
                if core.validColors.contains(pulse.color) && configuration.canFail {
                    finish(reason: .missed)
                    pulses = survivors
                    return
                }
                initialDistance[pulse.id] = nil
                warned.remove(pulse.id)
                continue
            }

            if core.validColors.contains(pulse.color) && !warned.contains(pulse.id) && dist <= Double(arrivalRadius) * 1.9 {
                warned.insert(pulse.id)
                onFeedback?(.nearMiss)
            }
            survivors.append(pulse)
        }
        pulses = survivors
    }

    private func updateFakeCores(_ dt: Double) {
        for index in fakeCores.indices {
            fakeCores[index].driftPhase += dt
        }
    }

    private func decayEffects(_ dt: Double) {
        shiftFlash = max(0, shiftFlash - dt * 2.2)
        hitFlash = max(0, hitFlash - dt * 3.5)
        failFlash = max(0, failFlash - dt * 1.6)
        let now = elapsed
        bursts.removeAll { now - $0.born > 0.55 }
        floatingScores.removeAll { now - $0.born > 0.85 }
    }

    func tap(at point: CGPoint) {
        guard phase == .running else { return }
        taps += 1
        var bestIndex: Int?
        var bestDistance = Double.greatestFiniteMagnitude
        for (index, pulse) in pulses.enumerated() {
            let d = hypot(Double(point.x - pulse.origin.x), Double(point.y - pulse.origin.y))
            if d <= Double(hitRadius) + Double(pulseRadius) && d < bestDistance {
                bestDistance = d
                bestIndex = index
            }
        }
        guard let index = bestIndex else { return }
        let pulse = pulses[index]
        if core.validColors.contains(pulse.color) {
            registerHit(pulse, at: index)
        } else {
            registerWrong(pulse, at: index)
        }
    }

    private func registerHit(_ pulse: Pulse, at index: Int) {
        correctTaps += 1
        matches += 1
        matchColorCounts[pulse.color.rawValue, default: 0] += 1
        streak += 1
        bestStreak = max(bestStreak, streak)
        let dx = corePosition.x - pulse.origin.x
        let dy = corePosition.y - pulse.origin.y
        let dist = hypot(dx, dy)
        let late = dist <= Double(arrivalRadius) * 2.4
        let base = balance.baseHitScore + (late ? balance.lateWindowBonus : 0)
        let gained = base * multiplier
        rawScore += Double(gained)
        hitFlash = 1
        nextID += 1
        bursts.append(HitBurst(id: nextID, position: pulse.origin, color: pulse.color, born: elapsed, isFail: false, radius: pulseRadius))
        nextID += 1
        floatingScores.append(FloatingScore(id: nextID, position: pulse.origin, value: gained, born: elapsed, color: pulse.color))
        initialDistance[pulse.id] = nil
        warned.remove(pulse.id)
        pulses.remove(at: index)
        onFeedback?(.hit(streak: streak))
    }

    private func registerWrong(_ pulse: Pulse, at index: Int) {
        if configuration.canFail {
            nextID += 1
            bursts.append(HitBurst(id: nextID, position: pulse.origin, color: pulse.color, born: elapsed, isFail: true, radius: pulseRadius))
            finish(reason: .wrongColor)
        } else {
            streak = 0
            failFlash = 0.5
            nextID += 1
            bursts.append(HitBurst(id: nextID, position: pulse.origin, color: pulse.color, born: elapsed, isFail: true, radius: pulseRadius))
            initialDistance[pulse.id] = nil
            pulses.remove(at: index)
        }
    }

    private func finish(reason: RunEndReason) {
        guard phase != .finished else { return }
        phase = .finished
        endReason = reason
        failFlash = 1
        onFeedback?(.gameOver(reason))
    }

    func makeResult() -> RunResult {
        let currency = Int(Double(score) / 100.0 * balance.currencyPerHundredScore + elapsed * balance.currencyPerSurvivalSecond)
        return RunResult(
            modeID: configuration.mode.recordKey,
            modeTitle: configuration.mode.title,
            modifiers: Array(activeModifiers).sorted { $0.rawValue < $1.rawValue },
            score: score,
            survival: elapsed,
            bestStreak: bestStreak,
            matches: matches,
            taps: taps,
            correctTaps: correctTaps,
            currency: max(configuration.isScored ? 1 : 0, currency),
            date: Date(),
            matchesByColor: matchColorCounts)
    }

    private var matchColorCounts: [Int: Int] = [:]
}
