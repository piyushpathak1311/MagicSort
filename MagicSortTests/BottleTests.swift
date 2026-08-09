import XCTest
@testable import MagicSort

final class BottleTests: XCTestCase {
    func testPushAndPop() {
        var bottle = Bottle.empty(capacity: 4)
        bottle.push(Section(color: .red))
        XCTAssertEqual(bottle.sectionCount, 1)
        XCTAssertEqual(bottle.pop()?.color, .red)
        XCTAssertTrue(bottle.isEmpty)
    }

    func testAvailableSpace() {
        var bottle = Bottle.filled(with: .blue, capacity: 4)
        XCTAssertEqual(bottle.availableSpace, 0)
        _ = bottle.pop()
        XCTAssertEqual(bottle.availableSpace, 1)
    }

    func testTopIsAlwaysRevealedOnInit() {
        let bottle = Bottle(sections: [
            Section(color: .red, isHidden: true),
            Section(color: .blue, isHidden: true)
        ])
        XCTAssertFalse(bottle.topSection?.isHidden ?? true)
        XCTAssertTrue(bottle.sections[0].isHidden)
    }

    func testHideLowerSectionsNeverHidesTop() {
        var bottle = Bottle(sections: [
            Section(color: .red),
            Section(color: .blue),
            Section(color: .green)
        ])
        bottle.hideLowerSections { _ in true }
        XCTAssertFalse(bottle.topSection?.isHidden ?? true)
        XCTAssertTrue(bottle.sections[0].isHidden)
        XCTAssertTrue(bottle.sections[1].isHidden)
    }

    func testSingleSectionBottleCannotHideTop() {
        var bottle = Bottle(sections: [Section(color: .red)])
        bottle.hideLowerSections { _ in true }
        XCTAssertFalse(bottle.topSection?.isHidden ?? true)
    }
}
