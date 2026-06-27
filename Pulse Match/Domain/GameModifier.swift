import Foundation

enum GameModifier: String, CaseIterable, Codable, Identifiable, Hashable {
    case chameleon
    case fakeCore
    case inversion
    case speedBurst
    case multiCore
    case fog

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chameleon: return "Chameleon"
        case .fakeCore: return "Fake Cores"
        case .inversion: return "Inversion"
        case .speedBurst: return "Speed Burst"
        case .multiCore: return "Multi Core"
        case .fog: return "Fog Flash"
        }
    }

    var subtitle: String {
        switch self {
        case .chameleon: return "Pulses shift color mid-flight"
        case .fakeCore: return "Decoy cores glow at the edges"
        case .inversion: return "Tap the opposite color"
        case .speedBurst: return "Sudden surges of velocity"
        case .multiCore: return "A second core splits the field"
        case .fog: return "Periodic flashes dim the field"
        }
    }

    var glyph: String {
        switch self {
        case .chameleon: return "lizard.fill"
        case .fakeCore: return "circle.dashed"
        case .inversion: return "arrow.triangle.2.circlepath"
        case .speedBurst: return "bolt.fill"
        case .multiCore: return "circle.grid.2x1.fill"
        case .fog: return "cloud.fog.fill"
        }
    }

    var unlockScore: Int {
        switch self {
        case .chameleon: return 0
        case .inversion: return 600
        case .fakeCore: return 1500
        case .speedBurst: return 3000
        case .fog: return 5000
        case .multiCore: return 8000
        }
    }

    var introTime: Double {
        switch self {
        case .chameleon: return 18
        case .inversion: return 32
        case .fakeCore: return 26
        case .speedBurst: return 14
        case .fog: return 44
        case .multiCore: return 55
        }
    }

    static var endlessOrder: [GameModifier] {
        [.speedBurst, .chameleon, .fakeCore, .inversion, .fog, .multiCore]
    }
}
