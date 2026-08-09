import SwiftUI

enum GameTheme {
    static let spaceTop = Color(red: 0.05, green: 0.07, blue: 0.16)
    static let spaceBottom = Color(red: 0.10, green: 0.12, blue: 0.24)
    static let panelBlue = Color(red: 0.11, green: 0.16, blue: 0.32)
    static let panelBorder = Color(red: 0.45, green: 0.35, blue: 0.85)
    static let levelRed = Color(red: 0.88, green: 0.22, blue: 0.28)
    static let levelBlue = Color(red: 0.22, green: 0.48, blue: 0.92)
    static let superHardRed = Color(red: 0.95, green: 0.18, blue: 0.22)
    static let clothPinkTop = Color(red: 1.0, green: 0.78, blue: 0.82)
    static let clothPinkBottom = Color(red: 0.90, green: 0.52, blue: 0.62)
    static let hiddenLayerTop = Color(red: 0.14, green: 0.14, blue: 0.18)
    static let hiddenLayerBottom = Color(red: 0.06, green: 0.06, blue: 0.10)

    static func difficulty(for level: Int) -> LevelDifficulty {
        switch level {
        case 1...5: return .easy
        case 6...15: return .hard
        default: return .superHard
        }
    }
}

enum LevelDifficulty {
    case easy, hard, superHard

    var skullCount: Int {
        switch self {
        case .easy: return 0
        case .hard: return 2
        case .superHard: return 3
        }
    }

    var label: String? {
        switch self {
        case .easy: return nil
        case .hard: return "HARD"
        case .superHard: return "SUPER HARD"
        }
    }
}
