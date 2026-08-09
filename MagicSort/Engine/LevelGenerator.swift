import Foundation

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 1 : seed
    }

    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1
        return state
    }
}

enum LevelGenerator {
    static func generate(levelIndex: Int) -> GameState {
        let profile = DifficultyProfile.forLevel(levelIndex)

        for attempt in 0..<12 {
            let seed = seed(for: levelIndex, attempt: attempt)
            var rng = SeededRandomNumberGenerator(seed: seed)

            var bottles = mixedState(profile: profile, using: &rng)
            applyHiddenSections(bottles: &bottles, fraction: profile.hiddenFraction, using: &rng)
            enforceAllTopsRevealed(bottles: &bottles)

            if meetsDifficulty(bottles: bottles, profile: profile),
               SolvabilityChecker.isSolvable(bottles: bottles, capacity: profile.bottleCapacity) {
                bottles = finalizeWithLockedBottles(
                    bottles: bottles,
                    profile: profile,
                    capacity: profile.bottleCapacity,
                    using: &rng
                )
                return GameState(
                    bottles: bottles,
                    moveCount: 0,
                    levelIndex: levelIndex,
                    levelSeed: seed,
                    status: .playing
                )
            }
        }

        return fallbackScrambled(levelIndex: levelIndex, profile: profile)
    }

    private static func fallbackScrambled(levelIndex: Int, profile: DifficultyProfile) -> GameState {
        let seed = seed(for: levelIndex, attempt: 999)
        var rng = SeededRandomNumberGenerator(seed: seed)
        var bottles = mixedState(profile: profile, using: &rng)
        applyHiddenSections(bottles: &bottles, fraction: profile.hiddenFraction, using: &rng)
        enforceAllTopsRevealed(bottles: &bottles)
        bottles = finalizeWithLockedBottles(
            bottles: bottles,
            profile: profile,
            capacity: profile.bottleCapacity,
            using: &rng
        )
        return GameState(
            bottles: bottles,
            moveCount: 0,
            levelIndex: levelIndex,
            levelSeed: seed,
            status: .playing
        )
    }

    private static func seed(for levelIndex: Int, attempt: Int) -> UInt64 {
        UInt64(levelIndex &* 9973 &+ attempt &* 7919 &+ 1)
    }

    /// Deals all color units round-robin into bottles so multiple colors share each tube.
    private static func mixedState<R: RandomNumberGenerator>(
        profile: DifficultyProfile,
        using rng: inout R
    ) -> [Bottle] {
        var sections: [Section] = []
        for color in SectionColor.palette(count: profile.colorCount) {
            sections += (0..<profile.bottleCapacity).map { _ in Section(color: color) }
        }
        sections.shuffle(using: &rng)

        let fillableCount = profile.colorCount
        var bottles = (0..<fillableCount).map { _ in
            Bottle.empty(capacity: profile.bottleCapacity)
        }
        bottles += (0..<profile.emptyBottleCount).map { _ in
            Bottle.empty(capacity: profile.bottleCapacity)
        }

        var sectionIndex = 0
        var bottleIndex = 0
        while sectionIndex < sections.count {
            if bottles[bottleIndex].availableSpace > 0 {
                bottles[bottleIndex].push(sections[sectionIndex])
                sectionIndex += 1
            }
            bottleIndex = (bottleIndex + 1) % fillableCount
        }

        return bottles
    }

    private static func solvedState(profile: DifficultyProfile) -> [Bottle] {
        let colors = SectionColor.palette(count: profile.colorCount)
        var bottles = colors.map { Bottle.filled(with: $0, capacity: profile.bottleCapacity) }
        bottles += (0..<profile.emptyBottleCount).map { _ in
            Bottle.empty(capacity: profile.bottleCapacity)
        }
        return bottles
    }

    private static func scramble<R: RandomNumberGenerator>(
        bottles: inout [Bottle],
        moves: Int,
        using rng: inout R
    ) {
        guard bottles.count >= 2 else { return }

        for _ in 0..<moves {
            let fromOptions = bottles.indices.filter { !bottles[$0].isEmpty }
            guard !fromOptions.isEmpty else { continue }

            let from = fromOptions.randomElement(using: &rng)!
            let legalDestinations = bottles.indices.filter {
                $0 != from && PourRules.canPour(from: bottles[from], to: bottles[$0], in: bottles)
            }
            guard let to = legalDestinations.randomElement(using: &rng) else { continue }

            var source = bottles[from]
            var destination = bottles[to]
            let maxSections = scramblePourLimit(from: source, to: destination, using: &rng)
            _ = PourRules.pour(from: &source, to: &destination, in: bottles, maxSections: maxSections)
            bottles[from] = source
            bottles[to] = destination
        }
    }

