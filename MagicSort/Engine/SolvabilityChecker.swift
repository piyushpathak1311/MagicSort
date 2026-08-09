import Foundation

/// BFS check that a mixed layout can still reach a solved state.
enum SolvabilityChecker {
    static func isSolvable(bottles: [Bottle], capacity: Int, maxStates: Int = 12_000) -> Bool {
        if PourRules.isWin(bottles: bottles) { return false }

        let targetColors = Set(
            bottles.flatMap(\.sections).map(\.color)
        )
        let emptySlots = bottles.filter(\.isEmpty).count

        guard emptySlots >= 1 else { return false }

        var visited = Set<StateKey>()
        var queue: [[Bottle]] = [bottles]
        visited.insert(StateKey(bottles: bottles))

        while !queue.isEmpty, visited.count < maxStates {
            let current = queue.removeFirst()

            if isGoal(current, capacity: capacity, colors: targetColors) {
                return true
            }

            for from in current.indices where PourRules.canSelect(current[from], in: current) {
                for to in current.indices where from != to {
                    guard PourRules.canPour(from: current[from], to: current[to], in: current) else { continue }

                    var next = current
                    var source = next[from]
                    var destination = next[to]
                    _ = PourRules.pour(from: &source, to: &destination, in: current)
                    next[from] = source
                    next[to] = destination

                    let key = StateKey(bottles: next)
                    if !visited.contains(key) {
                        visited.insert(key)
                        queue.append(next)
                    }
                }
            }
        }

        return false
    }

    private static func isGoal(_ bottles: [Bottle], capacity: Int, colors: Set<SectionColor>) -> Bool {
        guard PourRules.isWin(bottles: bottles) else { return false }

        var colorCounts: [SectionColor: Int] = [:]
        for bottle in bottles where !bottle.isEmpty {
            guard let color = bottle.sections.first?.color else { return false }
            colorCounts[color, default: 0] += bottle.sections.count
        }

        for color in colors {
            if colorCounts[color, default: 0] != capacity {
                return false
            }
        }

        return true
    }

    private struct StateKey: Hashable {
        let signature: String

        init(bottles: [Bottle]) {
            signature = bottles.map { bottle in
                let lockTag = bottle.unlockKeyBottleID?.uuidString ?? ""
                let sortedTag = bottle.isSorted ? "S" : ""
                let sections = bottle.sections.map { section in
                    "\(section.color.rawValue)\(section.isHidden ? "?" : "")"
                }.joined(separator: ",")
                return "\(lockTag)|\(sortedTag)|\(sections)"
            }.joined(separator: "||")
        }
    }
}
