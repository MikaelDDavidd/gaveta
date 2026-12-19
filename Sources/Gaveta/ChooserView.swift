import SwiftUI

struct ChooserView: View {
    let model: ChooserModel

    var body: some View {
        VStack(spacing: 0) {
            content.frame(maxHeight: .infinity)
            Divider()
            HStack {
                Text("Ligue para esconder. A seta perto do relógio mostra de novo.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Atualizar") { Task { await model.load() } }.buttonStyle(.glass)
            }
            .padding(12)
        }
        .frame(width: 380, height: 500)
        .task { await model.load() }
    }

    @ViewBuilder private var content: some View {
        if model.isLoading {
            ProgressView("Procurando ícones")
        } else if model.apps.isEmpty {
            ContentUnavailableView("Nenhum app com ícone na barra", systemImage: "menubar.rectangle")
        } else {
            List {
                section(model.isExact ? "Com ícone na barra" : "Apps de barra", model.apps.filter(\.isFirst))
                // Alguns apps não informam que têm ícone (o Claude é um): ficam aqui.
                section("Outros apps abertos", model.apps.filter { !$0.isFirst })
            }
        }
    }

    private func section(_ title: String, _ apps: [MenuBarApp]) -> some View {
        Section(title) {
            ForEach(apps) { app in
                Toggle(isOn: Binding(get: { model.hidden.contains(app.id) }, set: { model.setHidden($0, app.id) })) {
                    HStack(spacing: 8) {
                        Image(nsImage: app.icon).resizable().frame(width: 20, height: 20)
                        Text(app.name)
                        Spacer()
                    }
                }
                .toggleStyle(.switch)
            }
        }
    }
}
