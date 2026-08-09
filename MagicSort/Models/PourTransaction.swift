import Foundation

struct PourTransaction: Equatable {
    let fromIndex: Int
    let toIndex: Int
    let color: SectionColor
    let sectionCount: Int
}

enum BottleTapResult: Equatable {
    case ignored
    case selected
    case deselected
    case invalid
    case pour(PourTransaction)
}
