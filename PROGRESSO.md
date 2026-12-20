# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
**Parte 1.1 (peça base, Esforço: Alto)** · base `c923c43` · `engrenagens/scripts/pecas/` (arquivos novos), `engrenagens/scripts/principal.gd`, `engrenagens/teste/checks/check_pecas.gd` (novo), `engrenagens/MAPA.md`, `PROGRESSO.md`, `ROADMAP.md` (só marca se a etapa acabar) · 19/12/2026.
Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 1, parte 1.1 (`docs/roadmap/etapa-01.md`; ler antes `docs/gdd/jogo.md` e `docs/gdd/unidades.md`): peça base (`Node3D`: id, tipo, nome, transformação, dados salváveis), lista de peças na cena e uma peça de teste (cilindro), em `scripts/pecas/`. Armadilhas: `class_name` único (em uso: `Unidades`, `CameraOrbital`, `PisoGrade`, `RelogioSim`); dados e regras em `scripts/sim/` sem Node; peça por nome de tipo, nunca por índice; a física das etapas seguintes entra no sinal `subpasso` de `principal.relogio` e deve passar seus números por `relogio.verificar(...)` (NaN pausa e avisa na tela); unidades só na borda, `Unidades`. **Esforço: Alto.**

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Só existe a cena mínima da 0.1 (caixa laranja e um texto).

## A testar pelo usuário
Opcional: o usuário só testa quando for realmente necessário (🔒 em `REGRAS.md`). Marque [x] quando aprovar; o Claude anota aqui tudo o que for útil testar.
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

## Como voltar atrás
Ver `docs/regras/recuperacao.md`.

## Estado do projeto
Código: a cena base da 0.4 (câmera orbital com vistas ortográficas, piso com grade de 1 m, luz com sombras, cubo de 1 m e textos, tudo montado por código), o relógio de simulação da 0.5 (passo fixo de 1/240 s, simular, pausar, passo a passo, velocidades, aviso de NaN), o executor de testes (0.2) e as conversões de unidades (0.3, usadas nos textos). Tecnologia: Godot 4.8 em 3D, GDScript. Para jogar: instalar o Godot 4.8 (versão padrão, não a .NET), abrir `engrenagens/project.godot`, F5.

