# Gaveta

<img src="docs/img/gaveta-icone.png" width="96" alt="Ícone do Gaveta">

App nativo que guarda os ícones da barra de menu numa seta perto do relógio, para o notch não esconder os que importam. Para o macOS 26 ou mais novo, em Mac com Apple Silicon. Escrito em Swift, sem dependências de terceiros.

**Site:** [gaveta.mikaeldavid.dev](https://gaveta.mikaeldavid.dev) · **Baixar:** [Gaveta.dmg](https://github.com/MikaelDDavidd/gaveta/releases/latest/download/Gaveta.dmg)

## Instalar

1. Baixe o [Gaveta.dmg](https://github.com/MikaelDDavidd/gaveta/releases/latest/download/Gaveta.dmg).
2. Abra o arquivo e arraste o app para **Aplicativos**.
3. Abra de lá. O ícone aparece na barra de menu; ele não fica no Dock.

O instalador é assinado e notarizado pela Apple (CURRALTECH LTDA). A interface está em português. Para desinstalar, escolha **Sair** no app e arraste-o para o Lixo.

## O que faz

![Site da Gaveta com a barra de menu e o notch](docs/img/gaveta.jpg)

- Uma janela lista os apps abertos; ligar a chave esconde o ícone na hora.
- A seta perto do relógio mostra o que está guardado. Com a permissão de Acessibilidade (opcional), clicar num nome já abre o menu do app.
- Fechar a Gaveta devolve todos os ícones.

**Limites.** A Gaveta usa um recurso privado do macOS. Com ela fechada, Foco e Tocando Agora ficam ocultos. Enquanto o ponteiro está no relógio, os ícones guardados aparecem por um instante, para o clique abrir a Central de Notificações. O beta do macOS 27.4 já recusa o recurso: nesse caso ela deixa tudo visível e avisa no ícone. Testada no macOS 27.2.1.

## Compilar

Precisa do Xcode 26 ou mais novo.

```sh
scripts/build.sh      # monta o app em dist/
scripts/instalar.sh   # compila e instala em /Applications
scripts/check.sh      # SwiftLint, build e testes (precisa do swiftlint)
```

Sem certificado de desenvolvedor no chaveiro, o app sai com assinatura local, que o macOS trata como outro app a cada versão.

| Pasta | Conteúdo |
|---|---|
| `Sources/` | o app e o `Core` testado |
| `icons/` | `gerar.py` escreve o ícone no formato do Icon Composer |
| `site/` | o site, estático |
| `docs/` | produto, arquitetura, decisões, engenharia e segurança |

## Privacidade

Não acessa a rede e não coleta dados. A permissão de Acessibilidade é opcional.

## Licença

[MIT](LICENSE). A técnica de esconder ícones vem do [Hidden Bar](https://github.com/consolelabs/hidden); ver [NOTICE.md](NOTICE.md).
