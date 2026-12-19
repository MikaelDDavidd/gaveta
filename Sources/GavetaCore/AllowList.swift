public enum AllowList {
    /// Itens do sistema que ficam sempre visíveis (o macOS ignora os ids que não conhece).
    public static let systemItems = Array(0..<64)

    /// Donos dos itens do próprio sistema, nunca escondidos.
    public static let systemOwners: Set<String> = ["com.apple.controlcenter", "com.apple.MenuBarAgent"]

    /// Apps que continuam na barra: os abertos menos os guardados, mais o app e os donos do sistema.
    public static func bundles(running: [String], hidden: Set<String>, own: String) -> [String] {
        Set(running).subtracting(hidden).union(systemOwners).union([own]).sorted()
    }
}
