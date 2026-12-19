# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
**Etapa 0, parte 0.1 (projeto Godot 4.8 em `engrenagens/`)** · base `549c56eda104861cff3a5f7c68d92a961ad3336d` · `engrenagens/project.godot`, `engrenagens/cenas/principal.tscn`, `engrenagens/scripts/principal.gd`, `engrenagens/MAPA.md`, `docs/regras/testes.md` (só se algo diferir do verificado), `PROGRESSO.md` · 19/12/2026.
Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 0, parte 0.1 (detalhes e modelos testados em `docs/roadmap/etapa-00.md`): criar o projeto Godot 4.8 em `engrenagens/` (`project.godot` e cena principal mínima, com renderizador Compatibility, Jolt e idioma pt_BR). O Godot 4.8-stable já foi verificado (baixa, roda sem janela, tira imagem): no ambiente de trabalho baixar de novo com os comandos de `docs/regras/testes.md`, rodar `--import` e confirmar que passa. Antes, ler `docs/regras/codigo.md` e `docs/regras/testes.md`. Armadilhas: sempre `timeout` e `--import` primeiro; sem arquivos externos (malhas e materiais por código); se o Godot não baixar, avisar o usuário (liberar a rede) e seguir em modo cuidadoso.

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Ainda não há código.

## A testar pelo usuário
Marque [x] quando aprovar; o Claude anota aqui tudo o que pedir para testar.
- (nada ainda)

## Pedidos do usuário
- 19/12/2026: o jogo é um simulador de física para projetar construções (ex.: carrinho de brinquedo): engrenagens, correntes, pesos, água, velocidade; depois eletricidade (gerador por peso, ímã, resistência).
- 19/12/2026: clicar em qualquer objeto e editar todas as configurações: peso em kg, velocidade em km/h, medidas em m e cm.
- 19/12/2026: usar as unidades do Brasil em tudo, inclusive temperatura em °C.
- 19/12/2026: começar pelo básico: um sistema consistente de engrenagens.
- 19/12/2026: por ora só GDD e roadmap, no maior número de partes possível; nada do simulador ainda.
- 19/12/2026: autorização permanente para gravar e juntar direto na main; responder em português, curto e direto.
- 19/12/2026: o jogo é em 3D e usa o Godot.
- 19/12/2026: as instruções ficam no Git, separadas do jogo e em arquivos pequenos, para cada conversa ler só o que precisa (economia de tokens).
- 19/12/2026: ajustar tudo, verificar se nada vai dar errado e testar a gravação.
- 19/12/2026: reunir tudo o que foi ajustado e achado de errado no sistema de contas num documento `variascontas` v2.

## Como voltar atrás
Ver `docs/regras/recuperacao.md`.

## Estado do projeto
Projeto novo: só documentos (regras, GDD, roadmap). Nenhum código. Tecnologia: Godot 4.8 em 3D, GDScript. Para jogar, depois da etapa 0.1: instalar o Godot 4.8 (versão padrão, não a .NET), abrir `engrenagens/project.godot`, F5.

### Feito
- Sistema de trabalho, GDD v2 e roadmap (23 etapas, cerca de 100 partes), divididos em arquivos pequenos em `docs/` (19/12/2026).
- Verificação geral (19/12/2026): Godot 4.8-stable testado no ambiente de trabalho (baixa, import, check-only, executor de testes, Jolt lido, imagem por Xvfb); gravação testada pelos dois caminhos; regras e roadmap ajustados (ver `docs/regras/mudancas.md`).
- `docs/variascontas-v2.md`: modelo portátil do sistema de várias contas, com armadilhas e correções (19/12/2026).

### Próxima etapa
Etapa 0: projeto Godot e testes (5 partes, em `docs/roadmap/etapa-00.md`): 0.1 projeto Godot e Godot no ambiente de trabalho; 0.2 executor de testes; 0.3 `unidades.gd`; 0.4 cena base com câmera orbital e grade; 0.5 laço de simulação em passo fixo com play e pausa.

Teste: a partir da 0.2, ver `docs/regras/testes.md`.

### Pendências e avisos
- Responder as perguntas em aberto do `GDD.md` (nome do jogo, sistema operacional, sandbox ou desafios).
- Rendimentos, orçamento de desempenho e passo de simulação do GDD são estimativas a medir nas etapas 0 e 3.
- Comandos de teste verificados só no ambiente desta conversa de 19/12/2026; outra conta com ambiente diferente repete a verificação na 0.1.
- Gravação testada em 19/12/2026 com `push_files` (`1395557`) e com `create_or_update_file` (`9170d6e`): os dois funcionaram nesta conta. Cada conta nova prova a sua na trava da primeira parte.
- Decisão do usuário: se o conector do GitHub estiver desligado numa conta, a conversa não consegue ler o `REGRAS.md`. Sugestão: acrescentar nas instruções do Projeto a linha “Se não conseguir ler o REGRAS.md, avise na primeira linha e não comece”. (Já incluída no bloco de `docs/variascontas-v2.md`.)
- `docs/variascontas-v2.md` foi montado a partir do sistema atual do repositório (`REGRAS.md`, `docs/regras/`, `mudancas.md`): o `variascontas.md` original não estava acessível na conversa de 19/12/2026 (20h). Se o usuário quiser juntar algo que só está no original, enviar o arquivo.

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026), versão web 2D. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
- **Troca para Godot 3D e documentação dividida em `docs/`** (19/12/2026). Commit anterior (para voltar): `dfa2495d24fff3375e3de3dff9b5f08a223bad67`.
- **Verificação geral e ajustes** (19/12/2026). Commit anterior (para voltar): `2106415f6fabf7a62fdd0042ec14e24d04d0ae40`.
- **Documento variascontas v2** (19/12/2026). Commit anterior (para voltar): `2ee53ce08f1713acd2a80f1a4b4a5ae1fb8ebac9`.
