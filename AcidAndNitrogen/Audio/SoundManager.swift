import Foundation
import AVFoundation
import UIKit

enum SoundEffect: String, CaseIterable {
    case jump
    case land
    case acid
    case freeze
    case `switch`
    case crystal
    case secret
    case portal
    case hurt
    case click
    case heroSwitch = "hero_switch"
}

final class SoundManager {
    static let shared = SoundManager()

    var soundEnabled: Bool = true
    var hapticsEnabled: Bool = true

    private var players: [SoundEffect: [AVAudioPlayer]] = [:]
    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let notification = UINotificationFeedbackGenerator()

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        preload()
    }

    private func preload() {
        for sfx in SoundEffect.allCases {
            guard let url = Bundle.main.url(forResource: sfx.rawValue, withExtension: "wav") else {
                continue
            }
            var pool: [AVAudioPlayer] = []
            for _ in 0..<2 {
                if let p = try? AVAudioPlayer(contentsOf: url) {
                    p.prepareToPlay()
                    pool.append(p)
                }
            }
            players[sfx] = pool
        }
    }

    func play(_ effect: SoundEffect, volume: Float = 0.75) {
        guard soundEnabled else { return }
        guard let pool = players[effect], !pool.isEmpty else { return }
        let player = pool.first(where: { !$0.isPlaying }) ?? pool[0]
        player.currentTime = 0
        player.volume = volume
        player.play()
    }

    func hapticTap() {
        guard hapticsEnabled else { return }
        impactLight.impactOccurred()
    }

    func hapticAbility() {
        guard hapticsEnabled else { return }
        impactMedium.impactOccurred()
    }

    func hapticSuccess() {
        guard hapticsEnabled else { return }
        notification.notificationOccurred(.success)
    }

    func hapticError() {
        guard hapticsEnabled else { return }
        notification.notificationOccurred(.error)
    }
}
