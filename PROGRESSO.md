# Engrenagens: progresso

Regras de trabalho e de troca de contas: `REGRAS.md` (ler primeiro). Desenho do jogo: `GDD.md` (índice). Ordem das etapas: `ROADMAP.md` (índice). Mapa dos arquivos do jogo: `engrenagens/MAPA.md`.

## Em andamento (trava)
**Parte 0.4 (câmera orbital e grade; vistas ortográficas se couber)** · base `90905dce62a68b079e2e662feae852eeb22a0c0f` · `engrenagens/scripts/principal.gd`, `engrenagens/scripts/nucleo/camera_orbital.gd` (novo), `engrenagens/teste/checks/check_camera.gd` (novo), `engrenagens/MAPA.md`, `PROGRESSO.md` · 19/12/2026. Assumida por conversa nova: a anterior parou logo depois de gravar a trava (a `main` só tinha o commit da trava, sem código); recomeço do zero.
Formato: **parte** · base `hash` · arquivos que vai mexer · data. Quem assume uma trava aberta segue `docs/regras/recuperacao.md`.

## Próximo passo exato
Etapa 0, parte 0.4 (`docs/roadmap/etapa-00.md`; visual em `docs/gdd/arte.md`, câmeras em `docs/gdd/jogo.md`): cena base com câmera orbital (órbita, deslocar, zoom, enquadrar), piso com grade de 1 m, luz e escala visível, depois as vistas ortográficas (frente, lado, topo); trocar o `scripts/principal.gd` da 0.1. Se não couber, dividir em dois commits (câmera e grade; vistas). Armadilhas: montar os nós por código (nada de editar `.tscn`); entrada de mouse não roda sem janela, então a matemática da câmera (posição a partir de alvo, ângulos e distância, com limite de inclinação) vai em função estática com check; conferir o visual com `teste/foto.gd` (ver `docs/regras/testes.md`).

## Estável (último estado que o usuário aprovou jogando)
Nenhum aprovado ainda. Só existe a cena mínima da 0.1 (caixa laranja e um texto).

## A testar pelo usuário
Opcional: o usuário só testa quando for realmente necessário (🔒 em `REGRAS.md`). Marque [x] quando aprovar; o Claude anota aqui tudo o que for útil testar.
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
Código: a cena mínima da 0.1 (câmera, luz, caixa e texto, montados por código), o executor de testes (0.2) e as conversões de unidades (0.3, ainda sem uso na tela). Tecnologia: Godot 4.8 em 3D, GDScript. Para jogar: instalar o Godot 4.8 (versão padrão, não a .NET), abrir `engrenagens/project.godot`, F5.

### Feito
- Sistema de trabalho, GDD v2 e roadmap (23 etapas, cerca de 100 partes), divididos em arquivos pequenos em `docs/` (19/12/2026).
- Verificação geral (19/12/2026): Godot 4.8-stable testado no ambiente de trabalho (baixa, import, check-only, executor de testes, Jolt lido, imagem por Xvfb); gravação testada pelos dois caminhos; regras e roadmap ajustados (ver `docs/regras/mudancas.md`).
- `docs/variascontas-v2.md`: modelo portátil do sistema de várias contas, com armadilhas e correções (19/12/2026).
- Parte 0.1 (19/12/2026): projeto Godot 4.8 em `engrenagens/` (Compatibility, Jolt, pt_BR) com cena principal mínima. Testado: `--import`, `--check-only`, execução sem janela, configuração lida (Jolt, Compatibility, pt_BR) e imagem por software.
- Regra 🔒 “Testes do usuário” no `REGRAS.md` (19/12/2026), a pedido do usuário.
- Parte 0.2 (19/12/2026): executor de testes em `engrenagens/teste/` (`rodar.gd`, `checks/check_exemplo.gd`, `foto.gd`, `checar.sh`) (código no commit `b8d5df3`; conferido relendo a `main`: arquivos iguais e `checar.sh` ok). Testado: tudo ok; check que falha e script com erro de sintaxe são detectados (saída 1); foto da cena principal por Xvfb conferida com `view`.
- Parte 0.3 (19/12/2026): `engrenagens/scripts/nucleo/unidades.gd` (`class_name Unidades`: conversões para e do SI, formato pt-BR 1.234,5, leitura de “1,5 kg”) e `teste/checks/check_unidades.gd` (cerca de 200 conferências com respostas de caderno). Testado: `bash engrenagens/teste/checar.sh` tudo ok (2 checks, sem avisos); 3 erros plantados de propósito (fator do cv, regra do ponto de milhar, sinal de -0) foram detectados e desfeitos.

### Próxima etapa
Etapa 0: projeto Godot e testes (`docs/roadmap/etapa-00.md`). Feitas: 0.1, 0.2, 0.3. Faltam: 0.4 cena base com câmera orbital e grade; 0.5 laço de simulação em passo fixo com play e pausa.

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

## Histórico de etapas concluídas
- **Criação do sistema, GDD e roadmap** (19/12/2026), versão web 2D. Commit anterior (para voltar): `10b8e9291e2765be676b3c8aa2162f29b3f69ce6`.
- **Troca para Godot 3D e documentação dividida em `docs/`** (19/12/2026). Commit anterior (para voltar): `dfa2495d24fff3375e3de3dff9b5f08a223bad67`.
- **Verificação geral e ajustes** (19/12/2026). Commit anterior (para voltar): `2106415f6fabf7a62fdd0042ec14e24d04d0ae40`.
- **Documento variascontas v2** (19/12/2026). Commit anterior (para voltar): `2ee53ce08f1713acd2a80f1a4b4a5ae1fb8ebac9`.
- **Etapa 0, parte 0.1: projeto Godot** (19/12/2026). Commit anterior (para voltar): `549c56eda104861cff3a5f7c68d92a961ad3336d`.
- **Etapa 0, parte 0.2: executor de testes** (19/12/2026). Commit anterior (para voltar): `473ec649c74b2b6a0c6fcf6932bd449b50e76cf5`.
- **Etapa 0, parte 0.3: unidades** (19/12/2026). Commit anterior (para voltar): `20f1c7314fda3c17558c08b2cd2545114e2a59da`.
