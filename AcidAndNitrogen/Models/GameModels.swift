import Foundation
import CoreGraphics

enum CharacterType: String, Codable, CaseIterable, Identifiable {
    case acid
    case nitrogen

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .acid: return "ACID"
        case .nitrogen: return "NITROGEN"
        }
    }

    var other: CharacterType {
        self == .acid ? .nitrogen : .acid
    }
}

enum ControlMode: String, Codable, CaseIterable, Identifiable {
    case switchHero = "switch"
    case splitCoop = "coop"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .switchHero: return "1P Switch"
        case .splitCoop: return "2P Co-op"
        }
    }
}

enum AppScreen: Equatable {
    case menu
    case worlds
    case levels(worldId: Int)
    case game(levelId: Int)
    case collectibles
    case settings
}

enum GameOverlay: Equatable {
    case none
    case paused
    case levelComplete(LevelResult)
    case gameOver(reason: String)
}

struct LevelResult: Equatable {
    let levelId: Int
    let elapsedTime: TimeInterval
    let crystalsCollected: Int
    let totalCrystals: Int
    let secretFound: Bool
    let stars: Int
    let isNewBestTime: Bool
}

struct WorldDefinition: Identifiable, Codable, Equatable {
    let id: Int
    let name: String
    let subtitle: String
    let backgroundAsset: String
    let accentHex: String
    let secondaryHex: String
    let platformTopHex: String
    let platformBodyHex: String
    let levelIds: [Int]
}

// MARK: - Level Geometry & Mechanics (World Coordinates: 1280 x 720 canonical canvas)

struct RectSpec: Codable, Equatable {
    let x: CGFloat      // center x
    let y: CGFloat      // center y
    let width: CGFloat
    let height: CGFloat
}

enum HazardKind: String, Codable {
    case acidPool       // ACID safe, NITROGEN harmed
    case cryoPool       // NITROGEN safe, ACID harmed
    case toxicSludge    // Both harmed
    case laserBarrier   // Controlled by optional switch linkId, harms both when active
}

struct HazardSpec: Codable, Equatable {
    let id: String
    let kind: HazardKind
    let rect: RectSpec
    let linkId: String?
}

enum MechanismKind: String, Codable {
    case floorButton    // Activates while a character stands on it
    case wallLever      // Toggles permanently on interact/touch
    case acidValve      // Only ACID can activate
    case cryoCore       // Only NITROGEN can cool/activate
}

struct MechanismSpec: Codable, Equatable {
    let id: String
    let kind: MechanismKind
    let x: CGFloat
    let y: CGFloat
    let targetId: String
    let requiredHero: CharacterType?
}

struct DoorSpec: Codable, Equatable {
    let id: String
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
    let openOffsetY: CGFloat
    let accent: CharacterType? // nil = neutral metal gate
}

struct MovingPlatformSpec: Codable, Equatable {
    let id: String
    let width: CGFloat
    let height: CGFloat
    let startX: CGFloat
    let startY: CGFloat
    let endX: CGFloat
    let endY: CGFloat
    let duration: TimeInterval
    let requiresLinkId: String? // nil = always moving; otherwise moves while active
}

struct DissolvableWallSpec: Codable, Equatable {
    let id: String
    let rect: RectSpec
    // ACID dissolves this using its ability near the wall
}

struct CollectibleSpec: Codable, Equatable {
    let id: String
    let x: CGFloat
    let y: CGFloat
    let kind: CollectibleKind
}

enum CollectibleKind: String, Codable {
    case acidVial       // Collect by ACID (or either for neutral)
    case nitrogenShard  // Collect by NITROGEN
    case energyCore     // Either hero
    case secretRelic    // Hidden inside a secret alcove/room
}

struct ExitPortalSpec: Codable, Equatable {
    let hero: CharacterType
    let x: CGFloat
    let y: CGFloat
}

struct SecretZoneSpec: Codable, Equatable {
    let id: String
    let rect: RectSpec
    let hint: String
}

struct LevelDefinition: Identifiable, Codable, Equatable {
    let id: Int
    let worldId: Int
    let name: String
    let hint: String
    let parTime: TimeInterval
    let acidSpawn: CGPoint
    let nitrogenSpawn: CGPoint
    let acidExit: ExitPortalSpec
    let nitrogenExit: ExitPortalSpec
    let platforms: [RectSpec]
    let hazards: [HazardSpec]
    let mechanisms: [MechanismSpec]
    let doors: [DoorSpec]
    let movingPlatforms: [MovingPlatformSpec]
    let dissolvableWalls: [DissolvableWallSpec]
    let collectibles: [CollectibleSpec]
    let secretZones: [SecretZoneSpec]
    let worldWidth: CGFloat
    let worldHeight: CGFloat

    init(
        id: Int,
        worldId: Int,
        name: String,
        hint: String,
        parTime: TimeInterval = 55,
        acidSpawn: CGPoint,
        nitrogenSpawn: CGPoint,
        acidExit: ExitPortalSpec,
        nitrogenExit: ExitPortalSpec,
        platforms: [RectSpec],
        hazards: [HazardSpec] = [],
        mechanisms: [MechanismSpec] = [],
        doors: [DoorSpec] = [],
        movingPlatforms: [MovingPlatformSpec] = [],
        dissolvableWalls: [DissolvableWallSpec] = [],
        collectibles: [CollectibleSpec] = [],
        secretZones: [SecretZoneSpec] = [],
        worldWidth: CGFloat = 1280,
        worldHeight: CGFloat = 720
    ) {
        self.id = id
        self.worldId = worldId
        self.name = name
        self.hint = hint
        self.parTime = parTime
        self.acidSpawn = acidSpawn
        self.nitrogenSpawn = nitrogenSpawn
        self.acidExit = acidExit
        self.nitrogenExit = nitrogenExit
        self.platforms = platforms
        self.hazards = hazards
        self.mechanisms = mechanisms
        self.doors = doors
        self.movingPlatforms = movingPlatforms
        self.dissolvableWalls = dissolvableWalls
        self.collectibles = collectibles
        self.secretZones = secretZones
        self.worldWidth = worldWidth
        self.worldHeight = worldHeight
    }
}

// MARK: - Persistence

struct LevelProgress: Codable, Equatable {
    var completed: Bool = false
    var bestTime: TimeInterval?
    var stars: Int = 0
    var collectedIds: Set<String> = []
    var secretFound: Bool = false
}

struct SaveData: Codable, Equatable {
    var highestUnlockedLevel: Int = 1
    var levelProgress: [Int: LevelProgress] = [:]
    var soundEnabled: Bool = true
    var musicEnabled: Bool = true
    var hapticsEnabled: Bool = true
    var controlMode: ControlMode = .switchHero

    var totalStars: Int {
        levelProgress.values.reduce(0) { $0 + $1.stars }
    }

    var totalCollectiblesFound: Int {
        levelProgress.values.reduce(0) { $0 + $1.collectedIds.count }
    }

    var totalSecretsFound: Int {
        levelProgress.values.filter(\.secretFound).count
    }

    var completedCount: Int {
        levelProgress.values.filter(\.completed).count
    }
}

struct HudSnapshot: Equatable {
    var activeHero: CharacterType = .acid
    var elapsedTime: TimeInterval = 0
    var crystalsCollected: Int = 0
    var totalCrystals: Int = 0
    var secretFound: Bool = false
    var acidAtExit: Bool = false
    var nitrogenAtExit: Bool = false
    var abilityCooldownAcid: Double = 0
    var abilityCooldownNitrogen: Double = 0
    var statusMessage: String?
}
