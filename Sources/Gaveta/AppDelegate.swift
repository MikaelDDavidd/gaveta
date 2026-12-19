import AppKit
import BarraKit
import os
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var statusItem: NSStatusItem?
    private let drawer = Drawer()
    private var window: NSWindow?
    private let logger = Logger(subsystem: "dev.mikaeldavid.gaveta", category: "barra")

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = BarPlacement.statusItem(length: NSStatusItem.squareLength, name: "Gaveta", fromRight: 300)
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem = item
        drawer.onChange = { [weak self] in self?.updateIcon() }
        updateIcon()
        drawer.start()
        if drawer.hidden.isEmpty { showChooser() }
    }

    /// Abrir o app de novo pelo Finder mostra a escolha, caso o ícone esteja fora de vista.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showChooser()
        return false
    }

    private func updateIcon() {
        let (symbol, label) = switch drawer.state {
        case .open: ("chevron.right", "Esconder ícones")
        case .closed: ("chevron.left", "Mostrar ícones guardados")
        case .unavailable: ("exclamationmark.triangle", "O macOS recusou esconder os ícones")
        }
        statusItem?.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        statusItem?.button?.toolTip = label
    }

    @objc private func clicked() {
        let event = NSApplication.shared.currentEvent
        logger.notice("clique na seta, guardados: \(self.drawer.hidden.count, privacy: .public)")
        let wantsMenu = event?.type == .rightMouseUp
            || event?.modifierFlags.isDisjoint(with: [.control, .option]) == false
        if wantsMenu {
            showMenu()
        } else if drawer.hidden.isEmpty || drawer.state == .unavailable {
            showChooser()
        } else {
            drawer.toggle()
        }
    }

    private func showMenu() {
        let menu = NSMenu()
        menu.addItem(withTitle: "Escolher ícones…", action: #selector(showChooser), keyEquivalent: "").target = self
        let login = menu.addItem(withTitle: "Abrir no login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = LoginItem.isEnabled ? .on : .off
        menu.addItem(.separator())
        menu.addItem(withTitle: "Sair", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func toggleLogin() {
        LoginItem.set(!LoginItem.isEnabled)
    }

    @objc private func showChooser() {
        if window == nil {
            let model = ChooserModel(drawer: drawer)
            let window = NSWindow(contentViewController: NSHostingController(rootView: ChooserView(model: model)))
            window.title = "Ícones na gaveta"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            // App sem Dock nem sempre ganha o foco: flutuando, a janela não nasce atrás das outras.
            window.level = .floating
            window.delegate = self
            window.center()
            self.window = window
        }
        NSApplication.shared.activate()
        window?.makeKeyAndOrderFront(nil)
        window?.orderFrontRegardless()
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
    }
}
