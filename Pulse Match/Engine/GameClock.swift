import QuartzCore

final class GameClock {
    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0
    private let onTick: (Double) -> Void

    init(onTick: @escaping (Double) -> Void) {
        self.onTick = onTick
    }

    var isRunning: Bool { displayLink != nil }

    func start() {
        guard displayLink == nil else { return }
        lastTimestamp = 0
        let link = CADisplayLink(target: ClockProxy(self), selector: #selector(ClockProxy.step(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        lastTimestamp = 0
    }

    fileprivate func handle(timestamp: CFTimeInterval) {
        if lastTimestamp == 0 {
            lastTimestamp = timestamp
            return
        }
        let delta = timestamp - lastTimestamp
        lastTimestamp = timestamp
        onTick(min(delta, 0.05))
    }
}

private final class ClockProxy {
    weak var clock: GameClock?
    init(_ clock: GameClock) { self.clock = clock }

    @objc func step(_ link: CADisplayLink) {
        clock?.handle(timestamp: link.timestamp)
    }
}
