import AppKit
import GavetaCore
import Observation

struct MenuBarApp: Identifiable {
    let id: String
    let name: String
    let icon: NSImage
    /// Vai para o topo: tem ícone confirmado ou, sem a Acessibilidade, é um app sem Dock.
    let isFirst: Bool
}

@Observable
final class ChooserModel {
    private static let friendlyNames = [
        "com.apple.Passwords.MenuBarExtra": "Senhas",
        "com.apple.TextInputMenuAgent": "Menu de teclado",
        "com.apple.dt.mcp-server": "Xcode (martelo)"
    ]

    private(set) var apps: [MenuBarApp] = []
    private(set) var hidden: Set<String>
    private(set) var isLoading = true
    /// Com a Acessibilidade a lista é exata; sem ela, são os apps abertos.
    private(set) var isExact = false
    private let drawer: Drawer

    init(drawer: Drawer) {
        self.drawer = drawer
        hidden = drawer.hidden
    }

    /// Vale na hora: a pessoa vê o ícone sumir ao ligar a chave.
    func setHidden(_ isHidden: Bool, _ id: String) {
        if isHidden {
            hidden.insert(id)
        } else {
            hidden.remove(id)
        }
        drawer.apply(hidden: hidden)
    }

    func load() async {
        // O macOS não informa item escondido: a lista exata precisa da barra aberta.
        isExact = MenuBarInventory.isAuthorized
        if isExact { drawer.open() }
        let own = Bundle.main.bundleIdentifier ?? ""
        let running = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy != .prohibited }
        let owners = isExact ? await MenuBarInventory.owners(of: running.map(\.processIdentifier)) : []
        var found: [String: MenuBarApp] = [:]
        for app in running {
            let isAccessory = app.activationPolicy == .accessory
            let hasIcon = owners.contains(app.processIdentifier)
            guard let id = app.bundleIdentifier, id != own, !AllowList.systemOwners.contains(id),
                  hasIcon || Candidate.isListed(id, isAccessory: isAccessory, path: app.bundleURL?.path ?? "")
            else { continue }
            let name = Self.friendlyNames[id] ?? app.localizedName ?? id
            found[id] = MenuBarApp(id: id, name: name, icon: app.icon ?? NSImage(), isFirst: isExact ? hasIcon : isAccessory)
        }
        // Guardados que não estão abertos continuam na lista para poder desmarcar.
        for id in hidden where found[id] == nil {
            found[id] = MenuBarApp(id: id, name: id, icon: NSImage(), isFirst: true)
        }
        apps = found.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        isLoading = false
        if !hidden.isEmpty { drawer.apply(hidden: hidden) }
    }
}
