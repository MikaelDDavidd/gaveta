import AppKit
import GavetaCore

/// Avisa quando o ponteiro chega no relógio ou sai dele. Monitor de mouse não pede permissão nem usa timer.
final class ClockWatcher {
    var onEnter: (() -> Void)?
    /// Recebe se houve clique enquanto o ponteiro esteve lá.
    var onLeave: ((Bool) -> Void)?
    private var monitor: Any?
    private var inside = false
    private var clicked = false

    func watch(_ on: Bool) {
        if on, monitor == nil {
            monitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDown]) { [weak self] event in
                self?.handle(click: event.type == .leftMouseDown)
            }
        } else if !on, let monitor {
            NSEvent.removeMonitor(monitor)
            (self.monitor, inside, clicked) = (nil, false, false)
        }
    }

    private func handle(click: Bool) {
        let now = pointerOnClock()
        if now && click { clicked = true }
        guard now != inside else { return }
        inside = now
        if now {
            onEnter?()
        } else {
            onLeave?(clicked)
            clicked = false
        }
    }

    private func pointerOnClock() -> Bool {
        let pointer = NSEvent.mouseLocation
        return NSScreen.screens.contains { screen in
            let bar = max(screen.frame.maxY - screen.visibleFrame.maxY, NSStatusBar.system.thickness)
            return ClockZone.contains(pointer, screen: screen.frame, barHeight: bar)
        }
    }
}
