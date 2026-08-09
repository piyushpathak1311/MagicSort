import Foundation

struct Move: Equatable, Codable {
    let fromIndex: Int
    let toIndex: Int
    let pouredSections: [Section]
    let previousMoveCount: Int
}
