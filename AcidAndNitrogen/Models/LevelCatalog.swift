import Foundation
import CoreGraphics

enum LevelCatalog {
    static let worlds: [WorldDefinition] = [
        WorldDefinition(
            id: 1,
            name: "Acid Laboratory",
            subtitle: "First Synthesis",
            backgroundAsset: "bg_acid_lab",
            accentHex: "C04BFF",
            secondaryHex: "3BFF9A",
            platformTopHex: "9B4DFF",
            platformBodyHex: "2A223B",
            levelIds: [1, 2]
        ),
        WorldDefinition(
            id: 2,
            name: "Nitrogen Factory",
            subtitle: "Cryo Mechanisms",
            backgroundAsset: "bg_nitrogen_factory",
            accentHex: "3BFF9A",
            secondaryHex: "4CD6FF",
            platformTopHex: "3CE8A4",
            platformBodyHex: "1E323A",
            levelIds: [3, 4]
        ),
        WorldDefinition(
            id: 3,
            name: "Crystal Caverns",
            subtitle: "Dual Resonance",
            backgroundAsset: "bg_crystal_caverns",
            accentHex: "D46BFF",
            secondaryHex: "5DFFE2",
            platformTopHex: "7C6CFF",
            platformBodyHex: "242544",
            levelIds: [5, 6]
        ),
        WorldDefinition(
            id: 4,
            name: "Toxic Jungle",
            subtitle: "Overgrown Vaults",
            backgroundAsset: "bg_toxic_jungle",
            accentHex: "7CFF5B",
            secondaryHex: "C25BFF",
            platformTopHex: "44C47A",
            platformBodyHex: "1D332B",
            levelIds: [7, 8]
        ),
        WorldDefinition(
            id: 5,
            name: "Frozen Reactor",
            subtitle: "Absolute Equilibrium",
            backgroundAsset: "bg_frozen_reactor",
            accentHex: "5AE8FF",
            secondaryHex: "D157FF",
            platformTopHex: "6ED8FF",
            platformBodyHex: "202D42",
            levelIds: [9, 10]
        )
    ]

    static func world(byId id: Int) -> WorldDefinition {
        worlds.first(where: { $0.id == id }) ?? worlds[0]
    }

    static func levels(inWorld worldId: Int) -> [LevelDefinition] {
        levels.filter { $0.worldId == worldId }
    }

    static func level(byId id: Int) -> LevelDefinition {
        levels.first(where: { $0.id == id }) ?? levels[0]
    }

    static let allCollectibleCount: Int = levels.reduce(0) { $0 + $1.collectibles.count }

    // Helper for clean outer boundary frame
    private static func frameWalls() -> [RectSpec] {
        [
            RectSpec(x: 640, y: 20, width: 1280, height: 40),    // Ground
            RectSpec(x: 640, y: 700, width: 1280, height: 40),   // Ceiling
            RectSpec(x: 20, y: 360, width: 40, height: 720),     // Left wall
            RectSpec(x: 1260, y: 360, width: 40, height: 720)    // Right wall
        ]
    }

