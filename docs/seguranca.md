# Segurança

Tipo: desktop nativo Mac. Sem rede.

## Ameaças
1. Framework privado mudar e deixar ícones presos ou derrubar o app.
2. Outro código rodar dentro do app (biblioteca injetada).
3. Rebuild com assinatura diferente fazer o macOS tratar o app como outro (login e preferências).

## Regras
- Chamada privada só em `MenuBarBridge`, com `@try` e verificação de seletores; erro libera a restrição.
- Sem acesso à rede, sem shell, sem `sudo`, sem permissão obrigatória. Se a Acessibilidade já foi dada, serve só para ler quem tem ícone (`AXExtrasMenuBar`); nunca janelas, textos ou teclado.
- Hardened runtime ligado, sem `disable-library-validation` e sem `get-task-allow`.
- O monitor global de mouse só existe com a gaveta fechada e só compara a posição com o canto do relógio; nada é guardado nem registrado. Nunca teclado.
- Nada de dado pessoal em log. Preferências: só bundle ids escolhidos.

## Antes de instalar versão nova
`scripts/check.sh` verde e conferir que fechar a Gaveta devolve os ícones.

## Fontes da pesquisa (2026-12-19)
- Hidden Bar, limites no macOS 27: https://github.com/consolelabs/hidden/blob/develop/docs/macos27-known-limits.md
- Hidden Bar, arquitetura: https://github.com/consolelabs/hidden/blob/develop/docs/ARCHITECTURE.md
