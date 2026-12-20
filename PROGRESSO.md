# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
**Etapa 0, parte 0.5** (laço de simulação em passo fixo, play, pausa e relógio) · base `77e502f` · arquivos: `engrenagens/scripts/sim/relogio_sim.gd` (novo), `engrenagens/teste/checks/check_relogio.gd` (novo), `engrenagens/scripts/principal.gd`, `engrenagens/MAPA.md`, `PROGRESSO.md` · 19/12/2026.
Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 0, parte 0.5 (`docs/roadmap/etapa-00.md`): laço de simulação em passo fixo (sub-passos de 1/240 s dentro de `_physics_process`: 4 por quadro de física a 60 Hz), separado do desenho; play, pausa e câmera lenta (0,1×, 0,25×, 0,5×, 1×, 2×, passo a passo, ver `docs/gdd/jogo.md`); relógio na tela; proteção contra NaN que pausa e avisa na tela. Sugestão: a lógica do relógio em `scripts/sim/` sem Node (ex.: `relogio_sim.gd`, com check: passo fixo, contagem de sub-passos, pausa, NaN pausa), e só os botões e o texto em `scripts/principal.gd` (que hoje já tem o texto de info e o de ajuda; Espaço = simular/pausar). Armadilhas: nada de `randf()`; mesma entrada dá o mesmo resultado; entrada de teclado não roda sem janela (usar `Input.parse_input_event` na foto de teste, como na 0.4); tecla Espaço não pode brigar com a `CameraOrbital` (ela só usa 1, 3, 7 e F). Ao fim da 0.5 a etapa 0 termina: parar e resumir.

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Só existe a cena mínima da 0.1 (caixa laranja e um texto).

## A testar pelo usuário
Opcional: o usuário só testa quando for realmente necessário (🔒 em `REGRAS.md`). Marque [x] quando aprovar; o Claude anota aqui tudo o que for útil testar.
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

## Como voltar atrás
Ver `docs/regras/recuperacao.md`.

## Estado do projeto
Código: a cena base da 0.4 (câmera orbital com vistas ortográficas, piso com grade de 1 m, luz com sombras, cubo de 1 m e textos, tudo montado por código), o executor de testes (0.2) e as conversões de unidades (0.3, usadas no texto da distância). Tecnologia: Godot 4.8 em 3D, GDScript. Para jogar: instalar o Godot 4.8 (versão padrão, não a .NET), abrir `engrenagens/project.godot`, F5.

### Feito
- Sistema de trabalho, GDD v2 e roadmap (23 etapas, cerca de 100 partes), divididos em arquivos pequenos em `docs/` (19/12/2026).
- Verificação geral (19/12/2026): Godot 4.8-stable testado no ambiente de trabalho (baixa, import, check-only, executor de testes, Jolt lido, imagem por Xvfb); gravação testada pelos dois caminhos; regras e roadmap ajustados (ver `docs/regras/mudancas.md`).
- `docs/variascontas-v2.md`: modelo portátil do sistema de várias contas, com armadilhas e correções (19/12/2026).
- Parte 0.1 (19/12/2026): projeto Godot 4.8 em `engrenagens/` (Compatibility, Jolt, pt_BR) com cena principal mínima. Testado: `--import`, `--check-only`, execução sem janela, configuração lida (Jolt, Compatibility, pt_BR) e imagem por software.
- Regra 🔒 “Testes do usuário” no `REGRAS.md` (19/12/2026), a pedido do usuário.
- Parte 0.2 (19/12/2026): executor de testes em `engrenagens/teste/` (`rodar.gd`, `checks/check_exemplo.gd`, `foto.gd`, `checar.sh`) (código no commit `b8d5df3`; conferido relendo a `main`: arquivos iguais e `checar.sh` ok). Testado: tudo ok; check que falha e script com erro de sintaxe são detectados (saída 1); foto da cena principal por Xvfb conferida com `view`.
- Parte 0.3 (19/12/2026): `engrenagens/scripts/nucleo/unidades.gd` (`class_name Unidades`: conversões para e do SI, formato pt-BR 1.234,5, leitura de “1,5 kg”) e `teste/checks/check_unidades.gd` (cerca de 200 conferências com respostas de caderno). Testado: `bash engrenagens/teste/checar.sh` tudo ok (2 checks, sem avisos); 3 erros plantados de propósito (fator do cv, regra do ponto de milhar, sinal de -0) foram detectados e desfeitos.
- Parte 0.4 (19/12/2026, código no commit `cd8e503`): `engrenagens/scripts/nucleo/camera_orbital.gd` (`class_name CameraOrbital`: girar, deslocar, zoom, enquadrar, vistas frente, lado e topo), `scripts/nucleo/piso_grade.gd` (`class_name PisoGrade`: piso com grade de 1 m por sombreador), `scripts/principal.gd` trocado (cena base, luz com sombras, cubo de 1 m, textos) e `teste/checks/check_camera.gd` (matemática e câmera inteira). Testado: `bash engrenagens/teste/checar.sh` tudo ok (3 checks, sem avisos), também num clone novo da `main` (arquivos iguais aos locais); 5 erros plantados de propósito (passo do zoom, sinal do deslocar, limite de elevação, sentido do giro, ângulo do topo) foram detectados e desfeitos; roda, botão direito, botão do meio e teclas 7, 1, 3 e F simulados pelo caminho normal de entrada (`Input.parse_input_event`) com o resultado esperado; 6 imagens por Xvfb conferidas com `view` (padrão, topo, lado, de perto, de longe, rente ao chão); a primeira trazia luz estourada e foi corrigida. Trava assumida de uma conversa que parou (`docs/regras/recuperacao.md`: sem código gravado, recomeço do zero).

### Próxima etapa
Etapa 0: projeto Godot e testes (`docs/roadmap/etapa-00.md`). Feitas: 0.1, 0.2, 0.3, 0.4. Falta: 0.5 laço de simulação em passo fixo com play e pausa.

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

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026), versão web 2D. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
- **Troca para Godot 3D e documentação dividida em `docs/`** (19/12/2026). Commit anterior (para voltar): `dfa2495d24fff3375e3de3dff9b5f08a223bad67`.
- **Verificação geral e ajustes** (19/12/2026). Commit anterior (para voltar): `2106415f6fabf7a62fdd0042ec14e24d04d0ae40`.
- **Documento variascontas v2** (19/12/2026). Commit anterior (para voltar): `2ee53ce08f1713acd2a80f1a4b4a5ae1fb8ebac9`.
- **Etapa 0, parte 0.1: projeto Godot** (19/12/2026). Commit anterior (para voltar): `549c56eda104861cff3a5f7c68d92a961ad3336d`.
- **Etapa 0, parte 0.2: executor de testes** (19/12/2026). Commit anterior (para voltar): `473ec649c74b2b6a0c6fcf6932bd449b50e76cf5`.
- **Etapa 0, parte 0.3: unidades** (19/12/2026). Commit anterior (para voltar): `20f1c7314fda3c17558c08b2cd2545114e2a59da`.
- **Etapa 0, parte 0.4: câmera orbital e grade** (19/12/2026). Commit anterior (para voltar): `9ad3414c8c8be11f1c321f7f5b8da3c9d2e6d2f8`.
