import AppKit
import XCTest
@testable import WidgieClock

final class ClockInteractionTests: XCTestCase {
    @MainActor
    func testUnlockedClockStartsNativeDraggingAndLockedClockDoesNot() throws {
        _ = NSApplication.shared
        let suiteName = "WidgieClockTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let model = AppModel(defaults: defaults)
        let panel = DragTrackingPanel(
            contentRect: NSRect(x: 100, y: 200, width: 130, height: 130),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        defer { panel.close() }
        model.attach(panel: panel)
        let event = try XCTUnwrap(NSEvent.mouseEvent(
            with: .leftMouseDown,
            location: NSPoint(x: 65, y: 65),
            modifierFlags: [],
            timestamp: 0,
            windowNumber: panel.windowNumber,
            context: nil,
            eventNumber: 1,
            clickCount: 1,
            pressure: 1
        ))

        XCTAssertTrue(panel.ignoresMouseEvents)
        XCTAssertFalse(panel.isMovableByWindowBackground)
        panel.sendEvent(event)
        XCTAssertEqual(panel.dragCount, 0)

        model.toggleLocked()
        XCTAssertFalse(panel.ignoresMouseEvents)
        XCTAssertTrue(panel.isMovableByWindowBackground)
        panel.sendEvent(event)
        XCTAssertEqual(panel.dragCount, 1)

        model.toggleLocked()
        panel.sendEvent(event)
        XCTAssertEqual(panel.dragCount, 1)
    }

    @MainActor
    func testHalfSizePreservesTopLeftAndPersistsSizeAndPosition() throws {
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

        XCTAssertEqual(model.clockSize, 130)
        model.toggleHalfSize()
        XCTAssertTrue(model.isHalfSize)
        XCTAssertEqual(panel.frame, NSRect(x: 100, y: 265, width: 65, height: 65))
        XCTAssertTrue(panel.ignoresMouseEvents)

        let restored = AppModel(defaults: defaults)
        XCTAssertTrue(restored.isHalfSize)
        XCTAssertEqual(restored.clockSize, 65)
        XCTAssertEqual(restored.savedOrigin(size: restored.clockSize), panel.frame.origin)

        model.toggleHalfSize()
        XCTAssertEqual(panel.frame, NSRect(x: 100, y: 200, width: 130, height: 130))
        XCTAssertFalse(AppModel(defaults: defaults).isHalfSize)
    }
}

@MainActor
private final class DragTrackingPanel: ClockPanel {
    var dragCount = 0

    override func performDrag(with event: NSEvent) {
        dragCount += 1
    }
}
