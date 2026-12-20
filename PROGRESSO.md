# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
**Partes 1.2, 1.3 e 1.4 juntas** (o usuário autorizou: as três são Esforço Alto) · base `841916d0bfdf9148a29a77ae51fa71a9cc63b2a1` · arquivos que vai mexer: `scripts/nucleo/materiais.gd` (novo), `scripts/pecas/peca.gd`, `scripts/pecas/peca_cilindro.gd`, `scripts/pecas/selecao.gd` (novo), `scripts/pecas/manipulador.gd` (novo), `scripts/principal.gd`, `teste/checks/` (novos), `MAPA.md`, `PROGRESSO.md` · 19/12/2026.
Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 1, parte 1.2 (`docs/roadmap/etapa-01.md`; ler antes `docs/gdd/jogo.md`, seção Materiais, e `docs/gdd/unidades.md`): catálogo de materiais (densidade, atrito, cor e brilho; a lista inicial está no `jogo.md`, editável) e massa automática pelo volume ou manual. Dados e regras sem Node (`scripts/nucleo/` ou `scripts/sim/`); a peça guarda o material pelo nome. Armadilhas: `Peca` já tem `dados`, `validar` e `_aplicar` (filha chama `super` primeiro e valida antes de aplicar); campo novo no arquivo salvo precisa de validação e de teste de ida e volta (também por JSON); massa = densidade × volume (comentar a fórmula e testar com resposta de caderno: ex.: cilindro de aço de 15 cm de raio e 10 cm de comprimento); unidades só na borda, `Unidades`; novo `class_name` único (em uso: `Unidades`, `CameraOrbital`, `PisoGrade`, `RelogioSim`, `Peca`, `PecaCilindro`, `ListaPecas`); o check novo precisa liberar (`free`) os nós que cria, senão o `checar.sh` mostra vazamento. **Esforço: Alto.**

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Só existe a cena mínima da 0.1 (caixa laranja e um texto).

## A testar pelo usuário
Opcional: o usuário só testa quando for realmente necessário (🔒 em `REGRAS.md`). Marque [x] quando aprovar; o Claude anota aqui tudo o que for útil testar.
- [ ] (opcional, sem pressa) Parte 1.1: com o projeto aberto (F5), além do cubo laranja deve aparecer um cilindro azul de 30 cm de diâmetro apoiado no piso, à direita do cubo, com sombra; o texto do canto superior esquerdo mostra “Peças: 1”. O cilindro ainda não se seleciona nem se move (isso é a 1.3 e a 1.4). Testado por números e imagem de software.
- [ ] (opcional, sem pressa) Parte 0.5: com o projeto aberto (F5), o canto superior direito mostra “Tempo simulado: 0,000 s”, “Pausada (1×)”, os botões Simular, Passo e 0,1× a 2×. Espaço (ou o botão) liga: o tempo sobe e o texto vira “Simulando”; Espaço de novo pausa; Passo avança um pouquinho (1/60 s) e pausa; os botões de velocidade mudam o ritmo do relógio (0,1× é bem lento, 2× é o dobro); depois de clicar num botão o Espaço ainda funciona. Ainda não há peça se mexendo: o que se vê é só o relógio. Testado só por entrada simulada e imagem de software (relógio e contagem de sub-passos conferidos por números).
- [ ] (opcional, sem pressa) Parte 0.4: com o projeto aberto (F5), ver piso claro com grade de 1 m, cubo laranja de 1 m com sombra e o texto no canto; botão direito + arrastar gira; botão do meio + arrastar desloca; roda aproxima e afasta; F enquadra o cubo; teclas 1, 3 e 7 vão para frente, lado e topo (ortográficas); girar com o mouse volta à perspectiva. Testado só por simulação de entrada e imagem de software: falta sentir a velocidade do giro e do zoom com o mouse de verdade (se ficar ruim, mudar `SENS_ORBITA` e `PASSO_ZOOM` em `camera_orbital.gd`).
- [ ] (opcional, sem pressa) Parte 0.1: instalar o Godot 4.8 (versão padrão, não a .NET), baixar o repositório (Code > Download ZIP), importar `engrenagens/project.godot` e apertar F5. Deve aparecer uma caixa laranja sobre fundo cinza e o texto “Engrenagens: projeto aberto (parte 0.1)” no canto. Só foi testado por imagem de software.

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
- 19/12/2026: o usuário só testa se realmente precisar; se algo precisar, ele faz os ajustes finais. O Claude testa tudo o que puder e não pede teste por rotina.
- 19/12/2026: analisar cada parte do roadmap e marcar o esforço (Alto ou Máximo, o nível da conversa); o resumo final de cada conversa termina com a próxima parte e o esforço dela.
- 19/12/2026: se as próximas 3 partes forem todas de Esforço Alto, fazer as três juntas na mesma conversa (vale para 1.2, 1.3 e 1.4).

## Como voltar atrás
Ver `docs/regras/recuperacao.md`.
