import AppKit
import BarraKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem?
    private let drawer = Drawer()
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = BarPlacement.statusItem(length: NSStatusItem.squareLength, name: "Gaveta", fromRight: 300)
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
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
        let (symbol, label) = drawer.state == .unavailable
            ? ("exclamationmark.triangle", "O macOS recusou esconder os ícones")
            : ("chevron.down", "Ícones guardados")
        statusItem?.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        statusItem?.button?.toolTip = label
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        // Quem foi mostrado pela lista volta para a gaveta antes de ela abrir de novo.
        drawer.endPeek()
        menu.removeAllItems()
        menu.addItem(.sectionHeader(title: "Na gaveta"))
        let apps = HiddenApps.running(drawer.hidden)
        for app in apps {
            let item = menu.addItem(withTitle: HiddenApps.name(of: app), action: #selector(openHidden), keyEquivalent: "")
            item.target = self
            item.representedObject = app.bundleIdentifier
            item.image = HiddenApps.icon(of: app)
        }
        if apps.isEmpty { menu.addItem(withTitle: "Nada guardado", action: nil, keyEquivalent: "") }
        menu.addItem(.separator())
        addOptions(to: menu)
    }

    private func addOptions(to menu: NSMenu) {
        let all = menu.addItem(withTitle: "Mostrar todos na barra", action: #selector(toggleAll), keyEquivalent: "")
        all.target = self
        all.state = drawer.state == .open && !drawer.hidden.isEmpty ? .on : .off
        menu.addItem(withTitle: "Escolher ícones…", action: #selector(showChooser), keyEquivalent: "").target = self
        let login = menu.addItem(withTitle: "Abrir no login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = LoginItem.isEnabled ? .on : .off
        menu.addItem(.separator())
        menu.addItem(withTitle: "Sair", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    /// Traz o ícone para a barra e abre o menu dele.
    @objc private func openHidden(_ item: NSMenuItem) {
        guard let id = item.representedObject as? String,
              let app = NSRunningApplication.runningApplications(withBundleIdentifier: id).first
        else { return }
        drawer.peek(id) {
            Task {
                let pressed = await MenuBarInventory.press(pid: app.processIdentifier)
                // Sem ícone que se possa abrir por aqui: traz o app (o ícone fica à vista na barra).
                if !pressed, app.activationPolicy == .regular, let url = app.bundleURL {
                    _ = try? await NSWorkspace.shared.openApplication(at: url, configuration: .init())
                }
            }
        }
    }

    @objc private func toggleAll() {
        drawer.toggle()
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
