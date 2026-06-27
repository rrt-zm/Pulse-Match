import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case home
    case modes
    case themes
    case profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .modes: return "Play"
        case .themes: return "Themes"
        case .profile: return "Profile"
        }
    }

    var glyph: String {
        switch self {
        case .home: return "house.fill"
        case .modes: return "gamecontroller.fill"
        case .themes: return "paintpalette.fill"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

@Observable
@MainActor
final class AppRouter {
    var selectedTab: AppTab = .home
    var activeConfiguration: RunConfiguration?
    var showOnboarding: Bool = false
    var pendingResult: RunResult?
    var pendingDigest: RunDigest?

    func start(_ configuration: RunConfiguration) {
        pendingResult = nil
        pendingDigest = nil
        activeConfiguration = configuration
    }

    func finishRun(result: RunResult, digest: RunDigest) {
        pendingResult = result
        pendingDigest = digest
    }

    func dismissRun() {
        activeConfiguration = nil
        pendingResult = nil
        pendingDigest = nil
    }
}
