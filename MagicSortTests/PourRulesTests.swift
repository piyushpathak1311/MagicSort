import XCTest
@testable import MagicSort

final class PourRulesTests: XCTestCase {
    func testCanSelectRequiresLiquid() {
        XCTAssertFalse(PourRules.canSelect(.empty(capacity: 4), in: []))
        XCTAssertTrue(PourRules.canSelect(Bottle(sections: [Section(color: .red)]), in: []))
    }

    func testCanPourIntoEmptyBottle() {
        let source = Bottle(sections: [Section(color: .red)])
        let destination = Bottle.empty(capacity: 4)
        let bottles = [source, destination]
        XCTAssertTrue(PourRules.canPour(from: source, to: destination, in: bottles))
    }

    func testCannotPourIntoSelf() {
        let bottle = Bottle(sections: [Section(color: .red)])
        XCTAssertFalse(PourRules.canPour(from: bottle, to: bottle, in: [bottle]))
    }

    func testCannotPourWhenDestinationFull() {
        let source = Bottle(sections: [Section(color: .red)])
        let destination = Bottle.filled(with: .blue, capacity: 4)
        let bottles = [source, destination]
        XCTAssertFalse(PourRules.canPour(from: source, to: destination, in: bottles))
    }

    func testCannotPourMismatchedColors() {
        let source = Bottle(sections: [Section(color: .red)])
        let destination = Bottle(sections: [Section(color: .blue)])
        let bottles = [source, destination]
        XCTAssertFalse(PourRules.canPour(from: source, to: destination, in: bottles))
    }

    func testCanPourMatchingTopColor() {
        let source = Bottle(sections: [Section(color: .red)])
        let destination = Bottle(sections: [
            Section(color: .blue),
            Section(color: .red)
        ])
        let bottles = [source, destination]
        XCTAssertTrue(PourRules.canPour(from: source, to: destination, in: bottles))
    }

    func testPourMultipleSameColorSections() {
        var source = Bottle(sections: [
            Section(color: .green),
            Section(color: .red),
            Section(color: .red)
        ])
        var destination = Bottle.empty(capacity: 4)
        let bottles = [source, destination]

        let count = PourRules.pour(from: &source, to: &destination, in: bottles)
        XCTAssertEqual(count, 2)
        XCTAssertEqual(source.sections.count, 1)
        XCTAssertEqual(destination.sections.count, 2)
    }

    func testPourStopsWhenDestinationFull() {
        var source = Bottle(sections: [
            Section(color: .red),
            Section(color: .red),
            Section(color: .red)
        ])
        var destination = Bottle(sections: [
            Section(color: .blue),
            Section(color: .red),
            Section(color: .red)
        ])
        let bottles = [source, destination]

        let count = PourRules.pour(from: &source, to: &destination, in: bottles)
        XCTAssertEqual(count, 1)
        XCTAssertEqual(destination.sections.count, 4)
        XCTAssertEqual(source.sections.count, 2)
    }

    func testWinDetection() {
        let sorted = [
            Bottle.filled(with: .red, capacity: 4),
            Bottle.filled(with: .blue, capacity: 4),
            Bottle.empty(capacity: 4)
        ]
        XCTAssertTrue(PourRules.isWin(bottles: sorted))

        let mixed = [
            Bottle(sections: [
                Section(color: .red),
                Section(color: .blue),
                Section(color: .red),
                Section(color: .red)
            ]),
            Bottle.filled(with: .blue, capacity: 4),
            Bottle.empty(capacity: 4)
        ]
        XCTAssertFalse(PourRules.isWin(bottles: mixed))
        XCTAssertTrue(mixed[0].hasMixedColors)

        let partialSingleColor = [
            Bottle(sections: [Section(color: .red), Section(color: .red)]),
            Bottle.filled(with: .blue, capacity: 4),
            Bottle.empty(capacity: 4)
        ]
        XCTAssertFalse(PourRules.isWin(bottles: partialSingleColor))
    }

    func testHasValidMoveWhenPourExists() {
        let bottles = [
            Bottle(sections: [Section(color: .red)]),
            Bottle.empty(capacity: 4)
        ]
        XCTAssertTrue(PourRules.hasValidMove(bottles: bottles))
    }

    func testHasValidMoveFalseWhenStuck() {
        let bottles = [
            Bottle(sections: [Section(color: .red)]),
            Bottle(sections: [Section(color: .blue)])
        ]
        XCTAssertFalse(PourRules.hasValidMove(bottles: bottles))
    }

