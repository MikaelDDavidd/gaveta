import AppKit
import GavetaCore
import Observation

struct MenuBarApp: Identifiable {
    let id: String
    let name: String
    let icon: NSImage
}

@Observable
final class ChooserModel {
    enum State {
        case needsPermission
        case loading
        case ready([MenuBarApp])
    }

    private(set) var state: State = .loading
    private(set) var hidden: Set<String>
    private let drawer: Drawer

    init(drawer: Drawer) {
        self.drawer = drawer
        hidden = drawer.hidden
    }

    func setHidden(_ isHidden: Bool, _ id: String) {
        if isHidden {
            hidden.insert(id)
        } else {
            hidden.remove(id)
        }
        drawer.hidden = hidden
    }

    func load() async {
        guard MenuBarInventory.isAuthorized else {
            state = .needsPermission
            return
        }
        state = .loading
        let own = Bundle.main.bundleIdentifier
        let running = NSWorkspace.shared.runningApplications.filter {
            guard let id = $0.bundleIdentifier else { return false }
            return id != own && !AllowList.systemOwners.contains(id)
        }
        let owners = await MenuBarInventory.owners(of: running.map(\.processIdentifier))
        let found = running.filter { owners.contains($0.processIdentifier) || hidden.contains($0.bundleIdentifier ?? "") }
        var apps: [String: MenuBarApp] = [:]
        for app in found {
            guard let id = app.bundleIdentifier else { continue }
            apps[id] = MenuBarApp(id: id, name: app.localizedName ?? id, icon: app.icon ?? NSImage())
        }
        // Guardados que não estão abertos continuam na lista para poder desmarcar.
        for id in hidden where apps[id] == nil {
            apps[id] = MenuBarApp(id: id, name: id, icon: NSImage())
        }
        state = .ready(apps.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending })
    }
}
