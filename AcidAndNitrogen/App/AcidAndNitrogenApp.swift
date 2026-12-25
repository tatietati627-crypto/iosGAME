import SwiftUI

@main
struct AcidAndNitrogenApp: App {
    @StateObject private var gameState = GameState()

    var body: some Scene {
        WindowGroup {
            RootView(gameState: gameState)
                .statusBarHidden(true)
                .preferredColorScheme(.dark)
        }
    }
}
