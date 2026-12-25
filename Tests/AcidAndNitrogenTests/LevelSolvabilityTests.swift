import XCTest
@testable import AcidAndNitrogen

final class LevelSolvabilityTests: XCTestCase {
    func testAllFiveWorldsAndTenLevelsExist() {
        XCTAssertEqual(LevelCatalog.worlds.count, 5)
        XCTAssertEqual(LevelCatalog.levels.count, 10)
        for id in 1...10 {
            XCTAssertTrue(LevelCatalog.levels.contains(where: { $0.id == id }), "Missing level \(id)")
        }
    }

    func testSpawnsAndExitsAreInsidePlayableBounds() {
        for level in LevelCatalog.levels {
            let maxX = level.worldWidth - 40
            let maxY = level.worldHeight - 40
            XCTAssertGreaterThan(level.acidSpawn.x, 40)
            XCTAssertLessThan(level.acidSpawn.x, maxX)
            XCTAssertGreaterThan(level.acidSpawn.y, 40)
            XCTAssertLessThan(level.acidSpawn.y, maxY)

            XCTAssertGreaterThan(level.nitrogenSpawn.x, 40)
            XCTAssertLessThan(level.nitrogenSpawn.x, maxX)
            XCTAssertGreaterThan(level.nitrogenSpawn.y, 40)
            XCTAssertLessThan(level.nitrogenSpawn.y, maxY)

            XCTAssertEqual(level.acidExit.hero, .acid)
            XCTAssertEqual(level.nitrogenExit.hero, .nitrogen)
            XCTAssertGreaterThan(level.collectibles.count, 0, "Level \(level.id) has no collectibles")
            XCTAssertGreaterThan(level.secretZones.count, 0, "Level \(level.id) has no secret zone")
        }
    }

    func testSaveDataCodableRoundTrip() throws {
        var save = SaveData()
        save.highestUnlockedLevel = 4
        save.levelProgress[1] = LevelProgress(
            completed: true,
            bestTime: 31.5,
            stars: 3,
            collectedIds: ["l1_c1", "l1_c2"],
            secretFound: true
        )
        let encoded = try JSONEncoder().encode(save)
        let decoded = try JSONDecoder().decode(SaveData.self, from: encoded)
        XCTAssertEqual(save, decoded)
        XCTAssertEqual(decoded.totalStars, 3)
        XCTAssertEqual(decoded.totalSecretsFound, 1)
    }
}
