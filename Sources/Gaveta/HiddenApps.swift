import AppKit

/// Nome e ícone dos apps para a lista e para a janela de escolha.
enum HiddenApps {
    private static let friendlyNames = [
        "com.apple.Passwords.MenuBarExtra": "Senhas",
        "com.apple.TextInputMenuAgent": "Menu de teclado",
        "com.apple.dt.mcp-server": "Xcode (martelo)"
    ]

    static func name(of app: NSRunningApplication) -> String {
        let id = app.bundleIdentifier ?? ""
        return friendlyNames[id] ?? app.localizedName ?? id
    }

    static func icon(of app: NSRunningApplication) -> NSImage? {
        let icon = app.icon?.copy() as? NSImage
        icon?.size = NSSize(width: 18, height: 18)
        return icon
    }

    /// Guardados que estão abertos. App do sistema com Dock (Finder, Ajustes) não tem ícone na barra.
    static func running(_ hidden: Set<String>) -> [NSRunningApplication] {
        NSWorkspace.shared.runningApplications
            .filter { app in
                guard let id = app.bundleIdentifier, hidden.contains(id) else { return false }
                return app.activationPolicy != .regular || app.bundleURL?.path.hasPrefix("/System/") != true
            }
            .sorted { name(of: $0).localizedStandardCompare(name(of: $1)) == .orderedAscending }
    }
}