### Feito
- Sistema de trabalho, GDD v2 e roadmap (23 etapas, 113 partes contadas em 19/12/2026), divididos em arquivos pequenos em `docs/` (19/12/2026).
- Esforço por parte (19/12/2026, a pedido do usuário): cada parte do roadmap tem Esforço: Alto ou Máximo (legenda no `ROADMAP.md`; 21 de 108 partes restantes são Máximo; fases B a E provisórias); `REGRAS.md` seção 4: o resumo final tem 6 linhas e termina com a próxima parte e o esforço (`docs/regras/mudancas.md`). O `ROADMAP.md` passou a marcar a etapa 0 como feita.
- Verificação geral (19/12/2026): Godot 4.8-stable testado no ambiente de trabalho (baixa, import, check-only, executor de testes, Jolt lido, imagem por Xvfb); gravação testada pelos dois caminhos; regras e roadmap ajustados (ver `docs/regras/mudancas.md`).
- `docs/variascontas-v2.md`: modelo portátil do sistema de várias contas, com armadilhas e correções (19/12/2026).
- Parte 0.1 (19/12/2026): projeto Godot 4.8 em `engrenagens/` (Compatibility, Jolt, pt_BR) com cena principal mínima. Testado: `--import`, `--check-only`, execução sem janela, configuração lida (Jolt, Compatibility, pt_BR) e imagem por software.
- Regra 🔒 “Testes do usuário” no `REGRAS.md` (19/12/2026), a pedido do usuário.
- Parte 0.2 (19/12/2026): executor de testes em `engrenagens/teste/` (`rodar.gd`, `checks/check_exemplo.gd`, `foto.gd`, `checar.sh`) (código no commit `b8d5df3`; conferido relendo a `main`: arquivos iguais e `checar.sh` ok). Testado: tudo ok; check que falha e script com erro de sintaxe são detectados (saída 1); foto da cena principal por Xvfb conferida com `view`.
- Parte 0.3 (19/12/2026): `engrenagens/scripts/nucleo/unidades.gd` (`class_name Unidades`: conversões para e do SI, formato pt-BR 1.234,5, leitura de “1,5 kg”) e `teste/checks/check_unidades.gd` (cerca de 200 conferências com respostas de caderno). Testado: `bash engrenagens/teste/checar.sh` tudo ok (2 checks, sem avisos); 3 erros plantados de propósito (fator do cv, regra do ponto de milhar, sinal de -0) foram detectados e desfeitos.
- Parte 0.4 (19/12/2026, código no commit `cd8e503`): `engrenagens/scripts/nucleo/camera_orbital.gd` (`class_name CameraOrbital`: girar, deslocar, zoom, enquadrar, vistas frente, lado e topo), `scripts/nucleo/piso_grade.gd` (`class_name PisoGrade`: piso com grade de 1 m por sombreador), `scripts/principal.gd` trocado (cena base, luz com sombras, cubo de 1 m, textos) e `teste/checks/check_camera.gd` (matemática e câmera inteira). Testado: `bash engrenagens/teste/checar.sh` tudo ok (3 checks, sem avisos), também num clone novo da `main` (arquivos iguais aos locais); 5 erros plantados de propósito (passo do zoom, sinal do deslocar, limite de elevação, sentido do giro, ângulo do topo) foram detectados e desfeitos; roda, botão direito, botão do meio e teclas 7, 1, 3 e F simulados pelo caminho normal de entrada (`Input.parse_input_event`) com o resultado esperado; 6 imagens por Xvfb conferidas com `view` (padrão, topo, lado, de perto, de longe, rente ao chão); a primeira trazia luz estourada e foi corrigida. Trava assumida de uma conversa que parou (`docs/regras/recuperacao.md`: sem código gravado, recomeço do zero).
- Parte 0.5 (19/12/2026, código e este arquivo no mesmo commit; trava `d84634a`): `engrenagens/scripts/sim/relogio_sim.gd` (`class_name RelogioSim`, sem Node: passo fixo de 1/240 s, `avancar(delta)`, sinal `subpasso`, simular, pausar, passo a passo de 1/60 s, velocidades 0,1× a 2×, teto de 32 sub-passos por chamada, `verificar` e `verificar_vetor` que pausam e avisam em NaN ou infinito), `teste/checks/check_relogio.gd` e `scripts/principal.gd` com o painel (tempo simulado, Simular/Pausar, Passo, velocidades, aviso em vermelho; Espaço = simular/pausar; simulação em `_physics_process`, textos em `_process`). Testado: `bash engrenagens/teste/checar.sh` tudo ok (4 checks, sem avisos); 10 erros plantados de propósito (tolerância, passo, parada no erro, teto, aviso, velocidade, pausa, NaN, passo a passo, tempo) foram detectados e desfeitos (a tolerância só foi pega depois de acrescentar os casos de 144 Hz e 50 Hz); integração com janela virtual pelo caminho normal de entrada: abre pausado com 0 sub-passos, Espaço liga e desliga, 1× = 4 sub-passos por quadro de física (240 em 60 quadros), 2× = 8 por quadro, 0,1× = 40 em 100 quadros, cliques de mouse nos botões Passo (+4), 2×, Simular/Pausar e 0,1× funcionam, Espaço continua valendo depois de clicar num botão, teclas 1, 7 e Espaço não brigam, NaN pausa e mostra o aviso e Espaço limpa o aviso e retoma; 4 imagens por Xvfb conferidas com `view` (pausado, simulando, aviso, lento). Etapa 0 concluída.

### Próxima etapa
Etapa 1: peças e painel de propriedades (`docs/roadmap/etapa-01.md`, 8 partes). A etapa 0 está concluída (0.1 a 0.5): parar e resumir antes de começar a 1.1, se esta conversa for a que terminou a 0.5.

Teste: `bash engrenagens/teste/checar.sh` (detalhes em `docs/regras/testes.md`).

