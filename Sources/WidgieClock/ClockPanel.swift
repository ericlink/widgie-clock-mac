import AppKit

@MainActor
final class ClockPanel: NSPanel {
    var isDragEnabled = false
    var mouseLocation: () -> NSPoint = { NSEvent.mouseLocation }

    private var dragStartMouse: NSPoint?
    private var dragStartOrigin: NSPoint?

    override func sendEvent(_ event: NSEvent) {
        guard isDragEnabled else {
            resetDrag()
            super.sendEvent(event)
            return
        }

        switch event.type {
        case .leftMouseDown:
            dragStartMouse = mouseLocation()
            dragStartOrigin = frame.origin
            super.sendEvent(event)
        case .leftMouseDragged:
            guard let dragStartMouse, let dragStartOrigin else {
                super.sendEvent(event)
                return
            }
            let mouse = mouseLocation()
            setFrameOrigin(
                NSPoint(
                    x: dragStartOrigin.x + mouse.x - dragStartMouse.x,
                    y: dragStartOrigin.y + mouse.y - dragStartMouse.y
                )
            )
        case .leftMouseUp:
            resetDrag()
            super.sendEvent(event)
        default:
            super.sendEvent(event)
        }
    }

    private func resetDrag() {
        dragStartMouse = nil
        dragStartOrigin = nil
    }
}
