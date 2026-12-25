import SpriteKit
import UIKit

enum TextureFactory {
    // MARK: - Color Helper
    static func color(hex: String, alpha: CGFloat = 1.0) -> UIColor {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)
        let r = CGFloat((rgb >> 16) & 0xFF) / 255.0
        let g = CGFloat((rgb >> 8) & 0xFF) / 255.0
        let b = CGFloat(rgb & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }

    // MARK: - Stylized Characters (High-res 120x140 raster textures rendered with CoreGraphics)
    static func heroTexture(for hero: CharacterType, blink: Bool = false) -> SKTexture {
        let size = CGSize(width: 120, height: 140)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            cg.setAllowsAntialiasing(true)
            cg.setShouldAntialias(true)

            switch hero {
            case .acid:
                drawAcidHero(in: cg, size: size, blink: blink)
            case .nitrogen:
                drawNitrogenHero(in: cg, size: size, blink: blink)
            }
        }
        return SKTexture(image: img)
    }

    private static func drawAcidHero(in cg: CGContext, size: CGSize, blink: Bool) {
        let space = CGColorSpaceCreateDeviceRGB()

        // Outer soft violet glow
        let glowColors = [
            color(hex: "D26CFF", alpha: 0.45).cgColor,
            color(hex: "8A2BE2", alpha: 0.0).cgColor
        ] as CFArray
        if let glow = CGGradient(colorsSpace: space, colors: glowColors, locations: [0.0, 1.0]) {
            cg.drawRadialGradient(
                glow,
                startCenter: CGPoint(x: 60, y: 74),
                startRadius: 10,
                endCenter: CGPoint(x: 60, y: 74),
                endRadius: 58,
                options: []
            )
        }

        // Cute floating acid droplets above head
        let droplets: [(CGFloat, CGFloat, CGFloat)] = [
            (38, 22, 6), (60, 14, 7.5), (82, 23, 5.5)
        ]
        for (dx, dy, r) in droplets {
            cg.setFillColor(color(hex: "DF85FF").cgColor)
            cg.fillEllipse(in: CGRect(x: dx - r, y: dy - r, width: r * 2, height: r * 2))
            cg.setFillColor(UIColor.white.withAlphaComponent(0.75).cgColor)
            cg.fillEllipse(in: CGRect(x: dx - r * 0.45, y: dy - r * 0.55, width: r * 0.6, height: r * 0.6))
        }

        // Gelatinous scalloped acid body
        let bodyPath = UIBezierPath()
        bodyPath.move(to: CGPoint(x: 24, y: 112))
        bodyPath.addCurve(to: CGPoint(x: 22, y: 66), controlPoint1: CGPoint(x: 16, y: 98), controlPoint2: CGPoint(x: 16, y: 78))
        bodyPath.addCurve(to: CGPoint(x: 60, y: 28), controlPoint1: CGPoint(x: 24, y: 38), controlPoint2: CGPoint(x: 42, y: 28))
        bodyPath.addCurve(to: CGPoint(x: 98, y: 66), controlPoint1: CGPoint(x: 78, y: 28), controlPoint2: CGPoint(x: 96, y: 38))
        bodyPath.addCurve(to: CGPoint(x: 96, y: 112), controlPoint1: CGPoint(x: 104, y: 78), controlPoint2: CGPoint(x: 104, y: 98))
        // Wavy dripping bottom hem
        bodyPath.addQuadCurve(to: CGPoint(x: 76, y: 118), controlPoint: CGPoint(x: 88, y: 128))
        bodyPath.addQuadCurve(to: CGPoint(x: 60, y: 124), controlPoint: CGPoint(x: 68, y: 112))
        bodyPath.addQuadCurve(to: CGPoint(x: 44, y: 118), controlPoint: CGPoint(x: 52, y: 112))
        bodyPath.addQuadCurve(to: CGPoint(x: 24, y: 112), controlPoint: CGPoint(x: 32, y: 128))
        bodyPath.close()

        cg.saveGState()
        cg.addPath(bodyPath.cgPath)
        cg.clip()
        let bodyColors = [
            color(hex: "F09BFF").cgColor,
            color(hex: "B845FF").cgColor,
            color(hex: "6E1FC2").cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: space, colors: bodyColors, locations: [0, 0.48, 1]) {
            cg.drawLinearGradient(
                grad,
                start: CGPoint(x: 60, y: 24),
                end: CGPoint(x: 60, y: 128),
                options: []
            )
        }
        cg.restoreGState()

        // Crisp glowing rim outline
        cg.setStrokeColor(color(hex: "FFD1FF", alpha: 0.9).cgColor)
        cg.setLineWidth(3.0)
        cg.addPath(bodyPath.cgPath)
        cg.strokePath()

        // Glossy specular highlight
        cg.setFillColor(UIColor.white.withAlphaComponent(0.45).cgColor)
        let shine = UIBezierPath(ovalIn: CGRect(x: 34, y: 39, width: 22, height: 11))
        cg.addPath(shine.cgPath)
        cg.fillPath()

        // Expressive eyes
        if blink {
            cg.setStrokeColor(UIColor(red: 0.22, green: 0.05, blue: 0.35, alpha: 1).cgColor)
            cg.setLineWidth(4.5)
            cg.setLineCap(.round)
            cg.move(to: CGPoint(x: 38, y: 74))
            cg.addLine(to: CGPoint(x: 52, y: 74))
            cg.move(to: CGPoint(x: 68, y: 74))
            cg.addLine(to: CGPoint(x: 82, y: 74))
            cg.strokePath()
        } else {
            for ex in [45.0, 75.0] {
                cg.setFillColor(UIColor.white.cgColor)
                cg.fillEllipse(in: CGRect(x: ex - 10, y: 61, width: 20, height: 24))
                cg.setFillColor(color(hex: "3B0866").cgColor)
                cg.fillEllipse(in: CGRect(x: ex - 5.5, y: 66, width: 12, height: 14))
                cg.setFillColor(UIColor.white.cgColor)
                cg.fillEllipse(in: CGRect(x: ex - 3.5, y: 67.5, width: 4.5, height: 4.5))
            }
        }

        // Cute happy smile
        let mouth = UIBezierPath()
        mouth.move(to: CGPoint(x: 49, y: 92))
        mouth.addQuadCurve(to: CGPoint(x: 71, y: 92), controlPoint: CGPoint(x: 60, y: 105))
        cg.setFillColor(color(hex: "420863").cgColor)
        cg.addPath(mouth.cgPath)
        cg.fillPath()
    }

    private static func drawNitrogenHero(in cg: CGContext, size: CGSize, blink: Bool) {
        let space = CGColorSpaceCreateDeviceRGB()

        // Outer neon green/cyan cryo glow
        let glowColors = [
            color(hex: "4CFFA8", alpha: 0.44).cgColor,
            color(hex: "00E5A0", alpha: 0.0).cgColor
        ] as CFArray
        if let glow = CGGradient(colorsSpace: space, colors: glowColors, locations: [0.0, 1.0]) {
            cg.drawRadialGradient(
                glow,
                startCenter: CGPoint(x: 60, y: 74),
                startRadius: 10,
                endCenter: CGPoint(x: 60, y: 74),
                endRadius: 58,
                options: []
            )
        }

        // Frosted cryo capsule body
        let bodyRect = CGRect(x: 24, y: 30, width: 72, height: 92)
        let bodyPath = UIBezierPath(roundedRect: bodyRect, cornerRadius: 34)

        // Icy hair/crystal crest on top
        let crest = UIBezierPath()
        crest.move(to: CGPoint(x: 36, y: 38))
        crest.addLine(to: CGPoint(x: 48, y: 16))
        crest.addLine(to: CGPoint(x: 60, y: 30))
        crest.addLine(to: CGPoint(x: 72, y: 14))
        crest.addLine(to: CGPoint(x: 84, y: 38))
        crest.close()
        cg.setFillColor(color(hex: "B8FFF4").cgColor)
        cg.addPath(crest.cgPath)
        cg.fillPath()
        cg.setStrokeColor(UIColor.white.withAlphaComponent(0.9).cgColor)
        cg.setLineWidth(2)
        cg.addPath(crest.cgPath)
        cg.strokePath()

        cg.saveGState()
        cg.addPath(bodyPath.cgPath)
        cg.clip()
        let bodyColors = [
            color(hex: "AEFF9E").cgColor,
            color(hex: "2CEB8B").cgColor,
            color(hex: "0C9A76").cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: space, colors: bodyColors, locations: [0, 0.5, 1]) {
            cg.drawLinearGradient(
                grad,
                start: CGPoint(x: 60, y: 28),
                end: CGPoint(x: 60, y: 126),
                options: []
            )
        }
        // Subtle frosted base
        cg.setFillColor(color(hex: "E3FFFF", alpha: 0.32).cgColor)
        cg.fillEllipse(in: CGRect(x: 18, y: 98, width: 84, height: 34))
        cg.restoreGState()

        cg.setStrokeColor(color(hex: "C8FFF0", alpha: 0.95).cgColor)
        cg.setLineWidth(3.0)
        cg.addPath(bodyPath.cgPath)
        cg.strokePath()

        // Signature frosted cryo goggles visor
        let goggleOuter = UIBezierPath(roundedRect: CGRect(x: 24, y: 54, width: 72, height: 30), cornerRadius: 12)
        cg.setFillColor(color(hex: "D9F9FF", alpha: 0.92).cgColor)
        cg.addPath(goggleOuter.cgPath)
        cg.fillPath()
        cg.setStrokeColor(color(hex: "64B4C9").cgColor)
        cg.setLineWidth(3)
        cg.addPath(goggleOuter.cgPath)
        cg.strokePath()

        let lens = UIBezierPath(roundedRect: CGRect(x: 29, y: 59, width: 62, height: 20), cornerRadius: 8)
        cg.setFillColor(color(hex: "0D4C4A").cgColor)
        cg.addPath(lens.cgPath)
        cg.fillPath()

        // Eyes inside visor
        if blink {
            cg.setStrokeColor(color(hex: "8CFFD4").cgColor)
            cg.setLineWidth(4)
            cg.setLineCap(.round)
            cg.move(to: CGPoint(x: 38, y: 69))
            cg.addLine(to: CGPoint(x: 52, y: 69))
            cg.move(to: CGPoint(x: 68, y: 69))
            cg.addLine(to: CGPoint(x: 82, y: 69))
            cg.strokePath()
        } else {
            for ex in [45.0, 75.0] {
                cg.setFillColor(color(hex: "9BFFDD").cgColor)
                cg.fillEllipse(in: CGRect(x: ex - 7.5, y: 61.5, width: 15, height: 15))
                cg.setFillColor(color(hex: "073B35").cgColor)
                cg.fillEllipse(in: CGRect(x: ex - 3.8, y: 64.5, width: 8, height: 9))
                cg.setFillColor(UIColor.white.cgColor)
                cg.fillEllipse(in: CGRect(x: ex - 2.2, y: 65, width: 3.5, height: 3.5))
            }
        }

        // Confident grin
        let smile = UIBezierPath()
        smile.move(to: CGPoint(x: 47, y: 94))
        smile.addQuadCurve(to: CGPoint(x: 73, y: 94), controlPoint: CGPoint(x: 60, y: 105))
        cg.setStrokeColor(color(hex: "094534").cgColor)
        cg.setLineWidth(4.5)
        cg.setLineCap(.round)
        cg.addPath(smile.cgPath)
        cg.strokePath()
    }

    // MARK: - Stylized Beveled Platform Tile
    static func platformTexture(size: CGSize, topHex: String, bodyHex: String) -> SKTexture {
        let safeW = max(24, size.width)
        let safeH = max(18, size.height)
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: safeW, height: safeH))
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            let rect = CGRect(x: 0, y: 0, width: safeW, height: safeH)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: 6)

            cg.saveGState()
            cg.addPath(path.cgPath)
            cg.clip()

            // Metallic body gradient
            let space = CGColorSpaceCreateDeviceRGB()
            let base = color(hex: bodyHex)
            let darker = base.withAlphaComponent(1.0)
            if let grad = CGGradient(
                colorsSpace: space,
                colors: [base.cgColor, UIColor.black.withAlphaComponent(0.75).cgColor, darker.cgColor] as CFArray,
                locations: [0, 0.7, 1]
            ) {
                cg.drawLinearGradient(
                    grad,
                    start: CGPoint(x: 0, y: 0),
                    end: CGPoint(x: 0, y: safeH),
                    options: []
                )
            }

            // Subtle riveted seam lines
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.08).cgColor)
            cg.setLineWidth(1.5)
            var x: CGFloat = 48
            while x < safeW {
                cg.move(to: CGPoint(x: x, y: 8))
                cg.addLine(to: CGPoint(x: x, y: safeH))
                x += 48
            }
            cg.strokePath()

            // Glowing top trim strip
            let trimHeight: CGFloat = min(8, safeH * 0.32)
            cg.setFillColor(color(hex: topHex).cgColor)
            cg.fill(CGRect(x: 0, y: 0, width: safeW, height: trimHeight))

            cg.setFillColor(UIColor.white.withAlphaComponent(0.38).cgColor)
            cg.fill(CGRect(x: 0, y: 0, width: safeW, height: 2.5))

            cg.restoreGState()

            // Subtle crisp border
            cg.setStrokeColor(color(hex: topHex, alpha: 0.55).cgColor)
            cg.setLineWidth(1.5)
            cg.addPath(path.cgPath)
            cg.strokePath()
        }
        return SKTexture(image: img)
    }

    // MARK: - Collectible Icon Texture
    static func collectibleTexture(kind: CollectibleKind) -> SKTexture {
        let size = CGSize(width: 48, height: 48)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            let center = CGPoint(x: 24, y: 24)
            let primary: UIColor
            switch kind {
            case .acidVial: primary = color(hex: "D55BFF")
            case .nitrogenShard: primary = color(hex: "3BFF9A")
            case .energyCore: primary = color(hex: "58E5FF")
            case .secretRelic: primary = color(hex: "FFD84D")
            }

            // Outer radial glow
            let space = CGColorSpaceCreateDeviceRGB()
            if let grad = CGGradient(
                colorsSpace: space,
                colors: [primary.withAlphaComponent(0.7).cgColor, primary.withAlphaComponent(0).cgColor] as CFArray,
                locations: [0, 1]
            ) {
                cg.drawRadialGradient(grad, startCenter: center, startRadius: 2, endCenter: center, endRadius: 24, options: [])
            }

            // Faceted crystal diamond
            let diamond = UIBezierPath()
            if kind == .secretRelic {
                // Star relic
                for i in 0..<10 {
                    let angle = CGFloat(i) * (.pi / 5) - (.pi / 2)
                    let r: CGFloat = (i % 2 == 0) ? 16 : 7.5
                    let pt = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
                    if i == 0 { diamond.move(to: pt) } else { diamond.addLine(to: pt) }
                }
                diamond.close()
            } else {
                diamond.move(to: CGPoint(x: 24, y: 6))
                diamond.addLine(to: CGPoint(x: 38, y: 24))
                diamond.addLine(to: CGPoint(x: 24, y: 42))
                diamond.addLine(to: CGPoint(x: 10, y: 24))
                diamond.close()
            }

            cg.setFillColor(primary.cgColor)
            cg.addPath(diamond.cgPath)
            cg.fillPath()

            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.95).cgColor)
            cg.setLineWidth(2.2)
            cg.addPath(diamond.cgPath)
            cg.strokePath()

            // Inner specular facet
            cg.setFillColor(UIColor.white.withAlphaComponent(0.55).cgColor)
            cg.fillEllipse(in: CGRect(x: 19, y: 15, width: 7, height: 9))
        }
        return SKTexture(image: img)
    }

    // MARK: - Exit Portal Texture
    static func portalTexture(for hero: CharacterType) -> SKTexture {
        let size = CGSize(width: 84, height: 106)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            let primary = hero == .acid ? color(hex: "C94BFF") : color(hex: "2DFF97")
            let deep = hero == .acid ? color(hex: "2A0847") : color(hex: "06382A")
            let arch = UIBezierPath(roundedRect: CGRect(x: 10, y: 10, width: 64, height: 90), cornerRadius: 32)

            // Outer glow
            cg.setShadow(offset: .zero, blur: 12, color: primary.withAlphaComponent(0.8).cgColor)
            cg.setFillColor(deep.cgColor)
            cg.addPath(arch.cgPath)
            cg.fillPath()

            cg.setStrokeColor(primary.cgColor)
            cg.setLineWidth(7)
            cg.addPath(arch.cgPath)
            cg.strokePath()

            cg.setShadow(offset: .zero, blur: 0, color: nil)
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.85).cgColor)
            cg.setLineWidth(2.2)
            cg.addPath(arch.cgPath)
            cg.strokePath()

            // Inner energy swirl ring
            let inner = UIBezierPath(ovalIn: CGRect(x: 22, y: 26, width: 40, height: 58))
            cg.setFillColor(primary.withAlphaComponent(0.32).cgColor)
            cg.addPath(inner.cgPath)
            cg.fillPath()
        }
        return SKTexture(image: img)
    }
}
