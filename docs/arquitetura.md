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

Relógio: com a restrição ligada o macOS ignora o clique nele. `ClockWatcher` (monitor global de mouse, sem permissão) solta a restrição quando o ponteiro chega no canto do relógio e religa quando sai. Depois de um clique ali, espera a Central de Notificações fechar, porque religar a fecha (confere a cada 0,5 s, só enquanto ela está aberta).

Limites: com a gaveta fechada o macOS também esconde itens dele (Foco, Tocando agora); app que roda fora de `/Applications` é escondido mesmo sem estar marcado.
