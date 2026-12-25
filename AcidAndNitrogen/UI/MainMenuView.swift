import SwiftUI

struct MainMenuView: View {
    @ObservedObject var gameState: GameState
    @State private var pulse = false
    @State private var drift = false

    var body: some View {
        ZStack {
            Image("bg_menu")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
                .overlay(
                    LinearGradient(
                        colors: [Color.black.opacity(0.45), Color.black.opacity(0.25), Color.black.opacity(0.62)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Ambient glowing orbs
            GeometryReader { geo in
                Circle()
                    .fill(GameTheme.acidPurple.opacity(0.32))
                    .frame(width: 240, height: 240)
                    .blur(radius: 60)
                    .position(x: geo.size.width * 0.16, y: drift ? geo.size.height * 0.42 : geo.size.height * 0.56)

                Circle()
                    .fill(GameTheme.nitrogenGreen.opacity(0.28))
                    .frame(width: 240, height: 240)
                    .blur(radius: 60)
                    .position(x: geo.size.width * 0.84, y: drift ? geo.size.height * 0.58 : geo.size.height * 0.42)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 18) {
                Spacer()

                // Original stylized title emblem
                VStack(spacing: 6) {
                    HStack(spacing: 12) {
                        Text("ACID")
                            .font(.system(size: 46, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, GameTheme.acidGlow, GameTheme.acidPurple],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: GameTheme.acidPurple.opacity(0.9), radius: pulse ? 18 : 10)

                        Text("&")
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        Text("NITROGEN")
                            .font(.system(size: 46, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, GameTheme.nitrogenGreen, GameTheme.nitrogenCyan],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: GameTheme.nitrogenGreen.opacity(0.9), radius: pulse ? 18 : 10)
                    }
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                    Text("COOPERATIVE PUZZLE PLATFORMER")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .tracking(4.0)
                        .foregroundColor(.white.opacity(0.82))
                }
                .scaleEffect(pulse ? 1.02 : 0.99)

                // Primary action button
                Button {
                    let target = min(gameState.save.highestUnlockedLevel, LevelCatalog.levels.count)
                    gameState.startLevel(max(1, target))
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text(gameState.save.completedCount > 0 ? "CONTINUE" : "PLAY GAME")
                    }
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .frame(minWidth: 230)
                    .padding(.vertical, 4)
                }
                .buttonStyle(NeonButtonStyle(primary: GameTheme.acidPurple, secondary: GameTheme.nitrogenGreen))

                // Secondary menu actions
                HStack(spacing: 14) {
                    MenuPillButton(icon: "globe.europe.africa.fill", title: "WORLDS", color: GameTheme.nitrogenCyan) {
                        SoundManager.shared.play(.click)
                        gameState.screen = .worlds
                    }
                    MenuPillButton(icon: "sparkles", title: "RELICS", color: GameTheme.gold) {
                        SoundManager.shared.play(.click)
                        gameState.screen = .collectibles
                    }
                    MenuPillButton(icon: "gearshape.fill", title: "SETTINGS", color: GameTheme.acidGlow) {
                        SoundManager.shared.play(.click)
                        gameState.screen = .settings
                    }
                }

                Spacer()

                // Compact progress summary strip
                HStack(spacing: 22) {
                    Label("\(gameState.save.completedCount)/\(LevelCatalog.levels.count)", systemImage: "flag.checkered")
                    Label("\(gameState.save.totalStars)/\(LevelCatalog.levels.count * 3)", systemImage: "star.fill")
                        .foregroundColor(GameTheme.gold)
                    Label("\(gameState.save.totalCollectiblesFound)/\(LevelCatalog.allCollectibleCount)", systemImage: "diamond.fill")
                        .foregroundColor(GameTheme.nitrogenCyan)
                    Label("\(gameState.save.totalSecretsFound)/\(LevelCatalog.levels.count)", systemImage: "eye.fill")
                        .foregroundColor(GameTheme.acidGlow)
                }
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.92))
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.black.opacity(0.5)))
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) {
                drift = true
            }
        }
    }
}

private struct MenuPillButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.58))
                    .overlay(Capsule().stroke(color.opacity(0.65), lineWidth: 1.4))
            )
        }
    }
}
