import SwiftUI

struct PauseOverlayView: View {
    @ObservedObject var gameState: GameState

    var body: some View {
        ZStack {
            Color.black.opacity(0.58).ignoresSafeArea()
            GlassPanel(borderColor: GameTheme.nitrogenCyan) {
                VStack(spacing: 16) {
                    Text("PAUSED")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(GameTheme.titleGradient)

                    Button {
                        SoundManager.shared.play(.click)
                        gameState.overlay = .none
                    } label: {
                        Label("RESUME", systemImage: "play.fill")
                            .frame(minWidth: 190)
                    }
                    .buttonStyle(NeonButtonStyle(primary: GameTheme.nitrogenGreen, secondary: GameTheme.nitrogenCyan))

                    HStack(spacing: 12) {
                        Button {
                            gameState.restartLevel()
                        } label: {
                            Label("RESTART", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.white.opacity(0.14)))
                        }

                        Button {
                            SoundManager.shared.play(.click)
                            gameState.overlay = .none
                            gameState.screen = .worlds
                        } label: {
                            Label("WORLDS", systemImage: "globe")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.white.opacity(0.14)))
                        }
                    }

                    Button {
                        SoundManager.shared.play(.click)
                        gameState.overlay = .none
                        gameState.screen = .menu
                    } label: {
                        Text("MAIN MENU")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                .padding(28)
            }
        }
    }
}

struct LevelCompleteOverlayView: View {
    let result: LevelResult
    @ObservedObject var gameState: GameState

    var body: some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea()
            GlassPanel(borderColor: GameTheme.gold) {
                VStack(spacing: 16) {
                    Text("LEVEL COMPLETE!")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(GameTheme.titleGradient)

                    HStack(spacing: 14) {
                        ForEach(1...3, id: \.self) { idx in
                            Image(systemName: idx <= result.stars ? "star.fill" : "star")
                                .font(.system(size: 34))
                                .foregroundColor(idx <= result.stars ? GameTheme.gold : .white.opacity(0.25))
                                .shadow(color: idx <= result.stars ? GameTheme.gold.opacity(0.7) : .clear, radius: 10)
                        }
                    }

                    HStack(spacing: 22) {
                        VStack {
                            Text("TIME")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.65))
                            Text(GameTheme.formatTime(result.elapsedTime))
                                .font(.system(size: 18, weight: .black, design: .monospaced))
                                .foregroundColor(GameTheme.nitrogenCyan)
                        }
                        VStack {
                            Text("CRYSTALS")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.65))
                            Text("\(result.crystalsCollected)/\(result.totalCrystals)")
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .foregroundColor(GameTheme.acidGlow)
                        }
                        VStack {
                            Text("SECRET")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.65))
                            Image(systemName: result.secretFound ? "eye.fill" : "eye.slash")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(result.secretFound ? GameTheme.gold : .white.opacity(0.35))
                        }
                    }

                    HStack(spacing: 14) {
                        Button {
                            gameState.restartLevel()
                        } label: {
                            Label("REPLAY", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 11)
                                .background(Capsule().fill(Color.white.opacity(0.15)))
                        }

                        Button {
                            gameState.nextLevel()
                        } label: {
                            Label(result.levelId < LevelCatalog.levels.count ? "NEXT LEVEL" : "WORLDS", systemImage: "arrow.right")
                                .frame(minWidth: 160)
                        }
                        .buttonStyle(NeonButtonStyle(primary: GameTheme.acidPurple, secondary: GameTheme.nitrogenGreen))
                    }
                }
                .padding(28)
            }
        }
    }
}

struct GameOverOverlayView: View {
    let reason: String
    @ObservedObject var gameState: GameState

    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea()
            GlassPanel(borderColor: GameTheme.danger) {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 38))
                        .foregroundColor(GameTheme.danger)

                    Text("TRY AGAIN")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)

                    Text(reason)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.84))
                        .multilineTextAlignment(.center)

                    HStack(spacing: 14) {
                        Button {
                            gameState.overlay = .none
                            gameState.screen = .worlds
                        } label: {
                            Text("WORLDS")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 11)
                                .background(Capsule().fill(Color.white.opacity(0.15)))
                        }

                        Button {
                            gameState.restartLevel()
                        } label: {
                            Label("RETRY", systemImage: "arrow.counterclockwise")
                                .frame(minWidth: 150)
                        }
                        .buttonStyle(NeonButtonStyle(primary: GameTheme.danger, secondary: GameTheme.acidPurple))
                    }
                }
                .padding(28)
            }
        }
    }
}

