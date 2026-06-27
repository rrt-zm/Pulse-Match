import SwiftUI

enum PulseColor: Int, CaseIterable, Codable, Identifiable, Hashable {
    case red
    case blue
    case green
    case yellow

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .red: return "Red"
        case .blue: return "Blue"
        case .green: return "Green"
        case .yellow: return "Yellow"
        }
    }

    var glyph: String {
        switch self {
        case .red: return "circle.fill"
        case .blue: return "triangle.fill"
        case .green: return "square.fill"
        case .yellow: return "diamond.fill"
        }
    }

    var shape: PulseShape {
        switch self {
        case .red: return .circle
        case .blue: return .triangle
        case .green: return .square
        case .yellow: return .diamond
        }
    }

    var opposite: PulseColor {
        switch self {
        case .red: return .green
        case .green: return .red
        case .blue: return .yellow
        case .yellow: return .blue
        }
    }

    static func random(using rng: inout SeededGenerator) -> PulseColor {
        PulseColor(rawValue: Int(rng.next(upperBound: 4)))!
    }
}

enum PulseShape: Int, Codable, Hashable {
    case circle
    case triangle
    case square
    case diamond
}
