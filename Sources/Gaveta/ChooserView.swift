import SwiftUI

struct ChooserView: View {
    let model: ChooserModel

    var body: some View {
        VStack(spacing: 0) {
            content.frame(maxHeight: .infinity)
            Divider()
            HStack {
                Text("Marcados somem quando a gaveta fecha.").font(.callout).foregroundStyle(.secondary)
                Spacer()
                Button("Atualizar") { Task { await model.load() } }.buttonStyle(.glass)
            }
            .padding(12)
        }
        .frame(width: 380, height: 460)
        .task { await model.load() }
    }

    @ViewBuilder private var content: some View {
        switch model.state {
        case .loading:
            ProgressView("Procurando ícones")
        case .needsPermission:
            ContentUnavailableView {
                Label("Falta a Acessibilidade", systemImage: "hand.raised")
            } description: {
                Text("A Gaveta usa só para saber quais apps têm ícone na barra. Permita e clique em Atualizar.")
            } actions: {
                Button("Pedir permissão") { MenuBarInventory.requestAuthorization() }
            }
        case .ready(let apps) where apps.isEmpty:
            ContentUnavailableView("Nenhum app com ícone na barra", systemImage: "menubar.rectangle")
        case .ready(let apps):
            List(apps) { app in
                Toggle(isOn: Binding(get: { model.hidden.contains(app.id) }, set: { model.setHidden($0, app.id) })) {
                    HStack(spacing: 8) {
                        Image(nsImage: app.icon).resizable().frame(width: 20, height: 20)
                        Text(app.name)
                    }
                }
                .toggleStyle(.switch)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
