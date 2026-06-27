import SwiftUI
import UIKit

enum UIHaptic {
    static var enabled: Bool = true

    private static let generator = UIImpactFeedbackGenerator(style: .light)
    private static let selectionGenerator = UISelectionFeedbackGenerator()

    static func tap() {
        guard enabled else { return }
        generator.impactOccurred(intensity: 0.6)
    }

    static func select() {
        guard enabled else { return }
        selectionGenerator.selectionChanged()
    }
}
