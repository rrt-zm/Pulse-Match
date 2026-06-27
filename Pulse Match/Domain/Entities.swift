import CoreGraphics
import Foundation

struct Pulse: Identifiable {
    let id: Int
    var color: PulseColor
    var origin: CGPoint
    var unit: CGPoint
    var progress: Double
    var speed: Double
    var isChameleon: Bool
    var chameleonNext: PulseColor
    var chameleonAt: Double
    var chameleonResolved: Bool
    var spawnEdge: SpawnEdge
    var wobblePhase: Double
    var bornAt: Double

    var requiresChameleonShimmer: Bool { isChameleon && !chameleonResolved }
}

enum SpawnEdge: Int, CaseIterable {
    case bottom
    case left
    case right
    case bottomLeft
    case bottomRight
}

struct CoreState {
    var color: PulseColor
    var nextColor: PulseColor
    var secondColor: PulseColor?
    var timeToShift: Double
    var cadence: Double
    var beatPhase: Double
    var isTelegraphing: Bool
    var inverted: Bool

    var validColors: Set<PulseColor> {
        var set: Set<PulseColor> = [inverted ? color.opposite : color]
        if let second = secondColor {
            set.insert(inverted ? second.opposite : second)
        }
        return set
    }

    var displayColors: [PulseColor] {
        if let second = secondColor { return [color, second] }
        return [color]
    }
}

struct FakeCore: Identifiable {
    let id: Int
    var position: CGPoint
    var color: PulseColor
    var driftPhase: Double
}

enum RunEndReason {
    case wrongColor
    case missed
    case manualQuit

    var headline: String {
        switch self {
        case .wrongColor: return "Wrong Pulse"
        case .missed: return "Missed a Match"
        case .manualQuit: return "Run Ended"
        }
    }

    var detail: String {
        switch self {
        case .wrongColor: return "You tapped a pulse that didn't match the core."
        case .missed: return "A matching pulse slipped past the core."
        case .manualQuit: return "You left the run early."
        }
    }
}

enum GameFeedback: Equatable {
    case hit(streak: Int)
    case colorShift
    case modifierActivated(GameModifier)
    case nearMiss
    case gameOver(RunEndReason)
    case spawnBurst
}

extension RunEndReason: Equatable {}
