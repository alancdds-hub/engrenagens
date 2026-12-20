# Engrenagens

Simulador 3D de construção mecânica e elétrica (engrenagens, correntes, pesos, água e eletricidade) com unidades do Brasil. Serve para projetar e testar montagens, como um carrinho de brinquedo, antes de construir de verdade.

Motor: Godot 4.8-stable (versão padrão, não a .NET; ver `engrenagens/MAPA.md`), linguagem GDScript.
Para abrir: instale o Godot 4.8 (grátis, godotengine.org), abra `engrenagens/project.godot` e aperte F5.
Testes automáticos: ver `docs/regras/testes.md`.

Estado atual: em construção (etapa 1, peças e painel de propriedades). O estado de cada momento está em `PAINEL.md` e a ordem das partes em `FILA.md`.

Organização: as instruções e o desenho do jogo ficam em `docs/`, separados do código (`engrenagens/`), em arquivos pequenos, para cada conversa ler só o que precisa. O trabalho é feito por várias contas do Claude; a porta de entrada é `REGRAS.md`.
