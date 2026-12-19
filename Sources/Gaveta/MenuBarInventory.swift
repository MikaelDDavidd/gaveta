import ApplicationServices

/// Quem tem ícone na barra, pela API pública de Acessibilidade. Só lê isso, e só se a
/// permissão já foi dada: o app nunca pede.
enum MenuBarInventory {
    static var isAuthorized: Bool { AXIsProcessTrusted() }

    /// Um app por tarefa: quem demora a responder (Electron) não atrasa os outros.
    @concurrent nonisolated static func owners(of pids: [pid_t]) async -> Set<pid_t> {
        await withTaskGroup(of: pid_t?.self) { group in
            for pid in pids {
                group.addTask { hasStatusItem(pid: pid) ? pid : nil }
            }
            return await group.reduce(into: []) { found, pid in
                if let pid { found.insert(pid) }
            }
        }
    }

    /// Clica no ícone do app. Ele leva um instante para voltar à barra, por isso tenta algumas vezes.
    @concurrent nonisolated static func press(pid: pid_t) async -> Bool {
        guard AXIsProcessTrusted() else { return false }
        for _ in 0..<6 {
            try? await Task.sleep(for: .milliseconds(150))
            guard let item = statusItems(pid: pid).first else { continue }
            let result = AXUIElementPerformAction(item, "AXPress" as CFString)
            // O menu aberto segura a resposta: passar do tempo quer dizer que abriu.
            return result == .success || result == .cannotComplete
        }
        return false
    }

    nonisolated private static func statusItems(pid: pid_t) -> [AXUIElement] {
        let application = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(application, 1.5)
        var bar: CFTypeRef?
        guard AXUIElementCopyAttributeValue(application, "AXExtrasMenuBar" as CFString, &bar) == .success,
              let bar, CFGetTypeID(bar) == AXUIElementGetTypeID()
        else { return [] }
        var children: CFTypeRef?
        let element = unsafeDowncast(bar, to: AXUIElement.self)
        guard AXUIElementCopyAttributeValue(element, "AXChildren" as CFString, &children) == .success else { return [] }
        return children as? [AXUIElement] ?? []
    }

    nonisolated private static func hasStatusItem(pid: pid_t) -> Bool {
        !statusItems(pid: pid).isEmpty
    }
}
