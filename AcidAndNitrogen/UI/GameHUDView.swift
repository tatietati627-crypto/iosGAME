import SwiftUI

struct GameHUDView: View {
    let level: LevelDefinition
    @ObservedObject var gameState: GameState
    @ObservedObject var controller: GameSceneController

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack(spacing: 12) {
                Button {
                    SoundManager.shared.play(.click)
                    gameState.overlay = .paused
                } label: {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.black.opacity(0.58)).overlay(Circle().stroke(Color.white.opacity(0.28), lineWidth: 1.4)))
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("LVL \(level.id) · \(level.name)")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text(GameTheme.formatTime(gameState.hud.elapsedTime))
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(GameTheme.nitrogenCyan)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.black.opacity(0.55)))

                Spacer()

                // Collectibles & Secret pill
                HStack(spacing: 10) {
                    Label("\(gameState.hud.crystalsCollected)/\(gameState.hud.totalCrystals)", systemImage: "diamond.fill")
                        .foregroundColor(GameTheme.nitrogenCyan)
                    if gameState.hud.secretFound {
                        Image(systemName: "eye.fill")
                            .foregroundColor(GameTheme.gold)
                    }
                }
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.black.opacity(0.55)))

                // Mode toggle (1P Switch / 2P Co-op)
                Button {
                    SoundManager.shared.play(.click)
                    gameState.setControlMode(gameState.save.controlMode == .switchHero ? .splitCoop : .switchHero)
                } label: {
                    Text(gameState.save.controlMode == .switchHero ? "1P" : "2P")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.black.opacity(0.58)).overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1.2)))
                }

                Button {
                    gameState.restartLevel()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 15, weight: .black))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.black.opacity(0.58)).overlay(Circle().stroke(Color.white.opacity(0.28), lineWidth: 1.4)))
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)

            // Transient status hint banner
            if let msg = gameState.hud.statusMessage {
                Text(msg)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.black.opacity(0.66)).overlay(Capsule().stroke(GameTheme.acidGlow.opacity(0.5), lineWidth: 1)))
                    .padding(.top, 8)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            Spacer()

            // Adaptive bottom touch controls
            if gameState.save.controlMode == .switchHero {
                singlePlayerControls
            } else {
                splitCoopControls
            }
        }
        .padding(.bottom, 12)
        .ignoresSafeArea(.keyboard)
    }

    private var singlePlayerControls: some View {
        let hero = gameState.hud.activeHero
        let accent = hero == .acid ? GameTheme.acidPurple : GameTheme.nitrogenGreen
        let cooldown = hero == .acid ? gameState.hud.abilityCooldownAcid : gameState.hud.abilityCooldownNitrogen

        return HStack(alignment: .bottom) {
            // Left / Right D-pad
            HStack(spacing: 14) {
                HoldTouchButton(systemImage: "chevron.left", color: accent, size: 62) { pressed in
                    controller.setMove(hero, left: pressed, right: nil)
                }
                HoldTouchButton(systemImage: "chevron.right", color: accent, size: 62) { pressed in
                    controller.setMove(hero, left: nil, right: pressed)
                }
            }

            Spacer()

            // Hero switch button in center
            Button {
                // Stop previous hero momentum cleanly on switch
                controller.setMove(hero, left: false, right: false)
                controller.switchActiveHero()
            } label: {
                HStack(spacing: 8) {
                    Circle()
                        .fill(hero == .acid ? GameTheme.acidPurple : GameTheme.nitrogenGreen)
                        .frame(width: 12, height: 12)
                    Text(hero.displayName)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.68))
                        .overlay(Capsule().stroke(accent, lineWidth: 2))
                )
            }

            Spacer()

            // Ability + Jump
            HStack(spacing: 14) {
                Button {
                    controller.triggerAbility(hero)
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: hero == .acid ? "drop.fill" : "snowflake")
                            .font(.system(size: 20, weight: .black))
                        Text(hero == .acid ? "DISSOLVE" : "ICE")
                            .font(.system(size: 8, weight: .black, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(
                        Circle()
                            .fill(accent.opacity(cooldown > 0 ? 0.25 : 0.65))
                            .overlay(Circle().stroke(Color.white.opacity(0.65), lineWidth: 2))
                    )
                }

                Button {
                    controller.triggerJump(hero)
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                        .frame(width: 68, height: 68)
                        .background(
                            Circle()
                                .fill(accent.opacity(0.75))
                                .overlay(Circle().stroke(Color.white.opacity(0.8), lineWidth: 2.2))
                                .shadow(color: accent.opacity(0.6), radius: 8)
                        )
                }
            }
        }
        .padding(.horizontal, 22)
    }

    private var splitCoopControls: some View {
        HStack(alignment: .bottom) {
            // ACID pad (left side)
            HStack(spacing: 8) {
                HoldTouchButton(systemImage: "chevron.left", color: GameTheme.acidPurple, size: 48) { p in
                    controller.setMove(.acid, left: p, right: nil)
                }
                HoldTouchButton(systemImage: "chevron.right", color: GameTheme.acidPurple, size: 48) { p in
                    controller.setMove(.acid, left: nil, right: p)
                }
                MiniActionButton(icon: "arrow.up", color: GameTheme.acidPurple) {
                    controller.triggerJump(.acid)
                }
                MiniActionButton(icon: "drop.fill", color: GameTheme.acidGlow) {
                    controller.triggerAbility(.acid)
                }
            }

            Spacer()

            // NITROGEN pad (right side)
            HStack(spacing: 8) {
                MiniActionButton(icon: "snowflake", color: GameTheme.nitrogenCyan) {
                    controller.triggerAbility(.nitrogen)
                }
                MiniActionButton(icon: "arrow.up", color: GameTheme.nitrogenGreen) {
                    controller.triggerJump(.nitrogen)
                }
                HoldTouchButton(systemImage: "chevron.left", color: GameTheme.nitrogenGreen, size: 48) { p in
                    controller.setMove(.nitrogen, left: p, right: nil)
                }
                HoldTouchButton(systemImage: "chevron.right", color: GameTheme.nitrogenGreen, size: 48) { p in
                    controller.setMove(.nitrogen, left: nil, right: p)
                }
            }
        }
        .padding(.horizontal, 16)
    }
}

private struct HoldTouchButton: View {
    let systemImage: String
    let color: Color
    let size: CGFloat
    let onChange: (Bool) -> Void

    @State private var isPressed = false

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.36, weight: .black))
            .foregroundColor(.white)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(color.opacity(isPressed ? 0.85 : 0.42))
                    .overlay(Circle().stroke(Color.white.opacity(isPressed ? 0.95 : 0.55), lineWidth: 2))
            )
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed {
                            isPressed = true
                            onChange(true)
                        }
                    }
                    .onEnded { _ in
                        isPressed = false
                        onChange(false)
                    }
            )
    }
}

private struct MiniActionButton: View {
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .black))
                .foregroundColor(.white)
                .frame(width: 48, height: 48)
                .background(
                    Circle()
                        .fill(color.opacity(0.68))
                        .overlay(Circle().stroke(Color.white.opacity(0.7), lineWidth: 1.8))
                )
        }
    }
}
