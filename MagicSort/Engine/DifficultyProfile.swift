import Foundation

struct DifficultyProfile: Equatable {
    let colorCount: Int
    let emptyBottleCount: Int
    let scrambleMoves: ClosedRange<Int>
    let hiddenFraction: Double
    let bottleCapacity: Int
    let minimumMixedBottles: Int
    let lockedBottleRange: ClosedRange<Int>

    static func forLevel(_ level: Int) -> DifficultyProfile {
        switch level {
        case 1...4:
            return DifficultyProfile(
                colorCount: 3,
                emptyBottleCount: 1,
                scrambleMoves: 18...28,
                hiddenFraction: 0.15,
                bottleCapacity: 4,
                minimumMixedBottles: 2,
                lockedBottleRange: 0...0
            )
        case 5:
            return DifficultyProfile(
                colorCount: 3,
                emptyBottleCount: 1,
                scrambleMoves: 18...28,
                hiddenFraction: 0.15,
                bottleCapacity: 4,
                minimumMixedBottles: 2,
                lockedBottleRange: 0...1
            )
        case 6...15:
            return DifficultyProfile(
                colorCount: 4,
                emptyBottleCount: 1,
                scrambleMoves: 35...55,
                hiddenFraction: 0.30,
                bottleCapacity: 4,
                minimumMixedBottles: 3,
                lockedBottleRange: 0...1
            )
        case 16...30:
            return DifficultyProfile(
                colorCount: 5,
                emptyBottleCount: 1,
                scrambleMoves: 55...80,
                hiddenFraction: 0.45,
                bottleCapacity: 4,
                minimumMixedBottles: 4,
                lockedBottleRange: 1...2
            )
        default:
            return DifficultyProfile(
                colorCount: 6,
                emptyBottleCount: 1,
                scrambleMoves: 80...110,
                hiddenFraction: 0.55,
                bottleCapacity: 4,
                minimumMixedBottles: 5,
                lockedBottleRange: 1...2
            )
        }
    }
}
