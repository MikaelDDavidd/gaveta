# Arquitetura

Swift 6, AppKit para barra e janelas, SwiftUI para o conteúdo, pacote SwiftPM sem dependências. macOS 26+. Sem daemon, sem helper.

| Alvo | Faz | Depende de |
|---|---|---|
| `GavetaCore` | lista de apps permitidos | nada |
| `MenuBarBridge` | única fronteira com o framework privado (Objective-C) | nada |
| `Gaveta` | botão, janela de escolha, leitura opcional por Acessibilidade, abrir no login | `GavetaCore`, `MenuBarBridge` |

Clique ativa uma lista de permitidos (apps abertos menos os guardados). App que abre ou fecha refaz a lista. Sem timer.

Com a Acessibilidade dada, quem tem ícone vem no topo; os outros apps abertos ficam abaixo, porque alguns não informam o ícone. Sem ela, os apps de barra vêm primeiro. O app nunca pede a permissão.

O ícone pede um lugar perto do relógio na primeira vez (`BarPlacement`): item novo nasce à esquerda de todos, que no notch é fora de vista.

Limites: com a gaveta fechada o macOS também esconde itens dele (Foco, Tocando agora) e ignora clique no relógio; app que roda fora de `/Applications` é escondido mesmo sem estar marcado.
