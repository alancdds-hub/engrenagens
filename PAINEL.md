# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.4b-3 · anel de giro em Z no modo girar, só visual
ESFORCO: Alto
BASE: 791533666fc76466d7003d9c3de6ddfb066dbc6d
TRAVA_COMMIT: 3b426c1
ULTIMO_COMMIT_DA_PARTE: fbed76223652435dc79507e8dcb86007b4470bf4
ARQUIVOS_DA_PARTE: engrenagens/scripts/nucleo/manipulador.gd, engrenagens/teste/checks/check_manipulador.gd, engrenagens/teste/integracao_selecao.gd (só se a conta das malhas pedir), engrenagens/MAPA.md, PAINEL.md, FILA.md
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (20/12/2026)
A conta anterior gravou a trava (`3b426c1`) e o anel em `manipulador.gd` (commit `fbed762`, só esse arquivo: +63 −10, `setas_visiveis()` e `anel_visivel()`), e deu limite antes do check, da integração e do fechamento. Nada disso foi conferido. Fazer, nesta ordem: (1) `bash engrenagens/teste/checar.sh`; (2) as duas integrações com janela virtual (`testes.md`, item 6b); (3) se algo falhar, corrigir; (4) acrescentar ao `check_manipulador.gd` os casos do anel; (5) fechar a parte (ver `REGRAS.md`, seção 4).

## Próximo passo exato (1.4b-3)
O anel fica no plano XY do mundo (gira em torno de Z), em volta do centro da peça, por cima de tudo (`no_depth_test`, sem luz, sem sombra, azul como a seta Z), raio perto do comprimento das setas. Anéis de X e Y NÃO existem (`Manipulacao.pode_girar` recusa). Conferir no código já gravado:
- O anel tem visibilidade própria (peça selecionada e modo girar). As setas não pegam clique no modo girar; o anel não aparece no modo mover.
- `integracao_selecao.gd` conta as malhas das setas (6 quando as três aparecem): o anel não entra nessa conta, nem em “Peças: N”, nem na lista de peças, nem no contorno amarelo (`COR_DESTAQUE`: o anel usa outra cor).
- `TorusMesh` nasce deitado no plano XZ: girar 90° em X para ficar no XY.
- O anel acompanha a peça e o tamanho como as setas (`atualizar()` a cada quadro).
- Não é clicável ainda (isso é a 1.4b-4).

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd` e `integracao_arrasto.gd`).
- Antes de assumir uma trava, ver se a `main` anda (hash). Ler arquivos pelo hash (`sha`), não pelo nome da branch.
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Pendências do jogo: perguntas em aberto do `GDD.md` (nome, sistema operacional, sandbox ou desafios); contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b”.
- Nada do que existe foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
