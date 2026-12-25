import SpriteKit
import UIKit

enum ParticleFactory {
    private static var dotTexture: SKTexture = {
        let size = CGSize(width: 24, height: 24)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [
                UIColor.white.cgColor,
                UIColor.white.withAlphaComponent(0.6).cgColor,
                UIColor.white.withAlphaComponent(0).cgColor
            ] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            if let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 0.35, 1]) {
                cg.drawRadialGradient(
                    gradient,
                    startCenter: CGPoint(x: 12, y: 12),
                    startRadius: 0,
                    endCenter: CGPoint(x: 12, y: 12),
                    endRadius: 12,
                    options: []
                )
            }
        }
        return SKTexture(image: image)
    }()

    static func burst(
        color: UIColor,
        count: Int = 18,
        speed: CGFloat = 120,
        scale: CGFloat = 0.45,
        lifetime: CGFloat = 0.55,
        at position: CGPoint,
        in parent: SKNode
    ) {
        let emitter = SKEmitterNode()
        emitter.particleTexture = dotTexture
        emitter.position = position
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        emitter.particleBirthRate = CGFloat(count) * 18
        emitter.numParticlesToEmit = count
        emitter.particleLifetime = lifetime
        emitter.particleLifetimeRange = lifetime * 0.35
        emitter.particleSpeed = speed
        emitter.particleSpeedRange = speed * 0.55
        emitter.emissionAngleRange = .pi * 2
        emitter.particleScale = scale
        emitter.particleScaleRange = scale * 0.4
        emitter.particleScaleSpeed = -scale * 0.9
        emitter.particleAlpha = 0.95
        emitter.particleAlphaSpeed = -1.6
        emitter.zPosition = 45
        parent.addChild(emitter)

        emitter.run(.sequence([
            .wait(forDuration: Double(lifetime) + 0.35),
            .removeFromParent()
        ]))
    }

    static func ambientFloatingMotes(color: UIColor, in size: CGSize) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = dotTexture
        emitter.position = CGPoint(x: size.width / 2, y: size.height / 2)
        emitter.particlePositionRange = CGVector(dx: size.width, dy: size.height)
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        emitter.particleBirthRate = 6
        emitter.particleLifetime = 4.5
        emitter.particleLifetimeRange = 2.0
        emitter.particleSpeed = 14
        emitter.particleSpeedRange = 10
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi * 0.6
        emitter.particleScale = 0.25
        emitter.particleScaleRange = 0.18
        emitter.particleAlpha = 0.0
        emitter.particleAlphaRange = 0.2
        emitter.particleAlphaSequence = SKKeyframeSequence(
            keyframeValues: [0.0, 0.55, 0.0],
            times: [0.0, 0.45, 1.0]
        )
        emitter.zPosition = -4
        return emitter
    }

    static func poolBubbles(color: UIColor, width: CGFloat) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = dotTexture
        emitter.particlePositionRange = CGVector(dx: max(20, width - 16), dy: 4)
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        emitter.particleBirthRate = max(3, width / 28)
        emitter.particleLifetime = 0.9
        emitter.particleLifetimeRange = 0.35
        emitter.particleSpeed = 28
        emitter.particleSpeedRange = 12
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = 0.25
        emitter.particleScale = 0.26
        emitter.particleScaleRange = 0.14
        emitter.particleAlpha = 0.8
        emitter.particleAlphaSpeed = -0.8
        emitter.zPosition = 8
        return emitter
    }

    static func heroTrail(color: UIColor) -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleTexture = dotTexture
        emitter.particleColor = color
        emitter.particleColorBlendFactor = 1.0
        emitter.particleBlendMode = .add
        emitter.particleBirthRate = 18
        emitter.particleLifetime = 0.42
        emitter.particleSpeed = 18
        emitter.particleSpeedRange = 14
        emitter.emissionAngle = .pi / 2
        emitter.emissionAngleRange = .pi
        emitter.particlePositionRange = CGVector(dx: 16, dy: 8)
        emitter.particleScale = 0.24
        emitter.particleScaleSpeed = -0.45
        emitter.particleAlpha = 0.7
        emitter.particleAlphaSpeed = -1.6
        emitter.zPosition = 18
        return emitter
    }
}
