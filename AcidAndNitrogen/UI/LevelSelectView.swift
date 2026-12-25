import SwiftUI

struct LevelSelectView: View {
    let worldId: Int
    @ObservedObject var gameState: GameState

    private var world: WorldDefinition { LevelCatalog.world(byId: worldId) }
    private var levels: [LevelDefinition] { LevelCatalog.levels(inWorld: worldId) }

    var body: some View {
        ZStack {
            Image(world.backgroundAsset)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
                .blur(radius: 8)
                .overlay(Color.black.opacity(0.60))

            VStack(spacing: 18) {
                HStack {
                    Button {
                        SoundManager.shared.play(.click)
                        gameState.screen = .worlds
                    } label: {
                        Label("WORLDS", systemImage: "chevron.left")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.white.opacity(0.14)))
                    }

                    Spacer()

                    VStack(spacing: 2) {
                        Text(world.name.uppercased())
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text(world.subtitle)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(GameTheme.color(hex: world.accentHex))
                    }

                    Spacer()
                    Color.clear.frame(width: 96, height: 1)
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)

                HStack(spacing: 22) {
                    ForEach(levels) { level in
                        LevelCardView(
                            level: level,
                            world: world,
                            progress: gameState.progress(for: level.id),
                            isUnlocked: gameState.isLevelUnlocked(level.id)
                        ) {
                            gameState.startLevel(level.id)
                        }
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
    }
}

private struct LevelCardView: View {
    let level: LevelDefinition
    let world: WorldDefinition
    let progress: LevelProgress
    let isUnlocked: Bool
    let onPlay: () -> Void

    var body: some View {
        Button {
            if isUnlocked { onPlay() }
        } label: {
            GlassPanel(borderColor: isUnlocked ? GameTheme.color(hex: world.accentHex) : Color.white.opacity(0.2), cornerRadius: 22) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("LEVEL \(level.id)")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(GameTheme.color(hex: world.accentHex))
                        Spacer()
                        if !isUnlocked {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.white.opacity(0.6))
                        } else if progress.completed {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(GameTheme.nitrogenGreen)
                        }
                    }

                    Text(level.name)
                        .font(.system(size: 21, weight: .black, design: .rounded))
                        .foregroundColor(.white)

                    Text(level.hint)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.76))
                        .lineLimit(2)

                    HStack(spacing: 6) {
                        ForEach(1...3, id: \.self) { idx in
                            Image(systemName: idx <= progress.stars ? "star.fill" : "star")
                                .foregroundColor(idx <= progress.stars ? GameTheme.gold : .white.opacity(0.25))
                        }
                        Spacer()
                        if let best = progress.bestTime {
                            Text(GameTheme.formatTime(best))
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(GameTheme.nitrogenCyan)
                        }
                    }

                    HStack(spacing: 12) {
                        Label("\(progress.collectedIds.count)/\(level.collectibles.count)", systemImage: "diamond.fill")
                            .foregroundColor(GameTheme.nitrogenCyan)
                        if progress.secretFound {
                            Label("SECRET", systemImage: "eye.fill")
                                .foregroundColor(GameTheme.gold)
                        }
                        Spacer()
                        Text(isUnlocked ? "PLAY" : "LOCKED")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(isUnlocked ? .white : .white.opacity(0.5))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(isUnlocked ? GameTheme.color(hex: world.accentHex) : Color.white.opacity(0.1)))
                    }
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .padding(18)
                .frame(width: 280)
            }
            .opacity(isUnlocked ? 1.0 : 0.65)
        }
        .buttonStyle(.plain)
        .disabled(!isUnlocked)
    }
}
