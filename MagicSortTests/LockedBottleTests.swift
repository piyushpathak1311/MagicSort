import XCTest
@testable import MagicSort

final class LockedBottleTests: XCTestCase {
    func testLevelGeneratorAddsLockedBottlesOnHigherLevels() {
        var sawLocked = false
        for level in 5...20 {
            let state = LevelGenerator.generate(levelIndex: level)
            if state.bottles.contains(where: { $0.unlockKeyBottleID != nil }) {
                sawLocked = true
                break
            }
        }
        XCTAssertTrue(sawLocked, "Higher levels should include at least one locked bottle")
    }

    func testEarlyLevelsHaveNoLockedBottles() {
        for level in 1...4 {
            let state = LevelGenerator.generate(levelIndex: level)
            XCTAssertFalse(
                state.bottles.contains { $0.unlockKeyBottleID != nil },
                "Level \(level) should not have locked bottles"
            )
        }
    }

    func testLockedLevelsRemainSolvable() {
        for level in 5...12 {
            let state = LevelGenerator.generate(levelIndex: level)
            let profile = DifficultyProfile.forLevel(level)
            XCTAssertTrue(
                SolvabilityChecker.isSolvable(bottles: state.bottles, capacity: profile.bottleCapacity),
                "Level \(level) with locked bottles should remain solvable"
            )
        }
    }

    func testViewModelDetectsUnlockAfterKeyBottleSorted() {
        let keyID = UUID()
        let key = Bottle(id: keyID, sections: [
            Section(color: .red),
            Section(color: .blue),
            Section(color: .red),
            Section(color: .red)
        ])
        let locked = Bottle(
            sections: [Section(color: .green), Section(color: .yellow)],
            unlockKeyBottleID: keyID
        )
        let empty = Bottle.empty(capacity: 4)
        let lockedState = [key, locked, empty]

        let lockedViewModel = GameViewModel(state: GameState(bottles: lockedState, levelIndex: 10))
        XCTAssertTrue(lockedViewModel.state.bottles[1].isLocked(in: lockedState))

        let sortedKey = Bottle(id: keyID, capacity: 4, sections: [
            Section(color: .red),
            Section(color: .red),
            Section(color: .red),
            Section(color: .red)
        ])
        let unlockedState = [sortedKey, locked, Bottle(sections: [Section(color: .blue)])]
        let unlockedViewModel = GameViewModel(state: GameState(bottles: unlockedState, levelIndex: 10))
        XCTAssertFalse(unlockedViewModel.state.bottles[1].isLocked(in: unlockedViewModel.state.bottles))
    }
}
