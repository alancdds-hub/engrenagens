# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
Nenhuma. Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 0, parte 0.1 (detalhes em `docs/roadmap/etapa-00.md`): criar o projeto Godot 4 em `engrenagens/` (`project.godot`, cena principal montada por código, renderizador Compatibility, idioma pt_BR). No ambiente de trabalho: baixar o Godot (GitHub, godotengine/godot-builds), fixar a versão no `engrenagens/MAPA.md`, confirmar que roda com `--headless` e registrar os comandos reais em `docs/regras/testes.md`. Antes, ler `docs/regras/codigo.md` e `docs/regras/testes.md`. Armadilhas: sem arquivos externos (malhas e materiais por código); se o Godot não baixar, registrar aqui e seguir em modo cuidadoso.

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

## Como voltar atrás
Ver `docs/regras/recuperacao.md`.

## Estado do projeto
Projeto novo: só documentos (regras, GDD, roadmap). Nenhum código. Tecnologia: Godot 4 em 3D, GDScript. Para jogar, depois da etapa 0.1: instalar o Godot, abrir `engrenagens/project.godot`, F5.

### Feito
- Sistema de trabalho, GDD v2 e roadmap (23 etapas, cerca de 100 partes), divididos em arquivos pequenos em `docs/` (19/12/2026).

### Próxima etapa
Etapa 0: projeto Godot e testes (5 partes, em `docs/roadmap/etapa-00.md`): 0.1 projeto Godot e Godot no ambiente de trabalho; 0.2 executor de testes; 0.3 `unidades.gd`; 0.4 cena base com câmera orbital e grade; 0.5 laço de simulação em passo fixo com play e pausa.

Teste: a partir da 0.2, ver `docs/regras/testes.md`.

### Pendências e avisos
- Responder as perguntas em aberto do `GDD.md` (nome do jogo, sistema operacional, sandbox ou desafios).
- Rendimentos, orçamento de desempenho e passo de simulação do GDD são estimativas a medir nas etapas 0 e 3.
- Os comandos de teste do Godot em `docs/regras/testes.md` são plano: confirmar na 0.1.

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026), versão web 2D. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
- **Troca para Godot 3D e documentação dividida em `docs/`** (19/12/2026). Commit anterior (para voltar): `dfa2495d24fff3375e3de3dff9b5f08a223bad67`.
