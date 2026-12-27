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

    private(set) var state: State = .open {
        didSet {
            clock.watch(state == .closed)
            onChange?()
        }
    }
    var onChange: (() -> Void)?
    private var assertion: Any?
    private var allowed: [String] = []
    private var generation = 0
    /// App mostrado por um momento, escolhido na lista.
    private var peeking: String?
    private let clock = ClockWatcher()
    /// Restrição solta enquanto o ponteiro está no relógio ou a Central de Notificações está aberta.
    private var lifted = false
    private var clockClicked = false
    private var restoring: Task<Void, Never>?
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
        clock.onEnter = { [weak self] in self?.lift() }
        clock.onLeave = { [weak self] clicked in self?.restore(afterClick: clicked) }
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

    /// Mostra um guardado na barra, até a lista ser aberta de novo.
    func peek(_ id: String, then: @escaping () -> Void) {
        peeking = id
        if state == .closed {
            activate(currentBundles(), then: then)
        } else {
            then()
        }
    }

    func endPeek() {
        guard peeking != nil else { return }
        peeking = nil
        refresh()
    }

    /// Abre sem esquecer a escolha de deixar fechada.
    func open() {
        generation += 1
        forgetClock()
        release()
        state = .open
    }

    /// Com a restrição ligada o macOS ignora o clique no relógio: ela sai enquanto o ponteiro está lá.
    private func lift() {
        guard state == .closed else { return }
        restoring?.cancel()
        lifted = true
        generation += 1
        release()
    }

    /// Religar fecha a Central de Notificações: depois de um clique no relógio, espera ela fechar.
    private func restore(afterClick: Bool) {
        guard state == .closed, lifted else { return }
        clockClicked = clockClicked || afterClick
        let waits = clockClicked
        restoring = Task { [weak self] in
            if waits {
                repeat {
                    try? await Task.sleep(for: .seconds(0.5))
                } while !Task.isCancelled && NotificationPanel.isOpen
            }
            guard !Task.isCancelled, let self else { return }
            activate(currentBundles())
        }
    }

    private func forgetClock() {
        restoring?.cancel()
        (lifted, clockClicked) = (false, false)
    }

    private func refresh() {
        guard state == .closed, !lifted else { return }
        let bundles = currentBundles()
        if bundles != allowed { activate(bundles) }
    }

    private func currentBundles() -> [String] {
        let running = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy != .prohibited }
            .compactMap(\.bundleIdentifier)
        let guarded = hidden.subtracting([peeking].compactMap(\.self))
        return AllowList.bundles(running: running, hidden: guarded, own: Bundle.main.bundleIdentifier ?? "")
    }

    private func activate(_ bundles: [String], then: (() -> Void)? = nil) {
        forgetClock()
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
            then?()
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
