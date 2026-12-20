import AppKit
import XCTest
@testable import WidgieClock

@MainActor
final class ClockSizePersistenceTests: XCTestCase {
    func testHalfSizeKeepsCenterAndPersistsSizeAndPosition() throws {
        _ = NSApplication.shared
        let suiteName = "WidgieClockTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let model = AppModel(defaults: defaults)
        let panel = ClockPanel(
            contentRect: NSRect(x: 100, y: 200, width: 130, height: 130),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        defer { panel.close() }
        model.attach(panel: panel)

        XCTAssertEqual(model.clockSize, AppModel.fullSize)
        model.toggleHalfSize()
        XCTAssertTrue(model.isHalfSize)
        XCTAssertEqual(panel.frame, NSRect(x: 132.5, y: 232.5, width: 65, height: 65))
        XCTAssertTrue(panel.ignoresMouseEvents)

        let restored = AppModel(defaults: defaults)
        XCTAssertTrue(restored.isHalfSize)
        XCTAssertEqual(restored.clockSize, AppModel.halfSize)
        XCTAssertEqual(restored.savedOrigin(size: restored.clockSize), panel.frame.origin)

        model.toggleHalfSize()
        XCTAssertEqual(panel.frame, NSRect(x: 100, y: 200, width: 130, height: 130))
        XCTAssertFalse(AppModel(defaults: defaults).isHalfSize)
    }
}
