import Foundation

enum GameStatus: Equatable, Codable {
    case playing
    case won
    case stuck
}

struct GameState: Equatable, Codable {
    var bottles: [Bottle]
    var moveCount: Int
    var levelIndex: Int
    var levelSeed: UInt64
    var status: GameStatus

    init(
        bottles: [Bottle],
        moveCount: Int = 0,
        levelIndex: Int = 1,
        levelSeed: UInt64 = 0,
        status: GameStatus = .playing
    ) {
        self.bottles = bottles
        self.moveCount = moveCount
        self.levelIndex = levelIndex
        self.levelSeed = levelSeed
        self.status = status
    }
}
