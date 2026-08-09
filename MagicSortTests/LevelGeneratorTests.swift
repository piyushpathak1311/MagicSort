import XCTest
@testable import MagicSort

final class LevelGeneratorTests: XCTestCase {
    func testGeneratedLevelIsNotAlreadyWon() {
        for level in 1...10 {
            let state = LevelGenerator.generate(levelIndex: level)
            XCTAssertFalse(PourRules.isWin(bottles: state.bottles), "Level \(level) should not start solved")
            XCTAssertGreaterThan(state.bottles.count, 1)
        }
    }

    func testGeneratedLevelsHaveMixedColorBottles() {
        for level in 1...15 {
            let state = LevelGenerator.generate(levelIndex: level)
            let profile = DifficultyProfile.forLevel(level)
            let mixedCount = state.bottles.filter(\.hasMixedColors).count
            XCTAssertGreaterThanOrEqual(
                mixedCount,
                profile.minimumMixedBottles,
                "Level \(level) should have at least \(profile.minimumMixedBottles) mixed bottles"
            )
        }
    }

    func testSameLevelProducesSameSeed() {
        let first = LevelGenerator.generate(levelIndex: 7)
        let second = LevelGenerator.generate(levelIndex: 7)
        XCTAssertEqual(first.levelSeed, second.levelSeed)
        XCTAssertEqual(first.bottles.count, second.bottles.count)
    }

    func testHiddenSectionsRevealOnTop() {
        for level in 1...20 {
            let state = LevelGenerator.generate(levelIndex: level)
            for bottle in state.bottles where !bottle.isEmpty {
                XCTAssertFalse(bottle.topSection?.isHidden ?? false, "Level \(level) top must never be ?")
                XCTAssertTrue(bottle.isTopRevealed, "Level \(level) top must be visible")
            }
        }
    }

    func testHiddenSectionsOnlyBelowTop() {
        let state = LevelGenerator.generate(levelIndex: 15)
        for bottle in state.bottles where bottle.sectionCount > 1 {
            for index in 0..<(bottle.sectionCount - 1) {
                // lower sections may or may not be hidden — that's fine
                _ = bottle.sections[index].isHidden
            }
            XCTAssertFalse(bottle.topSection?.isHidden ?? false)
        }
    }
}
