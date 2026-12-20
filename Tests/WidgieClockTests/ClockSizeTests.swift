import XCTest
@testable import WidgieClock

@MainActor
final class ClockSizeTests: XCTestCase {
    func testHalfSizeUsesHalfTheFullClockSize() {
        let defaults = UserDefaults(suiteName: "WidgieClockTests.ClockSize")!
        defaults.removePersistentDomain(forName: "WidgieClockTests.ClockSize")

        let model = AppModel(defaults: defaults)
        XCTAssertEqual(model.clockSize, AppModel.fullSize)

        model.toggleHalfSize()
        XCTAssertTrue(model.isHalfSize)
        XCTAssertEqual(model.clockSize, AppModel.halfSize)
        XCTAssertEqual(model.clockSize * 2, AppModel.fullSize)
    }
}
