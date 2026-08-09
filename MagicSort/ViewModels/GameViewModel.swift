import Foundation
import Observation

@Observable
final class GameViewModel {
    private(set) var state: GameState
    var selectedBottleIndex: Int?
    private var undoStack: [Move] = []
    private(set) var hasAddedExtraBottle = false

    init(levelIndex: Int) {
        state = LevelGenerator.generate(levelIndex: levelIndex)
        applyInitialBoardStatus()
    }

    init(state: GameState) {
        self.state = state
        applyInitialBoardStatus()
    }

    func selectBottle(at index: Int) -> BottleTapResult {
        guard state.status == .playing else { return .ignored }
        guard state.bottles.indices.contains(index) else { return .ignored }

        if let selected = selectedBottleIndex {
            if selected == index {
                selectedBottleIndex = nil
                return .deselected
            }

            if let transaction = preparePour(from: selected, to: index) {
                selectedBottleIndex = nil
                return .pour(transaction)
            }

            selectedBottleIndex = nil
            return .invalid
        }

        guard PourRules.canSelect(state.bottles[index], in: state.bottles) else {
            if state.bottles[index].isLocked(in: state.bottles) {
                return .invalid
            }
            return .ignored
        }
        selectedBottleIndex = index
        return .selected
    }

    func preparePour(from fromIndex: Int, to toIndex: Int) -> PourTransaction? {
        guard fromIndex != toIndex else { return nil }
        guard state.bottles.indices.contains(fromIndex),
              state.bottles.indices.contains(toIndex) else { return nil }

        let source = state.bottles[fromIndex]
        let destination = state.bottles[toIndex]

        guard PourRules.canPour(from: source, to: destination, in: state.bottles),
              let color = source.topColor else { return nil }

        let sectionCount = min(
            PourRules.topPourableCount(in: source),
            destination.availableSpace
        )
        guard sectionCount > 0 else { return nil }

        return PourTransaction(
            fromIndex: fromIndex,
            toIndex: toIndex,
            color: color,
            sectionCount: sectionCount
        )
    }

    @discardableResult
    func commitPour(_ transaction: PourTransaction) -> PourResult {
        var source = state.bottles[transaction.fromIndex]
        var destination = state.bottles[transaction.toIndex]

        let pouredSections: [Section] = {
            guard let topColor = source.topColor else { return [] }
            return source.sections.suffix(PourRules.topPourableCount(in: source)).filter { $0.color == topColor }
        }()

        let pouredCount = PourRules.pour(from: &source, to: &destination, in: state.bottles)
        guard pouredCount > 0 else { return .invalid }

        let move = Move(
            fromIndex: transaction.fromIndex,
            toIndex: transaction.toIndex,
            pouredSections: Array(pouredSections.prefix(pouredCount)),
            previousMoveCount: state.moveCount
        )

        state.bottles[transaction.fromIndex] = source
        state.bottles[transaction.toIndex] = destination
        state.moveCount += 1
        undoStack.append(move)

        return evaluateBoardAfterMove(pouredCount: pouredCount)
    }

    /// Direct pour for unit tests — skips animation pipeline.
    @discardableResult
    func attemptPour(from fromIndex: Int, to toIndex: Int) -> PourResult {
        guard let transaction = preparePour(from: fromIndex, to: toIndex) else { return .invalid }
        selectedBottleIndex = nil
        return commitPour(transaction)
    }

    func undo() -> Bool {
        guard let move = undoStack.popLast() else { return false }

        for section in move.pouredSections.reversed() {
            _ = state.bottles[move.toIndex].pop()
            state.bottles[move.fromIndex].push(section)
        }

        state.bottles[move.fromIndex].enforceTopRevealed()
        state.bottles[move.toIndex].enforceTopRevealed()
        state.moveCount = move.previousMoveCount
        state.status = .playing
        selectedBottleIndex = nil
        return true
    }

    func restart() {
        state = LevelGenerator.generate(levelIndex: state.levelIndex)
        selectedBottleIndex = nil
        undoStack.removeAll()
        hasAddedExtraBottle = false
        applyInitialBoardStatus()
    }

    var canUndo: Bool { !undoStack.isEmpty }

    var canAddBottle: Bool {
        !hasAddedExtraBottle && state.status != .won
    }

    @discardableResult
    func addEmptyBottle() -> Bool {
        guard canAddBottle else { return false }

        let capacity = state.bottles.first?.capacity ?? 4
        state.bottles.append(Bottle.empty(capacity: capacity))
        hasAddedExtraBottle = true
        selectedBottleIndex = nil

        if PourRules.isWin(bottles: state.bottles) {
            state.status = .won
        } else if !PourRules.hasValidMove(bottles: state.bottles) {
            state.status = .stuck
        } else {
            state.status = .playing
        }
        return true
    }

    func unlockedBottleIDs(comparedTo previousBottles: [Bottle]) -> [UUID] {
        state.bottles.compactMap { bottle in
            guard bottle.unlockKeyBottleID != nil else { return nil }
            let wasLocked = bottle.isLocked(in: previousBottles)
            let isLockedNow = bottle.isLocked(in: state.bottles)
            return wasLocked && !isLockedNow ? bottle.id : nil
        }
    }

    func cappedBottleIDs() -> Set<UUID> {
        Set(state.bottles.filter { $0.isSorted && !$0.isEmpty }.map(\.id))
    }

    private func applyInitialBoardStatus() {
        if PourRules.isWin(bottles: state.bottles) {
            state.status = .won
        } else if !PourRules.hasValidMove(bottles: state.bottles) {
            state.status = .stuck
        } else {
            state.status = .playing
        }
    }

    private func evaluateBoardAfterMove(pouredCount: Int) -> PourResult {
        if PourRules.isWin(bottles: state.bottles) {
            state.status = .won
            return .won
        }

        if !PourRules.hasValidMove(bottles: state.bottles) {
            state.status = .stuck
            return .stuck
        }

        return .poured(count: pouredCount)
    }
}

enum PourResult: Equatable {
    case invalid
    case poured(count: Int)
    case won
    case stuck
}
