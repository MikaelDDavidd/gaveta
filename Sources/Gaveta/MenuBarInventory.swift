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

    nonisolated private static func hasStatusItem(pid: pid_t) -> Bool {
        let application = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(application, 1.5)
        var bar: CFTypeRef?
        guard AXUIElementCopyAttributeValue(application, "AXExtrasMenuBar" as CFString, &bar) == .success,
              let bar, CFGetTypeID(bar) == AXUIElementGetTypeID()
        else { return false }
        var count = 0
        let element = unsafeDowncast(bar, to: AXUIElement.self)
        return AXUIElementGetAttributeValueCount(element, "AXChildren" as CFString, &count) == .success && count > 0
    }
}