    // MARK: - 10 Distinct Handcrafted Cooperative Levels
    static let levels: [LevelDefinition] = [
        // ============================================================
        // LEVEL 1 — Acid Laboratory: Chemical Welcome
        // Introduces switching, elemental pools, and dual portals.
        // ============================================================
        LevelDefinition(
            id: 1,
            worldId: 1,
            name: "Chemical Welcome",
            hint: "ACID crosses purple pools. NITROGEN crosses green cryo pools. Reach both portals together!",
            parTime: 40,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 185, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 1110, y: 495),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 1185, y: 495),
            platforms: frameWalls() + [
                RectSpec(x: 640, y: 155, width: 320, height: 26),
                RectSpec(x: 280, y: 255, width: 360, height: 26),
                RectSpec(x: 940, y: 255, width: 360, height: 26),
                RectSpec(x: 640, y: 355, width: 440, height: 26),
                RectSpec(x: 170, y: 460, width: 220, height: 26),
                RectSpec(x: 1090, y: 460, width: 300, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l1_h1", kind: .acidPool, rect: RectSpec(x: 420, y: 46, width: 170, height: 18), linkId: nil),
                HazardSpec(id: "l1_h2", kind: .cryoPool, rect: RectSpec(x: 860, y: 46, width: 170, height: 18), linkId: nil)
            ],
            mechanisms: [
                MechanismSpec(id: "l1_btn", kind: .floorButton, x: 200, y: 274, targetId: "l1_door", requiredHero: nil)
            ],
            doors: [
                DoorSpec(id: "l1_door", x: 960, y: 318, width: 26, height: 100, openOffsetY: 96, accent: nil)
            ],
            collectibles: [
                CollectibleSpec(id: "l1_c1", x: 420, y: 95, kind: .acidVial),
                CollectibleSpec(id: "l1_c2", x: 860, y: 95, kind: .nitrogenShard),
                CollectibleSpec(id: "l1_c3", x: 640, y: 405, kind: .energyCore),
                CollectibleSpec(id: "l1_sec", x: 110, y: 520, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l1_secret", rect: RectSpec(x: 120, y: 520, width: 120, height: 90), hint: "Upper lab nook!")
            ]
        ),

        // ============================================================
        // LEVEL 2 — Acid Laboratory: Dissolve Protocol
        // Introduces ACID's dissolve ability + Acid Valve + button lift.
        // ============================================================
        LevelDefinition(
            id: 2,
            worldId: 1,
            name: "Dissolve Protocol",
            hint: "Use ACID's Ability button near cracked purple walls to dissolve them!",
            parTime: 50,
            acidSpawn: CGPoint(x: 105, y: 80),
            nitrogenSpawn: CGPoint(x: 175, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 120, y: 555),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 210, y: 555),
            platforms: frameWalls() + [
                RectSpec(x: 420, y: 150, width: 320, height: 26),
                RectSpec(x: 960, y: 150, width: 420, height: 26),
                RectSpec(x: 680, y: 270, width: 460, height: 26),
                RectSpec(x: 190, y: 270, width: 280, height: 26),
                RectSpec(x: 980, y: 390, width: 420, height: 26),
                RectSpec(x: 560, y: 430, width: 200, height: 26),
                RectSpec(x: 200, y: 520, width: 320, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l2_h1", kind: .toxicSludge, rect: RectSpec(x: 640, y: 46, width: 160, height: 18), linkId: nil),
                HazardSpec(id: "l2_h2", kind: .acidPool, rect: RectSpec(x: 840, y: 289, width: 130, height: 16), linkId: nil)
            ],
            mechanisms: [
                MechanismSpec(id: "l2_valve", kind: .acidValve, x: 1120, y: 190, targetId: "l2_lift", requiredHero: .acid),
                MechanismSpec(id: "l2_lever", kind: .wallLever, x: 1080, y: 426, targetId: "l2_door", requiredHero: nil)
            ],
            doors: [
                DoorSpec(id: "l2_door", x: 350, y: 582, width: 26, height: 100, openOffsetY: 98, accent: .acid)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l2_lift", width: 120, height: 22, startX: 1170, startY: 220, endX: 1170, endY: 435, duration: 2.6, requiresLinkId: "l2_lift")
            ],
            dissolvableWalls: [
                DissolvableWallSpec(id: "l2_w1", rect: RectSpec(x: 420, y: 88, width: 34, height: 96)),
                DissolvableWallSpec(id: "l2_w2", rect: RectSpec(x: 520, y: 332, width: 34, height: 98))
            ],
            collectibles: [
                CollectibleSpec(id: "l2_c1", x: 420, y: 205, kind: .energyCore),
                CollectibleSpec(id: "l2_c2", x: 840, y: 345, kind: .acidVial),
                CollectibleSpec(id: "l2_c3", x: 960, y: 445, kind: .nitrogenShard),
                CollectibleSpec(id: "l2_sec", x: 110, y: 330, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l2_secret", rect: RectSpec(x: 115, y: 330, width: 120, height: 90), hint: "Behind the side pipe!")
            ]
        ),

        // ============================================================
        // LEVEL 3 — Nitrogen Factory: Frost Bridge
        // Introduces NITROGEN's ice platform creation & Cryo Core.
        // ============================================================
        LevelDefinition(
            id: 3,
            worldId: 2,
            name: "Frost Bridge",
            hint: "Use NITROGEN's Ability to spawn temporary ice platforms across wide gaps!",
            parTime: 52,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 185, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 1090, y: 555),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 1170, y: 555),
            platforms: frameWalls() + [
                RectSpec(x: 190, y: 150, width: 220, height: 26),
                RectSpec(x: 640, y: 160, width: 260, height: 26),
                RectSpec(x: 1080, y: 170, width: 260, height: 26),
                RectSpec(x: 840, y: 295, width: 280, height: 26),
                RectSpec(x: 340, y: 300, width: 320, height: 26),
                RectSpec(x: 620, y: 420, width: 260, height: 26),
                RectSpec(x: 1090, y: 520, width: 290, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l3_h1", kind: .cryoPool, rect: RectSpec(x: 420, y: 46, width: 190, height: 18), linkId: nil),
                HazardSpec(id: "l3_h2", kind: .cryoPool, rect: RectSpec(x: 840, y: 46, width: 190, height: 18), linkId: nil)
            ],
            mechanisms: [
                MechanismSpec(id: "l3_cryo", kind: .cryoCore, x: 1100, y: 210, targetId: "l3_door", requiredHero: .nitrogen),
                MechanismSpec(id: "l3_btn", kind: .floorButton, x: 240, y: 319, targetId: "l3_lift", requiredHero: nil)
            ],
            doors: [
                DoorSpec(id: "l3_door", x: 960, y: 582, width: 26, height: 100, openOffsetY: 96, accent: .nitrogen)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l3_lift", width: 120, height: 22, startX: 880, startY: 430, endX: 880, endY: 520, duration: 2.2, requiresLinkId: "l3_lift")
            ],
            collectibles: [
                CollectibleSpec(id: "l3_c1", x: 420, y: 110, kind: .nitrogenShard),
                CollectibleSpec(id: "l3_c2", x: 640, y: 220, kind: .energyCore),
                CollectibleSpec(id: "l3_c3", x: 340, y: 360, kind: .acidVial),
                CollectibleSpec(id: "l3_sec", x: 1160, y: 255, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l3_secret", rect: RectSpec(x: 1165, y: 255, width: 120, height: 90), hint: "Cooling bay cache!")
            ]
        ),

        // ============================================================
        // LEVEL 4 — Nitrogen Factory: Dual Conveyors
        // Alternating elevators, lever-locked laser barrier, cryo bridge.
        // ============================================================
        LevelDefinition(
            id: 4,
            worldId: 2,
            name: "Dual Conveyors",
            hint: "Shut down the laser with the wall lever, then ride the cryo elevator together.",
            parTime: 58,
            acidSpawn: CGPoint(x: 120, y: 590),
            nitrogenSpawn: CGPoint(x: 195, y: 590),
            acidExit: ExitPortalSpec(hero: .acid, x: 1100, y: 105),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 1180, y: 105),
            platforms: frameWalls() + [
                RectSpec(x: 200, y: 540, width: 320, height: 26),
                RectSpec(x: 1060, y: 540, width: 360, height: 26),
                RectSpec(x: 640, y: 400, width: 420, height: 26),
                RectSpec(x: 230, y: 270, width: 340, height: 26),
                RectSpec(x: 1040, y: 270, width: 360, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l4_h1", kind: .toxicSludge, rect: RectSpec(x: 560, y: 46, width: 220, height: 18), linkId: nil),
                HazardSpec(id: "l4_laser", kind: .laserBarrier, rect: RectSpec(x: 640, y: 472, width: 18, height: 120), linkId: "l4_lev")
            ],
            mechanisms: [
                MechanismSpec(id: "l4_lev", kind: .wallLever, x: 960, y: 576, targetId: "l4_lev", requiredHero: nil),
                MechanismSpec(id: "l4_cryo", kind: .cryoCore, x: 160, y: 310, targetId: "l4_door", requiredHero: .nitrogen)
            ],
            doors: [
                DoorSpec(id: "l4_door", x: 950, y: 102, width: 26, height: 124, openOffsetY: 116, accent: nil)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l4_m1", width: 140, height: 22, startX: 460, startY: 540, endX: 780, endY: 540, duration: 3.0, requiresLinkId: nil),
                MovingPlatformSpec(id: "l4_m2", width: 140, height: 22, startX: 520, startY: 270, endX: 760, endY: 270, duration: 2.8, requiresLinkId: nil)
            ],
            collectibles: [
                CollectibleSpec(id: "l4_c1", x: 640, y: 460, kind: .energyCore),
                CollectibleSpec(id: "l4_c2", x: 260, y: 325, kind: .nitrogenShard),
                CollectibleSpec(id: "l4_c3", x: 1060, y: 325, kind: .acidVial),
                CollectibleSpec(id: "l4_sec", x: 1160, y: 605, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l4_secret", rect: RectSpec(x: 1160, y: 605, width: 120, height: 80), hint: "Control room ledge!")
            ]
        ),

        // ============================================================
        // LEVEL 5 — Crystal Caverns: Split Paths
        // Vertical asymmetric chambers — each hero opens the other's way.
        // ============================================================
        LevelDefinition(
            id: 5,
            worldId: 3,
            name: "Split Paths",
            hint: "Take opposite routes! Unlock each other's crystal gates to reunite at the top.",
            parTime: 65,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 1160, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 590, y: 585),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 690, y: 585),
            platforms: frameWalls() + [
                RectSpec(x: 640, y: 320, width: 40, height: 560), // Center divider
                RectSpec(x: 220, y: 160, width: 320, height: 26),
                RectSpec(x: 430, y: 290, width: 320, height: 26),
                RectSpec(x: 200, y: 420, width: 300, height: 26),
                RectSpec(x: 1060, y: 160, width: 320, height: 26),
                RectSpec(x: 850, y: 290, width: 320, height: 26),
                RectSpec(x: 1080, y: 420, width: 300, height: 26),
                RectSpec(x: 640, y: 545, width: 520, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l5_h1", kind: .acidPool, rect: RectSpec(x: 340, y: 46, width: 160, height: 18), linkId: nil),
                HazardSpec(id: "l5_h2", kind: .cryoPool, rect: RectSpec(x: 940, y: 46, width: 160, height: 18), linkId: nil)
            ],
            mechanisms: [
                MechanismSpec(id: "l5_valve", kind: .acidValve, x: 160, y: 460, targetId: "l5_door_n", requiredHero: .acid),
                MechanismSpec(id: "l5_cryo", kind: .cryoCore, x: 1120, y: 460, targetId: "l5_door_a", requiredHero: .nitrogen)
            ],
            doors: [
                DoorSpec(id: "l5_door_a", x: 390, y: 608, width: 26, height: 100, openOffsetY: 98, accent: .nitrogen),
                DoorSpec(id: "l5_door_n", x: 890, y: 608, width: 26, height: 100, openOffsetY: 98, accent: .acid)
            ],
            dissolvableWalls: [
                DissolvableWallSpec(id: "l5_w1", rect: RectSpec(x: 300, y: 226, width: 32, height: 104))
            ],
            collectibles: [
                CollectibleSpec(id: "l5_c1", x: 340, y: 100, kind: .acidVial),
                CollectibleSpec(id: "l5_c2", x: 940, y: 100, kind: .nitrogenShard),
                CollectibleSpec(id: "l5_c3", x: 640, y: 620, kind: .energyCore),
                CollectibleSpec(id: "l5_sec", x: 540, y: 345, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l5_secret", rect: RectSpec(x: 540, y: 345, width: 110, height: 85), hint: "Center crystal fissure!")
            ]
        ),

        // ============================================================
        // LEVEL 6 — Crystal Caverns: Prism Chamber
        // Moving vertical elevators + dissolvable barrier + dual switches.
        // ============================================================
        LevelDefinition(
            id: 6,
            worldId: 3,
            name: "Prism Chamber",
            hint: "Time the prism elevators while ACID dissolves the amethyst seals.",
            parTime: 65,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 190, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 1110, y: 585),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 1185, y: 585),
            platforms: frameWalls() + [
                RectSpec(x: 300, y: 170, width: 220, height: 26),
                RectSpec(x: 640, y: 260, width: 240, height: 26),
                RectSpec(x: 980, y: 180, width: 280, height: 26),
                RectSpec(x: 240, y: 400, width: 280, height: 26),
                RectSpec(x: 640, y: 470, width: 240, height: 26),
                RectSpec(x: 1090, y: 545, width: 290, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l6_h1", kind: .toxicSludge, rect: RectSpec(x: 470, y: 46, width: 160, height: 18), linkId: nil),
                HazardSpec(id: "l6_h2", kind: .cryoPool, rect: RectSpec(x: 820, y: 46, width: 160, height: 18), linkId: nil),
                HazardSpec(id: "l6_laser", kind: .laserBarrier, rect: RectSpec(x: 960, y: 615, width: 18, height: 114), linkId: "l6_cryo")
            ],
            mechanisms: [
                MechanismSpec(id: "l6_btn", kind: .floorButton, x: 640, y: 279, targetId: "l6_elev1", requiredHero: nil),
                MechanismSpec(id: "l6_cryo", kind: .cryoCore, x: 180, y: 440, targetId: "l6_cryo", requiredHero: .nitrogen)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l6_elev1", width: 120, height: 22, startX: 460, startY: 200, endX: 460, endY: 430, duration: 2.6, requiresLinkId: "l6_elev1"),
                MovingPlatformSpec(id: "l6_elev2", width: 120, height: 22, startX: 840, startY: 220, endX: 840, endY: 500, duration: 3.1, requiresLinkId: nil)
            ],
            dissolvableWalls: [
                DissolvableWallSpec(id: "l6_w1", rect: RectSpec(x: 340, y: 462, width: 32, height: 96))
            ],
            collectibles: [
                CollectibleSpec(id: "l6_c1", x: 300, y: 225, kind: .acidVial),
                CollectibleSpec(id: "l6_c2", x: 980, y: 235, kind: .nitrogenShard),
                CollectibleSpec(id: "l6_c3", x: 640, y: 525, kind: .energyCore),
                CollectibleSpec(id: "l6_sec", x: 1160, y: 250, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l6_secret", rect: RectSpec(x: 1160, y: 250, width: 115, height: 85), hint: "Above the prism vent!")
            ]
        ),

        // ============================================================
        // LEVEL 7 — Toxic Jungle: Canopy Relay
        // Canopy stepping stones, toxic pools, cooperative lever bridge.
        // ============================================================
        LevelDefinition(
            id: 7,
            worldId: 4,
            name: "Canopy Relay",
            hint: "Use elevated canopy ledges to bypass the toxic swamp below.",
            parTime: 68,
            acidSpawn: CGPoint(x: 105, y: 120),
            nitrogenSpawn: CGPoint(x: 175, y: 120),
            acidExit: ExitPortalSpec(hero: .acid, x: 1110, y: 525),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 1185, y: 525),
            platforms: frameWalls() + [
                RectSpec(x: 160, y: 80, width: 220, height: 26),
                RectSpec(x: 420, y: 180, width: 200, height: 26),
                RectSpec(x: 700, y: 240, width: 200, height: 26),
                RectSpec(x: 1040, y: 190, width: 260, height: 26),
                RectSpec(x: 840, y: 360, width: 240, height: 26),
                RectSpec(x: 480, y: 380, width: 220, height: 26),
                RectSpec(x: 180, y: 460, width: 240, height: 26),
                RectSpec(x: 1090, y: 485, width: 300, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l7_h1", kind: .toxicSludge, rect: RectSpec(x: 680, y: 46, width: 780, height: 18), linkId: nil),
                HazardSpec(id: "l7_h2", kind: .acidPool, rect: RectSpec(x: 1040, y: 209, width: 130, height: 16), linkId: nil)
            ],
            mechanisms: [
                MechanismSpec(id: "l7_valve", kind: .acidValve, x: 1120, y: 230, targetId: "l7_bridge", requiredHero: .acid),
                MechanismSpec(id: "l7_lev", kind: .wallLever, x: 150, y: 496, targetId: "l7_door", requiredHero: nil)
            ],
            doors: [
                DoorSpec(id: "l7_door", x: 960, y: 548, width: 26, height: 100, openOffsetY: 96, accent: .acid)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l7_bridge", width: 140, height: 22, startX: 640, startY: 485, endX: 840, endY: 485, duration: 2.5, requiresLinkId: "l7_bridge")
            ],
            collectibles: [
                CollectibleSpec(id: "l7_c1", x: 420, y: 235, kind: .energyCore),
                CollectibleSpec(id: "l7_c2", x: 1040, y: 260, kind: .acidVial),
                CollectibleSpec(id: "l7_c3", x: 480, y: 435, kind: .nitrogenShard),
                CollectibleSpec(id: "l7_sec", x: 110, y: 555, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l7_secret", rect: RectSpec(x: 115, y: 555, width: 120, height: 85), hint: "Hollow tree canopy!")
            ]
        ),

        // ============================================================
        // LEVEL 8 — Toxic Jungle: Spore Vault
        // Dual laser maze, dissolvable seal, moving cryo platform.
        // ============================================================
        LevelDefinition(
            id: 8,
            worldId: 4,
            name: "Spore Vault",
            hint: "Deactivate both security lasers using ACID's valve and NITROGEN's cryo core.",
            parTime: 72,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 185, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 1110, y: 120),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 1185, y: 120),
            platforms: frameWalls() + [
                RectSpec(x: 640, y: 165, width: 320, height: 26),
                RectSpec(x: 240, y: 290, width: 340, height: 26),
                RectSpec(x: 1040, y: 290, width: 340, height: 26),
                RectSpec(x: 640, y: 420, width: 380, height: 26),
                RectSpec(x: 200, y: 550, width: 260, height: 26),
                RectSpec(x: 1080, y: 550, width: 260, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l8_h1", kind: .acidPool, rect: RectSpec(x: 420, y: 46, width: 180, height: 18), linkId: nil),
                HazardSpec(id: "l8_h2", kind: .cryoPool, rect: RectSpec(x: 820, y: 46, width: 180, height: 18), linkId: nil),
                HazardSpec(id: "l8_laser1", kind: .laserBarrier, rect: RectSpec(x: 980, y: 105, width: 18, height: 130), linkId: "l8_valve"),
                HazardSpec(id: "l8_laser2", kind: .laserBarrier, rect: RectSpec(x: 1030, y: 105, width: 18, height: 130), linkId: "l8_cryo")
            ],
            mechanisms: [
                MechanismSpec(id: "l8_valve", kind: .acidValve, x: 160, y: 590, targetId: "l8_valve", requiredHero: .acid),
                MechanismSpec(id: "l8_cryo", kind: .cryoCore, x: 1120, y: 590, targetId: "l8_cryo", requiredHero: .nitrogen)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l8_m1", width: 130, height: 22, startX: 430, startY: 500, endX: 430, endY: 320, duration: 2.8, requiresLinkId: nil),
                MovingPlatformSpec(id: "l8_m2", width: 130, height: 22, startX: 850, startY: 320, endX: 850, endY: 500, duration: 2.8, requiresLinkId: nil)
            ],
            dissolvableWalls: [
                DissolvableWallSpec(id: "l8_w1", rect: RectSpec(x: 560, y: 482, width: 32, height: 96)),
                DissolvableWallSpec(id: "l8_w2", rect: RectSpec(x: 720, y: 482, width: 32, height: 96))
            ],
            collectibles: [
                CollectibleSpec(id: "l8_c1", x: 640, y: 220, kind: .energyCore),
                CollectibleSpec(id: "l8_c2", x: 240, y: 345, kind: .acidVial),
                CollectibleSpec(id: "l8_c3", x: 1040, y: 345, kind: .nitrogenShard),
                CollectibleSpec(id: "l8_sec", x: 640, y: 505, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l8_secret", rect: RectSpec(x: 640, y: 505, width: 120, height: 90), hint: "Between the dissolved seals!")
            ]
        ),

        // ============================================================
        // LEVEL 9 — Frozen Reactor: Coolant Labyrinth
        // High-stakes multi-tier reactor ascent with every mechanism.
        // ============================================================
        LevelDefinition(
            id: 9,
            worldId: 5,
            name: "Coolant Labyrinth",
            hint: "Alternate switches, elevators, and ice ledges to cool the upper reactor deck.",
            parTime: 78,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 185, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 590, y: 590),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 690, y: 590),
            platforms: frameWalls() + [
                RectSpec(x: 360, y: 150, width: 220, height: 26),
                RectSpec(x: 920, y: 150, width: 220, height: 26),
                RectSpec(x: 190, y: 280, width: 260, height: 26),
                RectSpec(x: 640, y: 280, width: 260, height: 26),
                RectSpec(x: 1090, y: 280, width: 260, height: 26),
                RectSpec(x: 390, y: 420, width: 260, height: 26),
                RectSpec(x: 890, y: 420, width: 260, height: 26),
                RectSpec(x: 640, y: 550, width: 320, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l9_h1", kind: .cryoPool, rect: RectSpec(x: 640, y: 46, width: 280, height: 18), linkId: nil),
                HazardSpec(id: "l9_h2", kind: .acidPool, rect: RectSpec(x: 640, y: 299, width: 150, height: 16), linkId: nil),
                HazardSpec(id: "l9_laser", kind: .laserBarrier, rect: RectSpec(x: 495, y: 615, width: 18, height: 112), linkId: "l9_lev")
            ],
            mechanisms: [
                MechanismSpec(id: "l9_valve", kind: .acidValve, x: 140, y: 320, targetId: "l9_door", requiredHero: .acid),
                MechanismSpec(id: "l9_cryo", kind: .cryoCore, x: 1140, y: 320, targetId: "l9_lift", requiredHero: .nitrogen),
                MechanismSpec(id: "l9_lev", kind: .wallLever, x: 390, y: 456, targetId: "l9_lev", requiredHero: nil)
            ],
            doors: [
                DoorSpec(id: "l9_door", x: 785, y: 612, width: 26, height: 102, openOffsetY: 98, accent: .acid)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l9_lift", width: 120, height: 22, startX: 1150, startY: 420, endX: 900, endY: 550, duration: 2.8, requiresLinkId: "l9_lift")
            ],
            dissolvableWalls: [
                DissolvableWallSpec(id: "l9_w1", rect: RectSpec(x: 520, y: 112, width: 32, height: 100))
            ],
            collectibles: [
                CollectibleSpec(id: "l9_c1", x: 360, y: 205, kind: .acidVial),
                CollectibleSpec(id: "l9_c2", x: 920, y: 205, kind: .nitrogenShard),
                CollectibleSpec(id: "l9_c3", x: 890, y: 475, kind: .energyCore),
                CollectibleSpec(id: "l9_sec", x: 640, y: 360, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l9_secret", rect: RectSpec(x: 640, y: 360, width: 120, height: 80), hint: "Above the acid channel!")
            ]
        ),

        // ============================================================
        // LEVEL 10 — Frozen Reactor: Equilibrium Core (Finale)
        // Grand cooperative finale combining every single mechanic!
        // ============================================================
        LevelDefinition(
            id: 10,
            worldId: 5,
            name: "Equilibrium Core",
            hint: "Finale! Master teamwork, dissolve seals, cool the core, and escape the reactor!",
            parTime: 90,
            acidSpawn: CGPoint(x: 110, y: 80),
            nitrogenSpawn: CGPoint(x: 1165, y: 80),
            acidExit: ExitPortalSpec(hero: .acid, x: 585, y: 605),
            nitrogenExit: ExitPortalSpec(hero: .nitrogen, x: 695, y: 605),
            platforms: frameWalls() + [
                RectSpec(x: 640, y: 140, width: 280, height: 26),
                RectSpec(x: 240, y: 220, width: 260, height: 26),
                RectSpec(x: 1040, y: 220, width: 260, height: 26),
                RectSpec(x: 640, y: 320, width: 320, height: 26),
                RectSpec(x: 220, y: 430, width: 280, height: 26),
                RectSpec(x: 1060, y: 430, width: 280, height: 26),
                RectSpec(x: 640, y: 565, width: 420, height: 26)
            ],
            hazards: [
                HazardSpec(id: "l10_h1", kind: .acidPool, rect: RectSpec(x: 340, y: 46, width: 180, height: 18), linkId: nil),
                HazardSpec(id: "l10_h2", kind: .cryoPool, rect: RectSpec(x: 940, y: 46, width: 180, height: 18), linkId: nil),
                HazardSpec(id: "l10_h3", kind: .toxicSludge, rect: RectSpec(x: 640, y: 46, width: 160, height: 18), linkId: nil),
                HazardSpec(id: "l10_l1", kind: .laserBarrier, rect: RectSpec(x: 455, y: 622, width: 18, height: 100), linkId: "l10_valve"),
                HazardSpec(id: "l10_l2", kind: .laserBarrier, rect: RectSpec(x: 825, y: 622, width: 18, height: 100), linkId: "l10_cryo")
            ],
            mechanisms: [
                MechanismSpec(id: "l10_valve", kind: .acidValve, x: 160, y: 470, targetId: "l10_valve", requiredHero: .acid),
                MechanismSpec(id: "l10_cryo", kind: .cryoCore, x: 1120, y: 470, targetId: "l10_cryo", requiredHero: .nitrogen),
                MechanismSpec(id: "l10_btn", kind: .floorButton, x: 640, y: 339, targetId: "l10_door", requiredHero: nil)
            ],
            doors: [
                DoorSpec(id: "l10_door", x: 640, y: 625, width: 28, height: 96, openOffsetY: 94, accent: nil)
            ],
            movingPlatforms: [
                MovingPlatformSpec(id: "l10_m1", width: 120, height: 22, startX: 430, startY: 220, endX: 430, endY: 430, duration: 2.6, requiresLinkId: nil),
                MovingPlatformSpec(id: "l10_m2", width: 120, height: 22, startX: 850, startY: 430, endX: 850, endY: 220, duration: 2.6, requiresLinkId: nil)
            ],
            dissolvableWalls: [
                DissolvableWallSpec(id: "l10_w1", rect: RectSpec(x: 240, y: 282, width: 32, height: 98)),
                DissolvableWallSpec(id: "l10_w2", rect: RectSpec(x: 1040, y: 282, width: 32, height: 98))
            ],
            collectibles: [
                CollectibleSpec(id: "l10_c1", x: 640, y: 195, kind: .energyCore),
                CollectibleSpec(id: "l10_c2", x: 240, y: 485, kind: .acidVial),
                CollectibleSpec(id: "l10_c3", x: 1040, y: 485, kind: .nitrogenShard),
                CollectibleSpec(id: "l10_c4", x: 640, y: 385, kind: .energyCore),
                CollectibleSpec(id: "l10_sec", x: 640, y: 635, kind: .secretRelic)
            ],
            secretZones: [
                SecretZoneSpec(id: "l10_secret", rect: RectSpec(x: 640, y: 635, width: 140, height: 70), hint: "Heart of the Equilibrium Core!")
            ]
        )
    ]
}
