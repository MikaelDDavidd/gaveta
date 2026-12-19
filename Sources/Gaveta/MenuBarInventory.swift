import ApplicationServices

/// Quem tem ícone na barra, pela API pública de Acessibilidade. Só lê isso.
enum MenuBarInventory {
    static var isAuthorized: Bool { AXIsProcessTrusted() }

    static func requestAuthorization() {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    @concurrent nonisolated static func owners(of pids: [pid_t]) async -> Set<pid_t> {
        Set(pids.filter(hasStatusItem))
    }

    nonisolated private static func hasStatusItem(pid: pid_t) -> Bool {
        let application = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(application, 0.2)
        var bar: CFTypeRef?
        guard AXUIElementCopyAttributeValue(application, "AXExtrasMenuBar" as CFString, &bar) == .success,
              let bar, CFGetTypeID(bar) == AXUIElementGetTypeID()
        else { return false }
        var count = 0
        let element = unsafeDowncast(bar, to: AXUIElement.self)
        return AXUIElementGetAttributeValueCount(element, "AXChildren" as CFString, &count) == .success && count > 0
    }
}