    private static func scramblePourLimit<R: RandomNumberGenerator>(
        from source: Bottle,
        to destination: Bottle,
        using rng: inout R
    ) -> Int? {
        let topCount = PourRules.topPourableCount(in: source)

        if destination.isEmpty {
            if source.isSorted && source.isFull { return 1 }
            return min(topCount, Int.random(in: 1...2, using: &rng))
        }

        return nil
    }

    private static func applyHiddenSections<R: RandomNumberGenerator>(
        bottles: inout [Bottle],
        fraction: Double,
        using rng: inout R
    ) {
        guard fraction > 0 else { return }

        for index in bottles.indices {
            let sectionCount = bottles[index].sectionCount
            bottles[index].hideLowerSections { sectionIndex in
                let depthBias = Double(sectionIndex) / Double(max(sectionCount - 1, 1))
                let chance = fraction + depthBias * 0.2
                return Double.random(in: 0...1, using: &rng) < min(chance, 0.85)
            }
        }
    }

    private static func finalizeWithLockedBottles<R: RandomNumberGenerator>(
        bottles: [Bottle],
        profile: DifficultyProfile,
        capacity: Int,
        using rng: inout R
    ) -> [Bottle] {
        guard profile.lockedBottleRange.upperBound > 0 else { return bottles }

        let lockCount = Int.random(in: profile.lockedBottleRange, using: &rng)
        guard lockCount > 0 else { return bottles }

        for _ in 0..<24 {
            var candidate = bottles
            applyLockedBottles(lockCount: lockCount, bottles: &candidate, using: &rng)
            if SolvabilityChecker.isSolvable(bottles: candidate, capacity: capacity) {
                return candidate
            }
        }

        if lockCount == 1 {
            let fillable = bottles.indices.filter { !bottles[$0].isEmpty }
            for keyIndex in fillable {
                for lockedIndex in fillable where lockedIndex != keyIndex {
                    var candidate = bottles
                    candidate[lockedIndex].unlockKeyBottleID = candidate[keyIndex].id
                    if SolvabilityChecker.isSolvable(bottles: candidate, capacity: capacity) {
                        return candidate
                    }
                }
            }
        }

        return bottles
    }

    private static func applyLockedBottles<R: RandomNumberGenerator>(
        lockCount: Int,
        bottles: inout [Bottle],
        using rng: inout R
    ) {
        guard lockCount > 0 else { return }

        var usedKeyIDs = Set<UUID>()
        var usedLockedIndices = Set<Int>()

        for _ in 0..<lockCount {
            let fillableIndices = bottles.indices.filter {
                !bottles[$0].isEmpty && !usedLockedIndices.contains($0)
            }
            guard fillableIndices.count >= 2 else { break }

            let keyCandidates = fillableIndices.filter { index in
                !usedKeyIDs.contains(bottles[index].id)
                    && !bottles[index].isKeyBottle(in: bottles)
            }
            guard let keyIndex = keyCandidates.randomElement(using: &rng) else { break }

            let lockCandidates = fillableIndices.filter {
                $0 != keyIndex && !usedLockedIndices.contains($0)
            }
            guard let lockedIndex = lockCandidates.randomElement(using: &rng) else { break }

            bottles[lockedIndex].unlockKeyBottleID = bottles[keyIndex].id
            usedKeyIDs.insert(bottles[keyIndex].id)
            usedLockedIndices.insert(lockedIndex)
        }
    }

    private static func enforceAllTopsRevealed(bottles: inout [Bottle]) {
        for index in bottles.indices {
            bottles[index].enforceTopRevealed()
        }
    }

    private static func mixedBottleCount(bottles: [Bottle]) -> Int {
        bottles.filter(\.hasMixedColors).count
    }

    private static func meetsDifficulty(bottles: [Bottle], profile: DifficultyProfile) -> Bool {
        !PourRules.isWin(bottles: bottles)
            && mixedBottleCount(bottles: bottles) >= profile.minimumMixedBottles
            && bottles.filter { !$0.isEmpty }.count >= 2
    }
}
