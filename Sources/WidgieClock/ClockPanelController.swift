import AppKit
import SwiftUI

@MainActor
final class ClockPanelController: NSObject, NSWindowDelegate {
    private let model: AppModel
    private let panel: NSPanel

    init(model: AppModel) {
        self.model = model
        let size = model.clockSize
        panel = ClockPanel(
            contentRect: NSRect(origin: model.savedOrigin(size: size), size: NSSize(width: size, height: size)),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        super.init()

        panel.delegate = self
        panel.contentView = NSHostingView(rootView: ClockFaceView(model: model))
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.hidesOnDeactivate = false
        model.attach(panel: panel)
        panel.orderFrontRegardless()
    }

    func windowDidMove(_ notification: Notification) {
        model.savePosition()
    }
}

class ClockPanel: NSPanel {
    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown,
           isMovableByWindowBackground,
           !ignoresMouseEvents {
            performDrag(with: event)
            return
        }
        super.sendEvent(event)
    }
}
