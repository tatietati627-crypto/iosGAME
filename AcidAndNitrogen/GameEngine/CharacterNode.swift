import SpriteKit
import UIKit

final class CharacterNode: SKNode {
    let heroType: CharacterType
    let sprite: SKSpriteNode
    private let openTexture: SKTexture
    private let blinkTexture: SKTexture
    private let auraNode: SKShapeNode
    private let indicatorNode: SKShapeNode
    private var trailEmitter: SKEmitterNode?

    var facingRight: Bool = true {
        didSet {
            sprite.xScale = facingRight ? 1.0 : -1.0
        }
    }

    var isGrounded: Bool = false
    var jumpBufferTimer: TimeInterval = 0
    var coyoteTimer: TimeInterval = 0
    var abilityCooldown: TimeInterval = 0
    var isActiveHero: Bool = false {
        didSet {
            updateActiveHighlight()
        }
    }

    let colliderSize = CGSize(width: 34, height: 46)

    init(heroType: CharacterType) {
        self.heroType = heroType
        self.openTexture = TextureFactory.heroTexture(for: heroType, blink: false)
        self.blinkTexture = TextureFactory.heroTexture(for: heroType, blink: true)

        self.sprite = SKSpriteNode(texture: openTexture, size: CGSize(width: 56, height: 64))
        self.sprite.position = CGPoint(x: 0, y: 6)

        let accent = heroType == .acid
            ? TextureFactory.color(hex: "C94BFF")
            : TextureFactory.color(hex: "3BFF9A")

        self.auraNode = SKShapeNode(circleOfRadius: 28)
        self.auraNode.fillColor = accent.withAlphaComponent(0.16)
        self.auraNode.strokeColor = accent.withAlphaComponent(0.6)
        self.auraNode.lineWidth = 2.0
        self.auraNode.zPosition = -1

        let tri = CGMutablePath()
        tri.move(to: CGPoint(x: 0, y: 0))
        tri.addLine(to: CGPoint(x: -7, y: 11))
        tri.addLine(to: CGPoint(x: 7, y: 11))
        tri.closeSubpath()
        self.indicatorNode = SKShapeNode(path: tri)
        self.indicatorNode.fillColor = accent
        self.indicatorNode.strokeColor = .white
        self.indicatorNode.lineWidth = 1.5
        self.indicatorNode.position = CGPoint(x: 0, y: 42)
        self.indicatorNode.zPosition = 3

        super.init()
        self.name = "hero_\(heroType.rawValue)"
        self.zPosition = 20

        addChild(auraNode)
        addChild(sprite)
        addChild(indicatorNode)

        let trail = ParticleFactory.heroTrail(color: accent)
        trail.position = CGPoint(x: 0, y: -12)
        addChild(trail)
        self.trailEmitter = trail

        // Physics body (capsule-like rounded rect for smooth platform corner traversal)
        let body = SKPhysicsBody(rectangleOf: colliderSize)
        body.affectedByGravity = true
        body.allowsRotation = false
        body.restitution = 0.0
        body.friction = 0.0
        body.linearDamping = 0.1
        body.mass = 1.0
        body.usesPreciseCollisionDetection = true

        let cat = heroType == .acid ? PhysicsCategory.acidHero : PhysicsCategory.nitrogenHero
        body.categoryBitMask = cat
        body.collisionBitMask = PhysicsCategory.allSolid
        body.contactTestBitMask = PhysicsCategory.hazard
            | PhysicsCategory.mechanism
            | PhysicsCategory.collectible
            | PhysicsCategory.portal
            | PhysicsCategory.secretZone
            | PhysicsCategory.allSolid
        self.physicsBody = body

        startIdleAndBlinkAnimations()
        updateActiveHighlight()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func startIdleAndBlinkAnimations() {
        // Gentle breathing squash & stretch
        let breathe = SKAction.sequence([
            .scaleY(to: 1.05, duration: 0.9),
            .scaleY(to: 0.96, duration: 0.9)
        ])
        sprite.run(.repeatForever(breathe), withKey: "idle_breathe")

        // Periodic natural blink
        let blinkSeq = SKAction.sequence([
            .wait(forDuration: 2.8, withRange: 1.8),
            .setTexture(blinkTexture),
            .wait(forDuration: 0.12),
            .setTexture(openTexture)
        ])
        sprite.run(.repeatForever(blinkSeq), withKey: "blink")

        // Indicator bob
        let bob = SKAction.sequence([
            .moveBy(x: 0, y: 5, duration: 0.45),
            .moveBy(x: 0, y: -5, duration: 0.45)
        ])
        indicatorNode.run(.repeatForever(bob))
    }

    private func updateActiveHighlight() {
        indicatorNode.isHidden = !isActiveHero
        auraNode.alpha = isActiveHero ? 1.0 : 0.35
    }

    func playJumpStretch() {
        sprite.removeAction(forKey: "squash")
        let seq = SKAction.sequence([
            .group([.scaleX(to: facingRight ? 0.82 : -0.82, duration: 0.08), .scaleY(to: 1.22, duration: 0.08)]),
            .group([.scaleX(to: facingRight ? 1.0 : -1.0, duration: 0.14), .scaleY(to: 1.0, duration: 0.14)])
        ])
        sprite.run(seq, withKey: "squash")
    }

    func playLandSquash() {
        sprite.removeAction(forKey: "squash")
        let seq = SKAction.sequence([
            .group([.scaleX(to: facingRight ? 1.2 : -1.2, duration: 0.06), .scaleY(to: 0.8, duration: 0.06)]),
            .group([.scaleX(to: facingRight ? 1.0 : -1.0, duration: 0.12), .scaleY(to: 1.0, duration: 0.12)])
        ])
        sprite.run(seq, withKey: "squash")
    }

    func updateVisualMotion(vx: CGFloat) {
        if abs(vx) > 20 {
            facingRight = vx > 0
            if sprite.action(forKey: "run_wobble") == nil {
                let wobble = SKAction.sequence([
                    .rotate(toAngle: 0.08, duration: 0.11),
                    .rotate(toAngle: -0.08, duration: 0.11)
                ])
                sprite.run(.repeatForever(wobble), withKey: "run_wobble")
            }
        } else {
            sprite.removeAction(forKey: "run_wobble")
            sprite.zRotation *= 0.82
        }
    }

    func playAbilityPulse() {
        let ring = SKShapeNode(circleOfRadius: 20)
        let color = heroType == .acid
            ? TextureFactory.color(hex: "E06EFF")
            : TextureFactory.color(hex: "4DFFAB")
        ring.strokeColor = color
        ring.fillColor = color.withAlphaComponent(0.25)
        ring.lineWidth = 4
        ring.zPosition = 35
        addChild(ring)

        ring.run(.sequence([
            .group([
                .scale(to: 3.8, duration: 0.34),
                .fadeOut(withDuration: 0.34)
            ]),
            .removeFromParent()
        ]))
    }
}
