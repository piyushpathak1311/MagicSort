import XCTest
@testable import MagicSort

final class GameViewModelTests: XCTestCase {
    func testUndoRestoresMove() {
        let bottles = [
            Bottle(sections: [Section(color: .red), Section(color: .red)]),
            Bottle.empty(capacity: 4),
            Bottle.empty(capacity: 4)
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))

        let result = viewModel.attemptPour(from: 0, to: 1)
        XCTAssertEqual(result, .poured(count: 2))
        XCTAssertEqual(viewModel.state.moveCount, 1)

        XCTAssertTrue(viewModel.undo())
        XCTAssertEqual(viewModel.state.moveCount, 0)
        XCTAssertEqual(viewModel.state.bottles[0].sectionCount, 2)
        XCTAssertTrue(viewModel.state.bottles[1].isEmpty)
    }

    func testEmptyBottleCannotBeSelectedAsSource() {
        let bottles = [
            Bottle.empty(capacity: 4),
            Bottle(sections: [Section(color: .red)])
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))

        let result = viewModel.selectBottle(at: 0)
        XCTAssertEqual(result, .ignored)
        XCTAssertNil(viewModel.selectedBottleIndex)
    }

    func testDetectsStuckState() {
        let bottles = [
            Bottle(sections: [Section(color: .blue), Section(color: .red)]),
            Bottle(sections: [Section(color: .red), Section(color: .blue)])
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))

        XCTAssertEqual(viewModel.state.status, .stuck)
        XCTAssertFalse(PourRules.hasValidMove(bottles: bottles))
    }

    func testPreparePourReturnsTransaction() {
        let bottles = [
            Bottle(sections: [Section(color: .red), Section(color: .red)]),
            Bottle.empty(capacity: 4)
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))

        let transaction = viewModel.preparePour(from: 0, to: 1)
        XCTAssertEqual(transaction?.sectionCount, 2)
        XCTAssertEqual(transaction?.color, .red)
        XCTAssertEqual(viewModel.state.bottles[0].sectionCount, 2)
    }

    func testCappedBottleIDsWhenSorted() {
        let bottles = [
            Bottle.filled(with: .red, capacity: 4),
            Bottle(sections: [Section(color: .blue), Section(color: .red)])
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))
        XCTAssertTrue(viewModel.cappedBottleIDs().contains(bottles[0].id))
        XCTAssertFalse(viewModel.cappedBottleIDs().contains(bottles[1].id))
    }

    func testAddEmptyBottleAppendsOneBottle() {
        let bottles = [
            Bottle(sections: [Section(color: .red), Section(color: .blue)]),
            Bottle.empty(capacity: 4)
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))

        XCTAssertTrue(viewModel.canAddBottle)
        XCTAssertTrue(viewModel.addEmptyBottle())
        XCTAssertEqual(viewModel.state.bottles.count, 3)
        XCTAssertTrue(viewModel.state.bottles[2].isEmpty)
        XCTAssertFalse(viewModel.canAddBottle)
    }

    func testAddEmptyBottleUnsticksBoard() {
        let bottles = [
            Bottle(sections: [Section(color: .blue), Section(color: .red)]),
            Bottle(sections: [Section(color: .red), Section(color: .blue)])
        ]
        let viewModel = GameViewModel(state: GameState(bottles: bottles, levelIndex: 1))
        XCTAssertEqual(viewModel.state.status, .stuck)

        XCTAssertTrue(viewModel.addEmptyBottle())
        XCTAssertEqual(viewModel.state.status, .playing)
        XCTAssertTrue(PourRules.hasValidMove(bottles: viewModel.state.bottles))
    }
}
