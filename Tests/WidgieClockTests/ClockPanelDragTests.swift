import AppKit
import XCTest
@testable import WidgieClock

@MainActor
final class ClockPanelDragTests: XCTestCase {
    func testDragMovesPanelWhenEnabled() {
        let panel = makePanel()
        panel.isDragEnabled = true
        var mouse = NSPoint(x: 40, y: 50)
        panel.mouseLocation = { mouse }

        panel.sendEvent(mouseEvent(.leftMouseDown, window: panel))
        mouse = NSPoint(x: 70, y: 90)
        panel.sendEvent(mouseEvent(.leftMouseDragged, window: panel))

        XCTAssertEqual(panel.frame.origin.x, 130, accuracy: 0.001)
        XCTAssertEqual(panel.frame.origin.y, 140, accuracy: 0.001)
    }

    func testDragDoesNotMovePanelWhenDisabled() {
        let panel = makePanel()
        panel.isDragEnabled = false
        var mouse = NSPoint(x: 40, y: 50)
        panel.mouseLocation = { mouse }

        panel.sendEvent(mouseEvent(.leftMouseDown, window: panel))
        mouse = NSPoint(x: 70, y: 90)
        panel.sendEvent(mouseEvent(.leftMouseDragged, window: panel))

        XCTAssertEqual(panel.frame.origin.x, 100, accuracy: 0.001)
        XCTAssertEqual(panel.frame.origin.y, 100, accuracy: 0.001)
    }

    private func makePanel() -> ClockPanel {
        ClockPanel(
            contentRect: NSRect(x: 100, y: 100, width: 130, height: 130),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
    }

    private func mouseEvent(_ type: NSEvent.EventType, window: NSWindow) -> NSEvent {
        NSEvent.mouseEvent(
            with: type,
            location: NSPoint(x: 20, y: 20),
            modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber,
            context: nil,
            eventNumber: 1,
            clickCount: 1,
            pressure: 1
        )!
    }
}
