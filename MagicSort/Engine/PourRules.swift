import Foundation

/// Stack-based pour rules: only the top layer moves, never middle or bottom sections.
enum PourRules {
    // MARK: - Selection

    /// Player may pick a bottle only when it has liquid, the top layer is visible, and it is not locked.
    static func canSelect(_ bottle: Bottle, in bottles: [Bottle]) -> Bool {
        !bottle.isLocked(in: bottles) && !bottle.isEmpty && bottle.isTopRevealed
    }

    // MARK: - Destination

    /// Legal pour targets:
    /// - Neither bottle is locked
    /// - Destination is not the source
    /// - Destination has space
    /// - Destination is empty, OR its top color matches the source top color
    static func canPour(from source: Bottle, to destination: Bottle, in bottles: [Bottle]) -> Bool {
        guard canSelect(source, in: bottles) else { return false }
        guard !destination.isLocked(in: bottles) else { return false }
        guard source.id != destination.id else { return false }
        guard destination.availableSpace > 0 else { return false }

        guard let sourceTopColor = source.topColor else { return false }

        if destination.isEmpty { return true }
        return destination.topColor == sourceTopColor
    }

    // MARK: - Pouring (stack LIFO)

    /// Removes liquid only from the top of the source stack.
    /// All consecutive top layers of the same color move together, up to destination space.
    @discardableResult
    static func pour(
        from source: inout Bottle,
        to destination: inout Bottle,
        in bottles: [Bottle],
        maxSections: Int? = nil
    ) -> Int {
        guard canPour(from: source, to: destination, in: bottles) else { return 0 }
        guard source.topColor != nil else { return 0 }

        let limit = maxSections ?? topPourableCount(in: source)
        var pouredCount = 0

        while pouredCount < limit,
              destination.availableSpace > 0,
              canPour(from: source, to: destination, in: bottles) {
            guard let section = source.pop() else { break }
            destination.push(section)
            pouredCount += 1
        }

        source.enforceTopRevealed()
        destination.enforceTopRevealed()
        return pouredCount
    }

    /// How many same-color layers sit on top of the stack (the pourable block).
    /// Hidden "?" layers break the chain even when they share the top color.
    static func topPourableCount(in bottle: Bottle) -> Int {
        guard let topColor = bottle.topColor else { return 0 }
        var count = 0
        for section in bottle.sections.reversed() {
            guard section.isRevealed, section.color == topColor else { break }
            count += 1
        }
        return count
    }

    // MARK: - Win

    static func isWin(bottles: [Bottle]) -> Bool {
        bottles.allSatisfy { $0.isEmpty || $0.isSorted }
    }

    // MARK: - Soft lock

    static func hasValidMove(bottles: [Bottle]) -> Bool {
        for fromIndex in bottles.indices {
            guard canSelect(bottles[fromIndex], in: bottles) else { continue }
            for toIndex in bottles.indices where fromIndex != toIndex {
                if canPour(from: bottles[fromIndex], to: bottles[toIndex], in: bottles) {
                    return true
                }
            }
        }
        return false
    }
}
