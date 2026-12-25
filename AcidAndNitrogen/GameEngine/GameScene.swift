import SpriteKit
import UIKit

final class HeroInputState {
    var moveLeft: Bool = false
    var moveRight: Bool = false
    var jumpPressed: Bool = false
    var abilityPressed: Bool = false

    var horizontalAxis: CGFloat {
        (moveRight ? 1 : 0) - (moveLeft ? 1 : 0)
    }
}

final class GameSceneController: ObservableObject {
    var activeScene: GameScene?

    func setMove(_ hero: CharacterType, left: Bool? = nil, right: Bool? = nil) {
        activeScene?.setMove(hero, left: left, right: right)
    }

    func triggerJump(_ hero: CharacterType) {
        activeScene?.triggerJump(hero)
    }

    func triggerAbility(_ hero: CharacterType) {
        activeScene?.triggerAbility(hero)
    }

    func switchActiveHero() {
        activeScene?.switchActiveHero()
    }

    func setPaused(_ paused: Bool) {
        activeScene?.isPaused = paused
    }
}

final class GameScene: SKScene, SKPhysicsContactDelegate {
    private let level: LevelDefinition
    private let worldDef: WorldDefinition
    private unowned let gameState: GameState

    private var acidNode: CharacterNode!
    private var nitrogenNode: CharacterNode!
    private var activeHero: CharacterType = .acid

    private let acidInput = HeroInputState()
    private let nitrogenInput = HeroInputState()

    // World entities
    private var doorNodes: [String: (spec: DoorSpec, node: SKSpriteNode, closedPos: CGPoint, isOpen: Bool)] = [:]
    private var mechanismNodes: [String: (spec: MechanismSpec, node: SKNode, glow: SKShapeNode, active: Bool)] = [:]
    private var movingPlatformNodes: [String: (spec: MovingPlatformSpec, node: SKSpriteNode, progress: CGFloat, forward: Bool)] = [:]
    private var dissolvableNodes: [String: (spec: DissolvableWallSpec, node: SKSpriteNode)] = [:]
    private var hazardNodes: [String: (spec: HazardSpec, node: SKNode)] = [:]
    private var collectibleNodes: [String: (spec: CollectibleSpec, node: SKSpriteNode)] = [:]
    private var secretZoneNodes: [String: (spec: SecretZoneSpec, triggered: Bool)] = [:]
    private var buttonContacts: [String: Int] = [:]

    private var activeLinks: Set<String> = []
    private var collectedIds: Set<String> = []
    private var secretFound: Bool = false

    private var acidPortalPos: CGPoint = .zero
    private var nitrogenPortalPos: CGPoint = .zero
    private var acidAtExit: Bool = false
    private var nitrogenAtExit: Bool = false

    private var elapsedTime: TimeInterval = 0
    private var lastUpdateTime: TimeInterval = 0
    private var hudPublishAccumulator: TimeInterval = 0
    private var isLevelFinished: Bool = false
    private var isGameOver: Bool = false
    private var statusMessage: String?
    private var statusTimer: TimeInterval = 0

    // Tuning
    private let moveSpeed: CGFloat = 250
    private let jumpVelocity: CGFloat = 515
    private let gravityY: CGFloat = -980
    private let coyoteDuration: TimeInterval = 0.12
    private let jumpBufferDuration: TimeInterval = 0.13
    private let abilityCooldownDuration: TimeInterval = 1.1

    private var bgSprite: SKSpriteNode?

    init(level: LevelDefinition, gameState: GameState) {
        self.level = level
        self.worldDef = LevelCatalog.world(byId: level.worldId)
        self.gameState = gameState
        super.init(size: CGSize(width: level.worldWidth, height: level.worldHeight))
        self.scaleMode = .aspectFit
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        view.ignoresSiblingOrder = true
        view.isMultipleTouchEnabled = true

        backgroundColor = TextureFactory.color(hex: worldDef.platformBodyHex)
        physicsWorld.gravity = CGVector(dx: 0, dy: gravityY)
        physicsWorld.contactDelegate = self

        setupBackground()
        setupPlatforms()
        setupHazards()
        setupDissolvableWalls()
        setupMovingPlatforms()
        setupMechanisms()
        setupDoors()
        setupPortals()
        setupCollectibles()
        setupSecretZones()
        setupHeroes()

        showStatus(level.hint, duration: 4.5)
        publishHud()
    }

    // MARK: - Scene Construction

