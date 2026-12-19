public enum Candidate {
    /// Se o app aberto entra na lista de escolha. Sem Acessibilidade não dá para saber quem tem
    /// ícone, então ficam de fora só os que com certeza não interessam.
    public static func isListed(_ id: String, isAccessory: Bool, own: String) -> Bool {
        if id == own || AllowList.systemOwners.contains(id) { return false }
        if id.hasSuffix(".helper") || id.contains(".helper.") { return false }
        // Os processos de fundo da própria Apple não têm ícone que se queira guardar.
        return !(isAccessory && id.hasPrefix("com.apple."))
    }
}
