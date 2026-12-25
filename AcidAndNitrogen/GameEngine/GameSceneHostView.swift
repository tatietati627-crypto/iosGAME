import SwiftUI
import SpriteKit

struct GameSceneHostView: UIViewRepresentable {
    let level: LevelDefinition
    let gameState: GameState
    let controller: GameSceneController
    let resetToken: UUID

    func makeUIView(context: Context) -> SKView {
        let view = SKView()
        view.ignoresSiblingOrder = true
        view.isMultipleTouchEnabled = true
        view.preferredFramesPerSecond = 60
        view.backgroundColor = .black

        let scene = GameScene(level: level, gameState: gameState)
        controller.activeScene = scene
        context.coordinator.lastToken = resetToken
        view.presentScene(scene)
        return view
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        if context.coordinator.lastToken != resetToken {
            context.coordinator.lastToken = resetToken
            let scene = GameScene(level: level, gameState: gameState)
            controller.activeScene = scene
            uiView.presentScene(scene, transition: SKTransition.crossFade(withDuration: 0.25))
        }
        if case .paused = gameState.overlay {
            uiView.isPaused = true
        } else {
            uiView.isPaused = false
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var lastToken: UUID?
    }
}
