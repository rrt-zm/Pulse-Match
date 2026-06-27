import CoreGraphics

struct HitBurst: Identifiable {
    let id: Int
    var position: CGPoint
    var color: PulseColor
    var born: Double
    var isFail: Bool
    var radius: CGFloat
}

struct FloatingScore: Identifiable {
    let id: Int
    var position: CGPoint
    var value: Int
    var born: Double
    var color: PulseColor
}