    private func setupBackground() {
        let bg = SKSpriteNode(imageNamed: worldDef.backgroundAsset)
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bg.size = CGSize(width: size.width + 40, height: size.height + 24)
        bg.zPosition = -20
        bg.alpha = 0.88
        addChild(bg)
        self.bgSprite = bg

        // Subtle dark atmospheric veil so foreground platforms & glowing heroes pop
        let veil = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.28), size: size)
        veil.position = CGPoint(x: size.width / 2, y: size.height / 2)
        veil.zPosition = -15
        addChild(veil)

        // Ambient floating glowing motes
        let motes = ParticleFactory.ambientFloatingMotes(
            color: TextureFactory.color(hex: worldDef.accentHex),
            in: size
        )
        addChild(motes)
    }

    private func setupPlatforms() {
        for p in level.platforms {
            let tex = TextureFactory.platformTexture(
                size: CGSize(width: p.width, height: p.height),
                topHex: worldDef.platformTopHex,
                bodyHex: worldDef.platformBodyHex
            )
            let node = SKSpriteNode(texture: tex, size: CGSize(width: p.width, height: p.height))
            node.position = CGPoint(x: p.x, y: p.y)
            node.zPosition = 5

            let body = SKPhysicsBody(rectangleOf: CGSize(width: p.width, height: p.height))
            body.isDynamic = false
            body.friction = 0.0
            body.restitution = 0.0
            body.categoryBitMask = PhysicsCategory.ground
            body.collisionBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body
            addChild(node)
        }
    }

    private func setupHazards() {
        for h in level.hazards {
            let container = SKNode()
            container.position = CGPoint(x: h.rect.x, y: h.rect.y)
            container.zPosition = 7
            container.name = "hazard_\(h.id)"

            let mainColor: UIColor
            switch h.kind {
            case .acidPool: mainColor = TextureFactory.color(hex: "C94BFF")
            case .cryoPool: mainColor = TextureFactory.color(hex: "2DFF97")
            case .toxicSludge: mainColor = TextureFactory.color(hex: "FF5A36")
            case .laserBarrier: mainColor = TextureFactory.color(hex: "FF3B6B")
            }

            let bar = SKSpriteNode(color: mainColor.withAlphaComponent(0.92), size: CGSize(width: h.rect.width, height: h.rect.height))
            container.addChild(bar)

            let glow = SKSpriteNode(
                color: UIColor.white.withAlphaComponent(0.65),
                size: CGSize(width: h.kind == .laserBarrier ? 4 : h.rect.width - 8, height: h.kind == .laserBarrier ? h.rect.height - 4 : 4)
            )
            glow.position = h.kind == .laserBarrier ? .zero : CGPoint(x: 0, y: h.rect.height / 2 - 3)
            container.addChild(glow)

            if h.kind != .laserBarrier {
                let bubbles = ParticleFactory.poolBubbles(color: mainColor, width: h.rect.width)
                bubbles.position = CGPoint(x: 0, y: h.rect.height / 2)
                container.addChild(bubbles)
            } else {
                let pulse = SKAction.sequence([
                    .fadeAlpha(to: 0.55, duration: 0.16),
                    .fadeAlpha(to: 1.0, duration: 0.16)
                ])
                bar.run(.repeatForever(pulse))
            }

            let body = SKPhysicsBody(rectangleOf: CGSize(width: h.rect.width, height: h.rect.height))
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.hazard
            body.collisionBitMask = PhysicsCategory.none
            body.contactTestBitMask = PhysicsCategory.allHeroes
            container.physicsBody = body

            addChild(container)
            hazardNodes[h.id] = (h, container)
        }
    }

    private func setupDissolvableWalls() {
        for w in level.dissolvableWalls {
            let size = CGSize(width: w.rect.width, height: w.rect.height)
            let tex = TextureFactory.platformTexture(size: size, topHex: "E67BFF", bodyHex: "5B1B7A")
            let node = SKSpriteNode(texture: tex, size: size)
            node.position = CGPoint(x: w.rect.x, y: w.rect.y)
            node.zPosition = 9
            node.name = "dissolve_\(w.id)"

            // Cracked indicator stripe
            let stripe = SKShapeNode(rectOf: CGSize(width: 6, height: w.rect.height - 18), cornerRadius: 3)
            stripe.fillColor = TextureFactory.color(hex: "F8A8FF", alpha: 0.9)
            stripe.strokeColor = .clear
            stripe.run(.repeatForever(.sequence([.fadeAlpha(to: 0.35, duration: 0.7), .fadeAlpha(to: 0.95, duration: 0.7)])))
            node.addChild(stripe)

            let body = SKPhysicsBody(rectangleOf: size)
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.dissolvable
            body.collisionBitMask = PhysicsCategory.allHeroes
            body.contactTestBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body

            addChild(node)
            dissolvableNodes[w.id] = (w, node)
        }
    }

    private func setupMovingPlatforms() {
        for m in level.movingPlatforms {
            let size = CGSize(width: m.width, height: m.height)
            let tex = TextureFactory.platformTexture(size: size, topHex: "5CEEFF", bodyHex: "1C4558")
            let node = SKSpriteNode(texture: tex, size: size)
            node.position = CGPoint(x: m.startX, y: m.startY)
            node.zPosition = 8
            node.name = "mplat_\(m.id)"

            let body = SKPhysicsBody(rectangleOf: size)
            body.isDynamic = false
            body.friction = 0.0
            body.categoryBitMask = PhysicsCategory.ground
            body.collisionBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body

            addChild(node)
            movingPlatformNodes[m.id] = (m, node, 0, true)
        }
    }

    private func setupMechanisms() {
        for mech in level.mechanisms {
            let container = SKNode()
            container.position = CGPoint(x: mech.x, y: mech.y)
            container.zPosition = 10
            container.name = "mech_\(mech.id)"

            let accent: UIColor
            switch mech.kind {
            case .floorButton: accent = TextureFactory.color(hex: "FFE066")
            case .wallLever: accent = TextureFactory.color(hex: "FF9B42")
            case .acidValve: accent = TextureFactory.color(hex: "D55BFF")
            case .cryoCore: accent = TextureFactory.color(hex: "3BFF9A")
            }

            let glow = SKShapeNode(circleOfRadius: mech.kind == .floorButton ? 20 : 22)
            glow.fillColor = accent.withAlphaComponent(0.2)
            glow.strokeColor = accent
            glow.lineWidth = 2.5
            container.addChild(glow)

            if mech.kind == .floorButton {
                let plate = SKShapeNode(rectOf: CGSize(width: 44, height: 12), cornerRadius: 4)
                plate.fillColor = accent
                plate.strokeColor = .white
                plate.lineWidth = 1.5
                plate.position = CGPoint(x: 0, y: -4)
                container.addChild(plate)
                glow.position = CGPoint(x: 0, y: 0)
            } else {
                let core = SKShapeNode(circleOfRadius: 11)
                core.fillColor = accent
                core.strokeColor = .white
                core.lineWidth = 2
                container.addChild(core)

                if mech.kind == .acidValve || mech.kind == .cryoCore {
                    let lbl = SKLabelNode(text: mech.kind == .acidValve ? "A" : "N")
                    lbl.fontName = "AvenirNext-Heavy"
                    lbl.fontSize = 13
                    lbl.fontColor = UIColor(white: 0.08, alpha: 1)
                    lbl.verticalAlignmentMode = .center
                    container.addChild(lbl)
                }
            }

            let body = SKPhysicsBody(circleOfRadius: 24)
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.mechanism
            body.collisionBitMask = PhysicsCategory.none
            body.contactTestBitMask = PhysicsCategory.allHeroes
            container.physicsBody = body

            addChild(container)
            mechanismNodes[mech.id] = (mech, container, glow, false)
        }
    }

    private func setupDoors() {
        for d in level.doors {
            let size = CGSize(width: d.width, height: d.height)
            let topHex: String
            switch d.accent {
            case .acid: topHex = "D55BFF"
            case .nitrogen: topHex = "3BFF9A"
            case nil: topHex = "FFD84D"
            }
            let tex = TextureFactory.platformTexture(size: size, topHex: topHex, bodyHex: "2A2D3D")
            let node = SKSpriteNode(texture: tex, size: size)
            let closedPos = CGPoint(x: d.x, y: d.y)
            node.position = closedPos
            node.zPosition = 9
            node.name = "door_\(d.id)"

            let body = SKPhysicsBody(rectangleOf: size)
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.door
            body.collisionBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body

            addChild(node)
            doorNodes[d.id] = (d, node, closedPos, false)
        }
    }

    private func setupPortals() {
        acidPortalPos = CGPoint(x: level.acidExit.x, y: level.acidExit.y)
        nitrogenPortalPos = CGPoint(x: level.nitrogenExit.x, y: level.nitrogenExit.y)

        for spec in [level.acidExit, level.nitrogenExit] {
            let node = SKSpriteNode(texture: TextureFactory.portalTexture(for: spec.hero), size: CGSize(width: 68, height: 84))
            node.position = CGPoint(x: spec.x, y: spec.y)
            node.zPosition = 6
            node.name = "portal_\(spec.hero.rawValue)"

            let pulse = SKAction.sequence([
                .scale(to: 1.05, duration: 0.9),
                .scale(to: 0.97, duration: 0.9)
            ])
            node.run(.repeatForever(pulse))

            let body = SKPhysicsBody(rectangleOf: CGSize(width: 46, height: 68))
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.portal
            body.collisionBitMask = PhysicsCategory.none
            body.contactTestBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body

            let tag = SKLabelNode(text: spec.hero == .acid ? "ACID" : "N₂")
            tag.fontName = "AvenirNext-Heavy"
            tag.fontSize = 12
            tag.fontColor = spec.hero == .acid ? TextureFactory.color(hex: "F09BFF") : TextureFactory.color(hex: "6AFFB8")
            tag.position = CGPoint(x: 0, y: 48)
            node.addChild(tag)

            addChild(node)
        }
    }

    private func setupCollectibles() {
        for c in level.collectibles {
            let node = SKSpriteNode(texture: TextureFactory.collectibleTexture(kind: c.kind), size: CGSize(width: 34, height: 34))
            node.position = CGPoint(x: c.x, y: c.y)
            node.zPosition = 12
            node.name = "collect_\(c.id)"

            let bob = SKAction.sequence([
                .moveBy(x: 0, y: 7, duration: 0.9),
                .moveBy(x: 0, y: -7, duration: 0.9)
            ])
            node.run(.repeatForever(bob))

            let body = SKPhysicsBody(circleOfRadius: 17)
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.collectible
            body.collisionBitMask = PhysicsCategory.none
            body.contactTestBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body

            addChild(node)
            collectibleNodes[c.id] = (c, node)
        }
    }

    private func setupSecretZones() {
        for sz in level.secretZones {
            let node = SKNode()
            node.position = CGPoint(x: sz.rect.x, y: sz.rect.y)
            node.name = "secret_\(sz.id)"
            let body = SKPhysicsBody(rectangleOf: CGSize(width: sz.rect.width, height: sz.rect.height))
            body.isDynamic = false
            body.categoryBitMask = PhysicsCategory.secretZone
            body.collisionBitMask = PhysicsCategory.none
            body.contactTestBitMask = PhysicsCategory.allHeroes
            node.physicsBody = body
            addChild(node)
            secretZoneNodes[sz.id] = (sz, false)
        }
    }

    private func setupHeroes() {
        acidNode = CharacterNode(heroType: .acid)
        acidNode.position = level.acidSpawn
        acidNode.isActiveHero = true
        addChild(acidNode)

        nitrogenNode = CharacterNode(heroType: .nitrogen)
        nitrogenNode.position = level.nitrogenSpawn
        nitrogenNode.isActiveHero = false
        addChild(nitrogenNode)
    }

    // MARK: - Input API

    func setMove(_ hero: CharacterType, left: Bool?, right: Bool?) {
        let input = (hero == .acid) ? acidInput : nitrogenInput
        if let left { input.moveLeft = left }
        if let right { input.moveRight = right }
    }

    func triggerJump(_ hero: CharacterType) {
        let node = (hero == .acid) ? acidNode : nitrogenNode
        node?.jumpBufferTimer = jumpBufferDuration
    }

    func switchActiveHero() {
        activeHero = activeHero.other
        acidNode.isActiveHero = (activeHero == .acid)
        nitrogenNode.isActiveHero = (activeHero == .nitrogen)
        SoundManager.shared.play(.heroSwitch)
        SoundManager.shared.hapticTap()
        publishHud()
    }

    func triggerAbility(_ hero: CharacterType) {
        guard !isLevelFinished && !isGameOver else { return }
        guard let node = (hero == .acid ? acidNode : nitrogenNode) else { return }
        guard node.abilityCooldown <= 0 else { return }

        node.abilityCooldown = abilityCooldownDuration
        node.playAbilityPulse()
        SoundManager.shared.hapticAbility()

        if hero == .acid {
            performAcidAbility(from: node)
        } else {
            performNitrogenAbility(from: node)
        }
    }

    private func performAcidAbility(from node: CharacterNode) {
        SoundManager.shared.play(.acid)
        let color = TextureFactory.color(hex: "E06EFF")
        ParticleFactory.burst(color: color, count: 22, speed: 140, at: node.position, in: self)

        // Dissolve nearby cracked purple barriers
        var dissolvedAny = false
        for (id, entry) in dissolvableNodes {
            let dist = hypot(entry.node.position.x - node.position.x, entry.node.position.y - node.position.y)
            if dist <= 115 {
                dissolvedAny = true
                ParticleFactory.burst(color: color, count: 28, speed: 165, at: entry.node.position, in: self)
                entry.node.physicsBody = nil
                entry.node.run(.sequence([
                    .group([.scale(to: 0.2, duration: 0.28), .fadeOut(withDuration: 0.28)]),
                    .removeFromParent()
                ]))
                dissolvableNodes.removeValue(forKey: id)
                showStatus("Barrier dissolved!", duration: 1.8)
            }
        }

        // Also activate nearby Acid Valve
        for (id, entry) in mechanismNodes where entry.spec.kind == .acidValve {
            let dist = hypot(entry.node.position.x - node.position.x, entry.node.position.y - node.position.y)
            if dist <= 90 {
                activateMechanism(id: id)
                dissolvedAny = true
            }
        }

        if !dissolvedAny {
            showStatus("ACID splash! Stand near purple seals or valves.", duration: 1.4)
        }
    }

    private func performNitrogenAbility(from node: CharacterNode) {
        SoundManager.shared.play(.freeze)
        let color = TextureFactory.color(hex: "54FFBA")
        ParticleFactory.burst(color: color, count: 24, speed: 130, at: node.position, in: self)

        // Check nearby Cryo Core
        for (id, entry) in mechanismNodes where entry.spec.kind == .cryoCore {
            let dist = hypot(entry.node.position.x - node.position.x, entry.node.position.y - node.position.y)
            if dist <= 95 {
                activateMechanism(id: id)
                return
            }
        }

        // Spawn temporary glowing ice platform slightly ahead and beneath the hero
        let offsetX: CGFloat = node.facingRight ? 68 : -68
        let spawnPos = CGPoint(
            x: max(90, min(size.width - 90, node.position.x + offsetX)),
            y: max(62, node.position.y - 26)
        )
        let iceSize = CGSize(width: 98, height: 18)
        let tex = TextureFactory.platformTexture(size: iceSize, topHex: "A8FFF2", bodyHex: "1C8B8C")
        let iceNode = SKSpriteNode(texture: tex, size: iceSize)
        iceNode.position = spawnPos
        iceNode.zPosition = 8
        iceNode.alpha = 0
        iceNode.setScale(0.3)

        let body = SKPhysicsBody(rectangleOf: iceSize)
        body.isDynamic = false
        body.friction = 0.0
        body.categoryBitMask = PhysicsCategory.icePlatform
        body.collisionBitMask = PhysicsCategory.allHeroes
        iceNode.physicsBody = body

        addChild(iceNode)
        iceNode.run(.sequence([
            .group([.fadeIn(withDuration: 0.14), .scale(to: 1.0, duration: 0.16)]),
            .wait(forDuration: 5.2),
            .repeat(.sequence([.fadeAlpha(to: 0.35, duration: 0.18), .fadeAlpha(to: 0.9, duration: 0.18)]), count: 4),
            .group([.fadeOut(withDuration: 0.25), .scale(to: 0.5, duration: 0.25)]),
            .removeFromParent()
        ]))
        showStatus("Ice platform created!", duration: 1.5)
    }

    // MARK: - Frame Update

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }
        let dt = min(0.05, max(0.001, currentTime - lastUpdateTime))
        lastUpdateTime = currentTime

        guard !isLevelFinished && !isGameOver else { return }

        elapsedTime += dt
        if statusTimer > 0 {
            statusTimer -= dt
            if statusTimer <= 0 { statusMessage = nil }
        }

        updateHero(acidNode, input: acidInput, dt: dt)
        updateHero(nitrogenNode, input: nitrogenInput, dt: dt)
        updateMovingPlatforms(dt: dt)
        updateDoors(dt: dt)
        updateLaserHazards()
        checkExitPortals()
        updateParallax()

        hudPublishAccumulator += dt
        if hudPublishAccumulator >= 0.08 {
            hudPublishAccumulator = 0
            publishHud()
        }
    }

    private func updateHero(_ node: CharacterNode, input: HeroInputState, dt: TimeInterval) {
        guard let body = node.physicsBody else { return }

        if node.abilityCooldown > 0 {
            node.abilityCooldown = max(0, node.abilityCooldown - dt)
        }

        // Ground check via short downward probe (reliable across edges & moving platforms)
        let footPoint = CGPoint(x: node.position.x, y: node.position.y - node.colliderSize.height / 2 - 4)
        let wasGrounded = node.isGrounded
        let groundHit = physicsWorld.body(at: footPoint)
            ?? physicsWorld.body(at: CGPoint(x: footPoint.x - 13, y: footPoint.y))
            ?? physicsWorld.body(at: CGPoint(x: footPoint.x + 13, y: footPoint.y))

        let onSolid = groundHit != nil && ((groundHit!.categoryBitMask & PhysicsCategory.allSolid) != 0)
        node.isGrounded = onSolid && abs(body.velocity.dy) < 35

        if node.isGrounded {
            node.coyoteTimer = coyoteDuration
            if !wasGrounded {
                node.playLandSquash()
                SoundManager.shared.play(.land, volume: 0.45)
            }
        } else {
            node.coyoteTimer = max(0, node.coyoteTimer - dt)
        }

        // Horizontal movement
        let targetVx = input.horizontalAxis * moveSpeed
        body.velocity.dx = targetVx
        node.updateVisualMotion(vx: targetVx)

        // Jump buffering + coyote time
        if node.jumpBufferTimer > 0 {
            node.jumpBufferTimer = max(0, node.jumpBufferTimer - dt)
            if node.coyoteTimer > 0 {
                body.velocity.dy = jumpVelocity
                node.coyoteTimer = 0
                node.jumpBufferTimer = 0
                node.isGrounded = false
                node.playJumpStretch()
                SoundManager.shared.play(.jump, volume: 0.6)
            }
        }

        // Keep strictly inside world bounds safety net
        node.position.x = max(58, min(size.width - 58, node.position.x))
    }

    private func updateMovingPlatforms(dt: TimeInterval) {
        for (id, entry) in movingPlatformNodes {
            let spec = entry.spec
            let shouldMove = spec.requiresLinkId == nil || activeLinks.contains(spec.requiresLinkId!)
            guard shouldMove else { continue }

            var progress = entry.progress
            var forward = entry.forward
            let delta = CGFloat(dt / max(0.4, spec.duration))
            if forward {
                progress += delta
                if progress >= 1 { progress = 1; forward = false }
            } else {
                progress -= delta
                if progress <= 0 { progress = 0; forward = true }
            }

            let eased = progress * progress * (3 - 2 * progress)
            let newX = spec.startX + (spec.endX - spec.startX) * eased
            let newY = spec.startY + (spec.endY - spec.startY) * eased
            let dx = newX - entry.node.position.x
            let dy = newY - entry.node.position.y
            entry.node.position = CGPoint(x: newX, y: newY)

            // Gently carry any hero standing on top
            for hero in [acidNode!, nitrogenNode!] {
                let halfW = spec.width / 2 + 12
                let heroBottom = hero.position.y - hero.colliderSize.height / 2
                let platTop = entry.node.position.y + spec.height / 2
                if abs(hero.position.x - newX) <= halfW && abs(heroBottom - platTop) <= 10 {
                    hero.position.x += dx
                    hero.position.y += dy
                }
            }

            movingPlatformNodes[id] = (spec, entry.node, progress, forward)
        }
    }

    private func updateDoors(dt: TimeInterval) {
        for (id, entry) in doorNodes {
            let shouldOpen = activeLinks.contains(id)
            let targetY = shouldOpen ? entry.closedPos.y + entry.spec.openOffsetY : entry.closedPos.y
            let currentY = entry.node.position.y
            let step = CGFloat(dt) * 180
            if abs(targetY - currentY) > 1 {
                entry.node.position.y += (targetY > currentY ? 1 : -1) * min(step, abs(targetY - currentY))
            }
            doorNodes[id] = (entry.spec, entry.node, entry.closedPos, shouldOpen)
        }
    }

    private func updateLaserHazards() {
        for (_, entry) in hazardNodes where entry.spec.kind == .laserBarrier {
            if let linkId = entry.spec.linkId, activeLinks.contains(linkId) {
                entry.node.alpha = 0.08
                entry.node.physicsBody?.categoryBitMask = PhysicsCategory.none
            } else {
                entry.node.alpha = 1.0
                entry.node.physicsBody?.categoryBitMask = PhysicsCategory.hazard
            }
        }
    }

    private func checkExitPortals() {
        acidAtExit = hypot(acidNode.position.x - acidPortalPos.x, acidNode.position.y - acidPortalPos.y) < 42
        nitrogenAtExit = hypot(nitrogenNode.position.x - nitrogenPortalPos.x, nitrogenNode.position.y - nitrogenPortalPos.y) < 42

        if acidAtExit && nitrogenAtExit && !isLevelFinished {
            isLevelFinished = true
            ParticleFactory.burst(color: TextureFactory.color(hex: "D55BFF"), count: 32, speed: 180, at: acidNode.position, in: self)
            ParticleFactory.burst(color: TextureFactory.color(hex: "3BFF9A"), count: 32, speed: 180, at: nitrogenNode.position, in: self)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.gameState.recordLevelComplete(
                    levelId: self.level.id,
                    elapsedTime: self.elapsedTime,
                    collectedIds: self.collectedIds,
                    totalCollectibles: self.level.collectibles.count,
                    secretFound: self.secretFound
                )
            }
        }
    }

    private func updateParallax() {
        guard let bg = bgSprite else { return }
        let avgX = (acidNode.position.x + nitrogenNode.position.x) * 0.5
        let normalized = (avgX / size.width) - 0.5
        bg.position.x = (size.width / 2) - normalized * 24
    }

    // MARK: - Contacts

    func didBegin(_ contact: SKPhysicsContact) {
        guard !isLevelFinished && !isGameOver else { return }
        let a = contact.bodyA
        let b = contact.bodyB

        if let (heroBody, otherBody) = pairHero(a, b) {
            let heroType: CharacterType = (heroBody.categoryBitMask == PhysicsCategory.acidHero) ? .acid : .nitrogen
            let otherCat = otherBody.categoryBitMask

            if otherCat == PhysicsCategory.hazard, let nodeName = otherBody.node?.name {
                handleHazardContact(hero: heroType, hazardNodeName: nodeName)
            } else if otherCat == PhysicsCategory.collectible, let nodeName = otherBody.node?.name {
                handleCollectible(nodeName: nodeName)
            } else if otherCat == PhysicsCategory.mechanism, let nodeName = otherBody.node?.name {
                handleMechanismBegin(hero: heroType, mechNodeName: nodeName)
            } else if otherCat == PhysicsCategory.secretZone, let nodeName = otherBody.node?.name {
                handleSecretZone(nodeName: nodeName)
            }
        }
    }

    func didEnd(_ contact: SKPhysicsContact) {
        if let (_, otherBody) = pairHero(contact.bodyA, contact.bodyB),
           otherBody.categoryBitMask == PhysicsCategory.mechanism,
           let nodeName = otherBody.node?.name {
            let mechId = nodeName.replacingOccurrences(of: "mech_", with: "")
            guard let entry = mechanismNodes[mechId], entry.spec.kind == .floorButton else { return }
            let count = max(0, (buttonContacts[mechId] ?? 1) - 1)
            buttonContacts[mechId] = count
            if count == 0 {
                activeLinks.remove(entry.spec.targetId)
                entry.glow.alpha = 0.45
                mechanismNodes[mechId] = (entry.spec, entry.node, entry.glow, false)
            }
        }
    }

    private func pairHero(_ a: SKPhysicsBody, _ b: SKPhysicsBody) -> (SKPhysicsBody, SKPhysicsBody)? {
        if (a.categoryBitMask & PhysicsCategory.allHeroes) != 0 { return (a, b) }
        if (b.categoryBitMask & PhysicsCategory.allHeroes) != 0 { return (b, a) }
        return nil
    }

    private func handleHazardContact(hero: CharacterType, hazardNodeName: String) {
        let id = hazardNodeName.replacingOccurrences(of: "hazard_", with: "")
        guard let entry = hazardNodes[id] else { return }
        switch entry.spec.kind {
        case .acidPool:
            if hero == .nitrogen {
                triggerGameOver("NITROGEN fell into an Acid Pool!")
            }
        case .cryoPool:
            if hero == .acid {
                triggerGameOver("ACID fell into a Cryo Pool!")
            }
        case .toxicSludge:
            triggerGameOver("\(hero.displayName) touched Toxic Sludge!")
        case .laserBarrier:
            if let linkId = entry.spec.linkId, activeLinks.contains(linkId) { return }
            triggerGameOver("\(hero.displayName) hit an active Laser Barrier!")
        }
    }

    private func handleCollectible(nodeName: String) {
        let id = nodeName.replacingOccurrences(of: "collect_", with: "")
        guard let entry = collectibleNodes[id], !collectedIds.contains(id) else { return }
        collectedIds.insert(id)
        if entry.spec.kind == .secretRelic {
            secretFound = true
            SoundManager.shared.play(.secret)
            showStatus("Secret Relic Discovered!", duration: 2.2)
        } else {
            SoundManager.shared.play(.crystal)
        }
        SoundManager.shared.hapticTap()
        ParticleFactory.burst(
            color: entry.spec.kind == .secretRelic ? TextureFactory.color(hex: "FFD84D") : TextureFactory.color(hex: "6BF2FF"),
            count: 20,
            speed: 130,
            at: entry.node.position,
            in: self
        )
        entry.node.physicsBody = nil
        entry.node.run(.sequence([
            .group([.scale(to: 1.5, duration: 0.16), .fadeOut(withDuration: 0.16)]),
            .removeFromParent()
        ]))
        collectibleNodes.removeValue(forKey: id)
        publishHud()
    }

    private func handleMechanismBegin(hero: CharacterType, mechNodeName: String) {
        let id = mechNodeName.replacingOccurrences(of: "mech_", with: "")
        guard let entry = mechanismNodes[id] else { return }

        if entry.spec.kind == .floorButton {
            buttonContacts[id] = (buttonContacts[id] ?? 0) + 1
            if !entry.active {
                activateMechanism(id: id)
            }
        } else if entry.spec.kind == .wallLever {
            if !entry.active {
                activateMechanism(id: id)
            }
        } else if entry.spec.kind == .acidValve && hero == .acid {
            activateMechanism(id: id)
        } else if entry.spec.kind == .cryoCore && hero == .nitrogen {
            activateMechanism(id: id)
        } else if let required = entry.spec.requiredHero, required != hero {
            showStatus("Requires \(required.displayName)!", duration: 1.6)
        }
    }

    private func activateMechanism(id: String) {
        guard let entry = mechanismNodes[id] else { return }
        if !entry.active {
            SoundManager.shared.play(.switch)
            SoundManager.shared.hapticAbility()
            ParticleFactory.burst(color: TextureFactory.color(hex: "FFE066"), count: 16, speed: 100, at: entry.node.position, in: self)
            showStatus("Mechanism Activated!", duration: 1.5)
        }
        activeLinks.insert(entry.spec.targetId)
        entry.glow.alpha = 1.0
        entry.glow.fillColor = UIColor.white.withAlphaComponent(0.35)
        mechanismNodes[id] = (entry.spec, entry.node, entry.glow, true)
    }

    private func handleSecretZone(nodeName: String) {
        let id = nodeName.replacingOccurrences(of: "secret_", with: "")
        guard let entry = secretZoneNodes[id], !entry.triggered else { return }
        secretZoneNodes[id] = (entry.spec, true)
        secretFound = true
        SoundManager.shared.play(.secret)
        showStatus("Secret Zone: \(entry.spec.hint)", duration: 2.2)
    }

    private func triggerGameOver(_ reason: String) {
        guard !isGameOver else { return }
        isGameOver = true
        let shake = SKAction.sequence([
            .moveBy(x: -10, y: 4, duration: 0.04),
            .moveBy(x: 20, y: -8, duration: 0.04),
            .moveBy(x: -14, y: 6, duration: 0.04),
            .moveBy(x: 4, y: -2, duration: 0.04)
        ])
        run(shake)
        DispatchQueue.main.async { [weak self] in
            self?.gameState.recordGameOver(reason: reason)
        }
    }

    private func showStatus(_ msg: String, duration: TimeInterval) {
        statusMessage = msg
        statusTimer = duration
        publishHud()
    }

    private func publishHud() {
        let snapshot = HudSnapshot(
            activeHero: activeHero,
            elapsedTime: elapsedTime,
            crystalsCollected: collectedIds.count,
            totalCrystals: level.collectibles.count,
            secretFound: secretFound,
            acidAtExit: acidAtExit,
            nitrogenAtExit: nitrogenAtExit,
            abilityCooldownAcid: acidNode?.abilityCooldown ?? 0,
            abilityCooldownNitrogen: nitrogenNode?.abilityCooldown ?? 0,
            statusMessage: statusMessage
        )
        DispatchQueue.main.async { [weak self] in
            self?.gameState.hud = snapshot
        }
    }
}
