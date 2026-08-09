import Foundation

struct Bottle: Equatable, Codable, Identifiable {
    let id: UUID
    let capacity: Int
    private(set) var sections: [Section]
    /// When set, this bottle stays locked until the keyed bottle is sorted (full single color + cap).
    var unlockKeyBottleID: UUID?

    init(id: UUID = UUID(), capacity: Int = 4, sections: [Section] = [], unlockKeyBottleID: UUID? = nil) {
        self.id = id
        self.capacity = capacity
        self.sections = Array(sections.prefix(capacity))
        self.unlockKeyBottleID = unlockKeyBottleID
        enforceTopRevealed()
    }

    /// Locked bottles are visible but cannot pour to/from until their key bottle is sorted.
    func isLocked(in bottles: [Bottle]) -> Bool {
        guard let keyID = unlockKeyBottleID else { return false }
        guard let keyBottle = bottles.first(where: { $0.id == keyID }) else { return true }
        return !(keyBottle.isSorted && !keyBottle.isEmpty)
    }

    func isKeyBottle(in bottles: [Bottle]) -> Bool {
        bottles.contains { $0.unlockKeyBottleID == id }
    }

    var isEmpty: Bool { sections.isEmpty }
    var isFull: Bool { sections.count >= capacity }
    var availableSpace: Int { capacity - sections.count }
    var sectionCount: Int { sections.count }

    /// Top of the stack — the only layer that can be poured.
    var topSection: Section? { sections.last }

    /// Color of the top stack layer (always visible to the player).
    var topColor: SectionColor? { topSection?.color }

    var isHomogeneous: Bool {
        guard let firstColor = sections.first?.color else { return true }
        return sections.allSatisfy { $0.color == firstColor }
    }

    var hasMixedColors: Bool {
        sectionCount > 1 && !isHomogeneous
    }

    var isSorted: Bool {
        guard !isEmpty else { return true }
        guard isFull else { return false }
        return isHomogeneous && sections.allSatisfy(\.isRevealed)
    }

    /// True when the top layer is visible — required before pouring from this bottle.
    var isTopRevealed: Bool {
        topSection?.isRevealed ?? false
    }

    mutating func push(_ section: Section) {
        guard availableSpace > 0 else { return }
        sections.append(section)
        enforceTopRevealed()
    }

    @discardableResult
    mutating func pop() -> Section? {
        let section = sections.popLast()
        enforceTopRevealed()
        return section
    }

    /// The top layer must never stay hidden — only lower layers show "?".
    mutating func enforceTopRevealed() {
        guard !sections.isEmpty else { return }
        sections[sections.count - 1].reveal()
    }

    /// Hidden "?" sections may only exist below the top stack layer.
    mutating func hideLowerSections(where shouldHide: (Int) -> Bool) {
        guard sections.count > 1 else { return }
        for index in 0..<(sections.count - 1) where shouldHide(index) {
            sections[index].isHidden = true
        }
        enforceTopRevealed()
    }

    static func filled(with color: SectionColor, capacity: Int) -> Bottle {
        Bottle(
            capacity: capacity,
            sections: (0..<capacity).map { _ in Section(color: color) }
        )
    }

    static func empty(capacity: Int) -> Bottle {
        Bottle(capacity: capacity)
    }
}
