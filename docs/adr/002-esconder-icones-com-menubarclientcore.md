# 002: Esconder ícones com o MenuBarClientCore

**Contexto:** no macOS 27 o separador de 10.000 pt parou de funcionar.
**Decisão:** usar a restrição de visibilidade do framework privado `MenuBarClientCore`, a mesma técnica do Hidden Bar 1.13 (MIT), reescrita do zero.
**Alternativas:** painel que só lista e clica (recusado pelo Mikael); copiar o Thaw (GPL).
**Consequência:** API não documentada. O macOS 27.4 beta já recusa o pedido sem uma permissão da Apple: atualizar o macOS pode quebrar a Gaveta. Quando quebrar, ela deixa tudo visível.