### Pendências e avisos
- Responder as perguntas em aberto do `GDD.md` (nome do jogo, sistema operacional, sandbox ou desafios).
- Rendimentos, orçamento de desempenho e passo de simulação do GDD são estimativas a medir nas etapas 0 e 3.
- Comandos de teste repetidos em outra conta na 0.1 (19/12/2026): download, `--import`, `--check-only`, execução sem janela e imagem funcionaram como no `testes.md`, que não precisou mudar. Repetidos de novo na 0.3 (`checar.sh` inteiro): sem diferença.
- Gravação testada em 19/12/2026 com `push_files` (`1395557`, `7b9847f`) e com `create_or_update_file` (`9170d6e`, e `b1a9986`, a trava da 0.3): os dois funcionaram. Cada conta nova prova a sua na trava da primeira parte.
- Decisão do usuário: se o conector do GitHub estiver desligado numa conta, a conversa não consegue ler o `REGRAS.md`. Sugestão: acrescentar nas instruções do Projeto a linha “Se não conseguir ler o REGRAS.md, avise na primeira linha e não comece”. (Já incluída no bloco de `docs/variascontas-v2.md`.)
- `docs/variascontas-v2.md` foi montado a partir do sistema atual do repositório (`REGRAS.md`, `docs/regras/`, `mudancas.md`): o `variascontas.md` original não estava acessível na conversa de 19/12/2026 (20h). Se o usuário quiser juntar algo que só está no original, enviar o arquivo.
- Leitura pelo nome da branch pode vir velha: em 19/12/2026 o `PROGRESSO.md` lido com `ref` main veio sem a trava que já estava na `main`; lido pelo hash (`sha`), veio certo. Correção proposta, ainda não aplicada: em `REGRAS.md`, seção 1, pegar o hash da `main` primeiro e ler os três arquivos com esse hash.
- A trava da variascontas v2 parecia de conversa parada, mas a outra conversa ainda estava gravando (commits de 20h13). Antes de assumir uma trava, conferir se a `main` ainda anda.
- `checar.sh` chega ao GitHub sem o bit de execução (gravação por API): rodar sempre com `bash engrenagens/teste/checar.sh`. A trava da 0.2 foi assumida em 19/12/2026 (22h31): a `main` só tinha o commit da trava, sem código, havia 10 min.
- Escolhas pequenas da 0.3 (mudar só se o usuário quiser): o GDD lista “Elétrica” numa linha só, o código separa em tensão, corrente, resistência e carga; padrão de corrente é A (não mA) e de carga é mAh; `Pa` e apelidos digitados (“ohm”, “N.m”, “m3”, “reais”) são aceitos só na leitura. Na leitura, `1.234` vale 1234 (ponto de milhar) e `1.5` vale 1,5.
- Escolhas e limites da 0.4 (mudar só se o usuário quiser): girar com o mouse sai da vista ortográfica e volta à perspectiva livre; F enquadra o cubo de teste (depois será a peça selecionada); zoom de 5 cm a 200 m, inclinação limitada a ±89°; sombras só até 40 m da câmera; teclas 1, 3, 7 valem também no teclado numérico. Ainda não existem: grade de 10 cm e 1 cm que muda com o zoom (`docs/gdd/arte.md`; hoje só a de 1 m, então bem de perto não há grade) e uma linha do piso nas vistas de frente e de lado (o piso é visto de lado e some).
- Gravação desta conta provada na trava assumida da 0.4 (`create_or_update_file`, `9ad3414`) e no código (`push_files`, `cd8e503`). Leitura pelo hash (`sha`) funcionou como a pendência acima sugere; clonar o repositório por `git clone` também funciona no ambiente de trabalho (rede liberada para github.com), útil para testar e comparar com o que foi gravado.
- Escolhas e limites da 0.5 (mudar só se o usuário quiser): a simulação abre pausada (modo Montar); um “passo” do passo a passo é 1/60 s (4 sub-passos, um quadro de física); teto de 32 sub-passos por chamada (se um quadro demorar muito, o excesso é descartado e contado em `descartados`: a simulação fica mais lenta que o relógio real em vez de travar); a 0,1× e 0,25× a simulação anda em degraus (sem interpolação do desenho: tratar quando houver peças em movimento); o relógio só enxerga NaN do que a física passar por `verificar` e `verificar_vetor` (a física das próximas etapas precisa chamá-los dentro do sinal `subpasso`); não existe “zerar o relógio” ainda (entra com o reiniciar da montagem); os botões não têm foco, para o Espaço seguir valendo depois de um clique.
- Ferramentas do GitHub: numa conversa o `push_files` expirou na janela de aprovação (nada gravado) e, em outra, as ferramentas só apareceram depois de `tool_search` com “github push_files” (o conector instalado não basta; é preciso carregar). Marcar “sempre permitir” nas ferramentas do GitHub evita a expiração. Leitura sem conector funciona pelo `git clone` e `curl` em `raw.githubusercontent.com` (repositório público), mas gravar exige o conector. Gravação desta conta provada na trava da 0.5 (`push_files`, `d84634a`).

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026), versão web 2D. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
- **Troca para Godot 3D e documentação dividida em `docs/`** (19/12/2026). Commit anterior (para voltar): `dfa2495d24fff3375e3de3dff9b5f08a223bad67`.
- **Verificação geral e ajustes** (19/12/2026). Commit anterior (para voltar): `2106415f6fabf7a62fdd0042ec14e24d04d0ae40`.
- **Documento variascontas v2** (19/12/2026). Commit anterior (para voltar): `2ee53ce08f1713acd2a80f1a4b4a5ae1fb8ebac9`.
- **Etapa 0, parte 0.1: projeto Godot** (19/12/2026). Commit anterior (para voltar): `549c56eda104861cff3a5f7c68d92a961ad3336d`.
- **Etapa 0, parte 0.2: executor de testes** (19/12/2026). Commit anterior (para voltar): `473ec649c74b2b6a0c6fcf6932bd449b50e76cf5`.
- **Etapa 0, parte 0.3: unidades** (19/12/2026). Commit anterior (para voltar): `20f1c7314fda3c17558c08b2cd2545114e2a59da`.
- **Etapa 0, parte 0.4: câmera orbital e grade** (19/12/2026). Commit anterior (para voltar): `9ad3414c8c8be11f1c321f7f5b8da3c9d2e6d2f8`.
- **Etapa 0, parte 0.5: relógio de simulação, play e pausa** (19/12/2026). Commit anterior (para voltar): `d84634a2cf1c136730c7291d0610e95002c4d6b4`.
- **Esforço por parte no roadmap** (19/12/2026). Commit anterior (para voltar): `20e3236bc42b76f1f735c0a94c68ee3ac335a33a`.
