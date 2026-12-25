import Foundation

enum PhysicsCategory {
    static let none: UInt32          = 0
    static let acidHero: UInt32      = 1 << 0
    static let nitrogenHero: UInt32  = 1 << 1
    static let ground: UInt32        = 1 << 2
    static let hazard: UInt32        = 1 << 3
    static let mechanism: UInt32     = 1 << 4
    static let collectible: UInt32   = 1 << 5
    static let portal: UInt32        = 1 << 6
    static let door: UInt32          = 1 << 7
    static let dissolvable: UInt32   = 1 << 8
    static let icePlatform: UInt32   = 1 << 9
    static let secretZone: UInt32    = 1 << 10

    static let allHeroes: UInt32     = acidHero | nitrogenHero
    static let allSolid: UInt32      = ground | door | dissolvable | icePlatform
}
