import SwiftUI

struct WorldSelectView: View {
    @ObservedObject var gameState: GameState

    var body: some View {
        ZStack {
            Image("bg_menu")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
                .blur(radius: 10)
                .overlay(Color.black.opacity(0.62))

            VStack(spacing: 16) {
                // Header
                HStack {
                    Button {
                        SoundManager.shared.play(.click)
                        gameState.screen = .menu
                    } label: {
                        Label("MENU", systemImage: "chevron.left")
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.white.opacity(0.14)))
                    }

                    Spacer()

                    Text("SELECT WORLD")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(GameTheme.titleGradient)

                    Spacer()

                    Color.clear.frame(width: 84, height: 1)
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(LevelCatalog.worlds) { world in
                            WorldCardView(world: world, gameState: gameState) {
                                SoundManager.shared.play(.click)
                                gameState.screen = .levels(worldId: world.id)
                            }
                        }
                    }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 8)
                }

                Spacer(minLength: 10)
            }
        }
    }
}

private struct WorldCardView: View {
    let world: WorldDefinition
    @ObservedObject var gameState: GameState
    let onTap: () -> Void

    private var completedInWorld: Int {
        world.levelIds.filter { gameState.progress(for: $0).completed }.count
    }

    private var starsInWorld: Int {
        world.levelIds.reduce(0) { $0 + gameState.progress(for: $1).stars }
    }

    private var isUnlocked: Bool {
        world.levelIds.contains { gameState.isLevelUnlocked($0) }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    Image(world.backgroundAsset)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 245, height: 145)
                        .clipped()
                        .overlay(
                            LinearGradient(
                                colors: [Color.clear, Color.black.opacity(0.65)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    if !isUnlocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Circle().fill(Color.black.opacity(0.65)))
                            .padding(10)
                    } else {
                        Text("WORLD \(world.id)")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(GameTheme.color(hex: world.accentHex).opacity(0.85)))
                            .padding(10)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(world.name)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text(world.subtitle)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.72))

                    HStack {
                        Label("\(completedInWorld)/\(world.levelIds.count)", systemImage: "flag.fill")
                            .foregroundColor(GameTheme.nitrogenGreen)
                        Spacer()
                        Label("\(starsInWorld)/\(world.levelIds.count * 3)", systemImage: "star.fill")
                            .foregroundColor(GameTheme.gold)
                    }
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .padding(.top, 4)
                }
                .padding(14)
            }
            .frame(width: 245)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(red: 0.08, green: 0.09, blue: 0.18).opacity(0.92))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(GameTheme.color(hex: world.accentHex).opacity(isUnlocked ? 0.8 : 0.25), lineWidth: 2)
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .opacity(isUnlocked ? 1.0 : 0.72)
        }
        .buttonStyle(.plain)
    }
}
