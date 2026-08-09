import Foundation

struct Section: Equatable, Codable, Identifiable {
    let id: UUID
    var color: SectionColor
    var isHidden: Bool

    init(id: UUID = UUID(), color: SectionColor, isHidden: Bool = false) {
        self.id = id
        self.color = color
        self.isHidden = isHidden
    }

    var isRevealed: Bool { !isHidden }

    mutating func reveal() {
        isHidden = false
    }
}
