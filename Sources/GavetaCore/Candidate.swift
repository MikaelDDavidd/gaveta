public enum Candidate {
    /// Se um app aberto sem ícone confirmado entra na lista. Nem todo app informa o ícone,
    /// então ficam de fora só os que com certeza não têm o que guardar.
    public static func isListed(_ id: String, isAccessory: Bool, path: String) -> Bool {
        if id.hasSuffix(".helper") || id.contains(".helper.") { return false }
        // Processo de fundo do sistema não tem ícone que se queira guardar. Ferramenta instalada,
        // como o serviço do Xcode (o martelo), tem.
        return !(isAccessory && path.hasPrefix("/System/"))
    }
}
