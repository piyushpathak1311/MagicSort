import Foundation
import Observation

@Observable
final class ProgressStore {
    private enum Keys {
        static let highestUnlocked = "highestUnlockedLevel"
        static let bestMovesPrefix = "bestMoves_"
    }

    var highestUnlockedLevel: Int {
        didSet {
            UserDefaults.standard.set(highestUnlockedLevel, forKey: Keys.highestUnlocked)
        }
    }

    init() {
        let stored = UserDefaults.standard.integer(forKey: Keys.highestUnlocked)
        highestUnlockedLevel = max(1, stored == 0 ? 1 : stored)
    }

    func bestMoves(for level: Int) -> Int? {
        let value = UserDefaults.standard.integer(forKey: Keys.bestMovesPrefix + "\(level)")
        return value == 0 ? nil : value
    }

    func recordWin(level: Int, moves: Int) {
        let key = Keys.bestMovesPrefix + "\(level)"
        let existing = UserDefaults.standard.integer(forKey: key)
        if existing == 0 || moves < existing {
            UserDefaults.standard.set(moves, forKey: key)
        }

        if level >= highestUnlockedLevel {
            highestUnlockedLevel = min(level + 1, 30)
        }
    }
}
