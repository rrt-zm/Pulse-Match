import SwiftUI

@main
struct Pulse_MatchApp: App {
    @State private var store = GameStore()
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            LaunchRouterView()
                .environment(store)
                .environment(router)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
        }
    }
}
