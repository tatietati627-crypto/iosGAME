import Foundation
import Combine

final class GameState: ObservableObject {
    @Published var screen: AppScreen = .menu
    @Published var overlay: GameOverlay = .none
    @Published var save: SaveData
    @Published var hud = HudSnapshot()
    @Published var currentLevelId: Int = 1
    @Published var sceneResetToken: UUID = UUID()

    private let saveKey = "com.acidandnitrogen.save.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(SaveData.self, from: data) {
            self.save = decoded
        } else {
            self.save = SaveData()
        }
        SoundManager.shared.soundEnabled = save.soundEnabled
        SoundManager.shared.hapticsEnabled = save.hapticsEnabled
    }

    func persist() {
        if let encoded = try? JSONEncoder().encode(save) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
        SoundManager.shared.soundEnabled = save.soundEnabled
        SoundManager.shared.hapticsEnabled = save.hapticsEnabled
    }

    func isLevelUnlocked(_ levelId: Int) -> Bool {
        levelId <= save.highestUnlockedLevel
    }

    func progress(for levelId: Int) -> LevelProgress {
        save.levelProgress[levelId] ?? LevelProgress()
    }

    func startLevel(_ levelId: Int) {
        currentLevelId = levelId
        overlay = .none
        let level = LevelCatalog.level(byId: levelId)
        hud = HudSnapshot(
            activeHero: .acid,
            elapsedTime: 0,
            crystalsCollected: 0,
            totalCrystals: level.collectibles.count,
            secretFound: false,
            acidAtExit: false,
            nitrogenAtExit: false
        )
        sceneResetToken = UUID()
        screen = .game(levelId: levelId)
        SoundManager.shared.play(.click)
    }

    func restartLevel() {
        startLevel(currentLevelId)
    }

    func nextLevel() {
        let nextId = currentLevelId + 1
        if LevelCatalog.levels.contains(where: { $0.id == nextId }) {
            startLevel(nextId)
        } else {
            overlay = .none
            screen = .worlds
        }
    }

    func recordLevelComplete(
        levelId: Int,
        elapsedTime: TimeInterval,
        collectedIds: Set<String>,
        totalCollectibles: Int,
        secretFound: Bool
    ) {
        let level = LevelCatalog.level(byId: levelId)
        var stars = 1
        if collectedIds.count >= max(1, totalCollectibles - 1) || secretFound {
            stars += 1
        }
        if elapsedTime <= level.parTime {
            stars += 1
        }

        var existing = save.levelProgress[levelId] ?? LevelProgress()
        let isNewBest = existing.bestTime == nil || elapsedTime < (existing.bestTime ?? .greatestFiniteMagnitude)
        existing.completed = true
        existing.bestTime = min(existing.bestTime ?? elapsedTime, elapsedTime)
        existing.stars = max(existing.stars, stars)
        existing.collectedIds.formUnion(collectedIds)
        existing.secretFound = existing.secretFound || secretFound
        save.levelProgress[levelId] = existing

        if levelId + 1 <= LevelCatalog.levels.count {
            save.highestUnlockedLevel = max(save.highestUnlockedLevel, levelId + 1)
        }

        persist()

        let result = LevelResult(
            levelId: levelId,
            elapsedTime: elapsedTime,
            crystalsCollected: collectedIds.count,
            totalCrystals: totalCollectibles,
            secretFound: secretFound,
            stars: stars,
            isNewBestTime: isNewBest
        )
        overlay = .levelComplete(result)
        SoundManager.shared.play(.portal)
        SoundManager.shared.hapticSuccess()
    }

    func recordGameOver(reason: String) {
        overlay = .gameOver(reason: reason)
        SoundManager.shared.play(.hurt)
        SoundManager.shared.hapticError()
    }

    func resetAllProgress() {
        save = SaveData(
            highestUnlockedLevel: 1,
            levelProgress: [:],
            soundEnabled: save.soundEnabled,
            musicEnabled: save.musicEnabled,
            hapticsEnabled: save.hapticsEnabled,
            controlMode: save.controlMode
        )
        persist()
    }

    func toggleSound() {
        save.soundEnabled.toggle()
        persist()
    }

    func toggleMusic() {
        save.musicEnabled.toggle()
        persist()
    }

    func toggleHaptics() {
        save.hapticsEnabled.toggle()
        persist()
    }

    func setControlMode(_ mode: ControlMode) {
        save.controlMode = mode
        persist()
    }
}