struct CollectiblesView: View {
    @ObservedObject var gameState: GameState

    var body: some View {
        ZStack {
            Image("bg_crystal_caverns")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
                .blur(radius: 10)
                .overlay(Color.black.opacity(0.65))

            VStack(spacing: 16) {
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
                    Text("COLLECTIBLES & RELICS")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(GameTheme.titleGradient)
                    Spacer()
                    Text("\(gameState.save.totalCollectiblesFound)/\(LevelCatalog.allCollectibleCount)")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundColor(GameTheme.gold)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.black.opacity(0.55)))
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)

                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 14)], spacing: 14) {
                        ForEach(LevelCatalog.levels) { level in
                            let prog = gameState.progress(for: level.id)
                            GlassPanel(borderColor: prog.secretFound ? GameTheme.gold : Color.white.opacity(0.22), cornerRadius: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("LVL \(level.id) · \(level.name)")
                                        .font(.system(size: 14, weight: .black, design: .rounded))
                                        .foregroundColor(.white)
                                    HStack {
                                        Label("\(prog.collectedIds.count)/\(level.collectibles.count)", systemImage: "diamond.fill")
                                            .foregroundColor(GameTheme.nitrogenCyan)
                                        Spacer()
                                        Label(prog.secretFound ? "FOUND" : "HIDDEN", systemImage: prog.secretFound ? "eye.fill" : "eye.slash")
                                            .foregroundColor(prog.secretFound ? GameTheme.gold : .white.opacity(0.45))
                                    }
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                }
                                .padding(14)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

struct SettingsView: View {
    @ObservedObject var gameState: GameState
    @State private var confirmReset = false

    var body: some View {
        ZStack {
            Image("bg_menu")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
                .blur(radius: 12)
                .overlay(Color.black.opacity(0.68))

            VStack(spacing: 16) {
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
                    Text("SETTINGS")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(GameTheme.titleGradient)
                    Spacer()
                    Color.clear.frame(width: 84, height: 1)
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)

                GlassPanel(borderColor: GameTheme.acidGlow.opacity(0.6)) {
                    VStack(spacing: 14) {
                        SettingsToggleRow(title: "Sound Effects", icon: "speaker.wave.2.fill", isOn: Binding(
                            get: { gameState.save.soundEnabled },
                            set: { _ in gameState.toggleSound() }
                        ))
                        SettingsToggleRow(title: "Haptics", icon: "iphone.radiowaves.left.and.right", isOn: Binding(
                            get: { gameState.save.hapticsEnabled },
                            set: { _ in gameState.toggleHaptics() }
                        ))

                        HStack {
                            Label("Controls", systemImage: "gamecontroller.fill")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Spacer()
                            Picker("Controls", selection: Binding(
                                get: { gameState.save.controlMode },
                                set: { gameState.setControlMode($0) }
                            )) {
                                ForEach(ControlMode.allCases) { mode in
                                    Text(mode.label).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)
                            .frame(width: 210)
                        }

                        Divider().overlay(Color.white.opacity(0.2))

                        Button {
                            confirmReset = true
                        } label: {
                            Label("Reset All Progress", systemImage: "trash.fill")
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundColor(GameTheme.danger)
                        }
                        .alert("Reset Progress?", isPresented: $confirmReset) {
                            Button("Cancel", role: .cancel) {}
                            Button("Reset", role: .destructive) {
                                gameState.resetAllProgress()
                            }
                        } message: {
                            Text("This clears all completed levels, stars, best times, and relics.")
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: 460)
                }

                Spacer()
            }
        }
    }
}

private struct SettingsToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Label(title, systemImage: icon)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .tint(GameTheme.nitrogenGreen)
    }
}
