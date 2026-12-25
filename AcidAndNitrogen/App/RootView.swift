import SwiftUI

struct RootView: View {
    @ObservedObject var gameState: GameState
    @StateObject private var sceneController = GameSceneController()

    var body: some View {
        ZStack {
            switch gameState.screen {
            case .menu:
                MainMenuView(gameState: gameState)
                    .transition(.opacity)
            case .worlds:
                WorldSelectView(gameState: gameState)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .levels(let worldId):
                LevelSelectView(worldId: worldId, gameState: gameState)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            case .collectibles:
                CollectiblesView(gameState: gameState)
                    .transition(.opacity)
            case .settings:
                SettingsView(gameState: gameState)
                    .transition(.opacity)
            case .game(let levelId):
                let level = LevelCatalog.level(byId: levelId)
                ZStack {
                    GameSceneHostView(
                        level: level,
                        gameState: gameState,
                        controller: sceneController,
                        resetToken: gameState.sceneResetToken
                    )
                    .ignoresSafeArea()

                    GameHUDView(
                        level: level,
                        gameState: gameState,
                        controller: sceneController
                    )

                    switch gameState.overlay {
                    case .none:
                        EmptyView()
                    case .paused:
                        PauseOverlayView(gameState: gameState)
                    case .levelComplete(let result):
                        LevelCompleteOverlayView(result: result, gameState: gameState)
                    case .gameOver(let reason):
                        GameOverOverlayView(reason: reason, gameState: gameState)
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.24), value: gameState.screen)
        .animation(.easeInOut(duration: 0.2), value: gameState.overlay)
    }
}
