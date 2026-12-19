import AppKit
import GavetaCore
import MenuBarBridge
import os

/// A gaveta: fechada, o macOS mostra só os apps permitidos. Sem timer: reage a apps que abrem e fecham.
final class Drawer {
    enum State {
        case open
        case closed
        case unavailable
    }

    private(set) var state: State = .open { didSet { onChange?() } }
    var onChange: (() -> Void)?
    private var assertion: Any?
    private var allowed: [String] = []
    private var generation = 0
    private var observation: NSKeyValueObservation?
    private let defaults = UserDefaults.standard
    private let logger = Logger(subsystem: "dev.mikaeldavid.gaveta", category: "gaveta")

    var hidden: Set<String> { Set(defaults.stringArray(forKey: "hidden") ?? []) }

    /// Guarda a escolha e já mostra o resultado na barra.
    func apply(hidden: Set<String>) {
        defaults.set(hidden.sorted(), forKey: "hidden")
        guard state != .unavailable else { return }
        if hidden.isEmpty {
            defaults.set(false, forKey: "closed")
            open()
        } else {
            close()
        }
    }

    var wantsClosed: Bool { defaults.bool(forKey: "closed") }

    func start() {
        guard GVTVisibilityIsAvailable() else {
            state = .unavailable
            return
        }
        observation = NSWorkspace.shared.observe(\.runningApplications) { [weak self] _, _ in
            Task { @MainActor in self?.refresh() }
        }
        if wantsClosed { close() }
    }

    func toggle() {
        if state == .closed {
            defaults.set(false, forKey: "closed")
            open()
        } else {
            close()
        }
    }

    func close() {
        guard !hidden.isEmpty else { return }
        defaults.set(true, forKey: "closed")
        activate(currentBundles())
    }

    /// Abre sem esquecer a escolha de deixar fechada.
    func open() {
        generation += 1
        release()
        state = .open
    }

    private func refresh() {
        guard state == .closed else { return }
        let bundles = currentBundles()
        if bundles != allowed { activate(bundles) }
    }

    private func currentBundles() -> [String] {
        let running = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy != .prohibited }
            .compactMap(\.bundleIdentifier)
        return AllowList.bundles(running: running, hidden: hidden, own: Bundle.main.bundleIdentifier ?? "")
    }

    private func activate(_ bundles: [String]) {
        generation += 1
        let current = generation
        let systemItems = AllowList.systemItems.map { NSNumber(value: $0) }
        GVTVisibilityActivate(systemItems, bundles) { [weak self] assertion, error in
            guard let self, current == generation else {
                if let assertion { GVTVisibilityInvalidate(assertion) }
                return
            }
            guard let assertion else {
                fail(error)
                return
            }
            let previous = self.assertion
            (self.assertion, allowed) = (assertion, bundles)
            if let previous { GVTVisibilityInvalidate(previous) }
            state = .closed
        }
    }

    /// Qualquer recusa deixa tudo visível.
    private func fail(_ error: Error?) {
        logger.error("macOS recusou esconder: \(error?.localizedDescription ?? "sem motivo", privacy: .public)")
        release()
        state = .unavailable
    }

    private func release() {
        if let assertion { GVTVisibilityInvalidate(assertion) }
        assertion = nil
        allowed = []
    }
}
