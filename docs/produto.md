# Produto

## O que é
Organizador de ícones da barra de menu: guarda os escolhidos numa lista que abre para baixo.

## Entra na v1
Um botão que abre a lista dos ícones guardados (clicar em um abre o menu dele); opção de mostrar todos na barra; janela para escolher quais, sem pedir permissão nenhuma e com efeito na hora; abrir no login.

## Fica de fora
Reordenar ícones, segunda barra horizontal, atualização automática, App Store.

## Regras de negócio
1. Se o macOS recusar o esconder, a Gaveta deixa todos os ícones visíveis e avisa no próprio ícone.
2. Fechar a Gaveta devolve todos os ícones.
3. O clique no relógio abre a Central de Notificações mesmo com a gaveta fechada, sem pedir permissão.

## Critérios de pronto
- Parada: até 30 MB de memória e 0,1% de CPU, sem nenhum timer.
- `scripts/check.sh` passa sem aviso.

## Para quem
Quem usa macOS 26 ou mais novo em Mac com Apple Silicon. Código aberto, licença MIT.