    func testPourOnlyFromTopOfStack() {
        var source = Bottle(sections: [
            Section(color: .green),
            Section(color: .red),
            Section(color: .red)
        ])
        var destination = Bottle.empty(capacity: 4)
        let bottles = [source, destination]

        let count = PourRules.pour(from: &source, to: &destination, in: bottles)
        XCTAssertEqual(count, 2)
        XCTAssertEqual(source.topColor, .green)
        XCTAssertEqual(destination.topColor, .red)
    }

    func testCannotPourWhenTopColorsMismatch() {
        let source = Bottle(sections: [Section(color: .red)])
        let destination = Bottle(sections: [Section(color: .blue)])
        let bottles = [source, destination]
        XCTAssertFalse(PourRules.canPour(from: source, to: destination, in: bottles))
    }

    func testTopPourableCountStopsAtHiddenSection() {
        let bottle = Bottle(sections: [
            Section(color: .blue, isHidden: true),
            Section(color: .blue),
            Section(color: .blue)
        ])
        XCTAssertEqual(PourRules.topPourableCount(in: bottle), 2)
    }

    func testPourDoesNotIncludeHiddenSameColorBelow() {
        var source = Bottle(sections: [
            Section(color: .red, isHidden: true),
            Section(color: .red)
        ])
        var destination = Bottle.empty(capacity: 4)
        let bottles = [source, destination]

        let count = PourRules.pour(from: &source, to: &destination, in: bottles)
        XCTAssertEqual(count, 1)
        XCTAssertEqual(source.sections.count, 1)
        XCTAssertEqual(source.topColor, .red)
        XCTAssertTrue(source.isTopRevealed)
        XCTAssertEqual(destination.sections.count, 1)
    }

    func testPourMultipleRevealedThenRevealHiddenSameColor() {
        var source = Bottle(sections: [
            Section(color: .green, isHidden: true),
            Section(color: .green),
            Section(color: .green)
        ])
        var destination = Bottle.empty(capacity: 4)
        let bottles = [source, destination]

        let count = PourRules.pour(from: &source, to: &destination, in: bottles)
        XCTAssertEqual(count, 2)
        XCTAssertEqual(source.sections.count, 1)
        XCTAssertEqual(source.topColor, .green)
        XCTAssertTrue(source.isTopRevealed)
        XCTAssertEqual(destination.sections.count, 2)
    }

    func testLockedBottleCannotBeSelectedOrUsed() {
        let key = Bottle(sections: [
            Section(color: .blue),
            Section(color: .red)
        ])
        var locked = Bottle(
            sections: [Section(color: .green), Section(color: .yellow)],
            unlockKeyBottleID: key.id
        )
        let empty = Bottle.empty(capacity: 4)
        let bottles = [key, locked, empty]

        XCTAssertTrue(locked.isLocked(in: bottles))
        XCTAssertFalse(PourRules.canSelect(locked, in: bottles))
        XCTAssertFalse(PourRules.canPour(from: key, to: locked, in: bottles))
        XCTAssertFalse(PourRules.canPour(from: locked, to: empty, in: bottles))
    }

    func testLockedBottleUnlocksWhenKeyBottleSorted() {
        let key = Bottle.filled(with: .red, capacity: 4)
        var locked = Bottle(
            sections: [Section(color: .green), Section(color: .yellow)],
            unlockKeyBottleID: key.id
        )
        let bottles = [key, locked, Bottle.empty(capacity: 4)]

        XCTAssertFalse(locked.isLocked(in: bottles))

        var lockedBeforeSort = Bottle(
            sections: [Section(color: .green), Section(color: .yellow)],
            unlockKeyBottleID: key.id
        )
        let mixedKey = Bottle(sections: [
            Section(color: .red),
            Section(color: .blue),
            Section(color: .red),
            Section(color: .red)
        ])
        let lockedBottles = [mixedKey, lockedBeforeSort, Bottle.empty(capacity: 4)]
        XCTAssertTrue(lockedBeforeSort.isLocked(in: lockedBottles))
    }

    func testHasValidMoveIgnoresLockedBottles() {
        let key = Bottle(sections: [Section(color: .red)])
        let locked = Bottle(
            sections: [Section(color: .blue), Section(color: .green)],
            unlockKeyBottleID: key.id
        )
        let bottles = [key, locked, Bottle.empty(capacity: 4)]
        XCTAssertTrue(PourRules.hasValidMove(bottles: bottles))
    }
}
